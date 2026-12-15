# Brief DB — `anagrafiche`: i difetti emersi scrivendo le pagine mancanti

## ✅ Chiuso il 2026-12-15 — archiviato in `work-done/2026/`

**Riparte: nessuno.** L'ultima attività, K5-bis (§7.11), è fatta. Suite intere alla chiusura: la Django verde col
database vero (8070 test, 2026-12-15); la pgTAP eseguita da Tid. Non restano debiti da portare altrove.

⚠️ Fino alla chiusura qui c'era «Riparte: il team BE, con K5-bis (riga 6-quindecies, §7.9)». Il lotto 7 (`20261214-63` … `-69`, §7.10) è scritto, provato, verificato con `/verifica-db` (il `-69` è nato dalla verifica), applicato su dbdev coi pgTAP verdi e la doc rigenerata, e committato il 2026-12-15: R-DB-ISCR (D12 (a)), K3, K1, K2 e K4. La corsa a due sessioni è fatta per K1, K2, K3, F4 e F5. Il modulo dell'iscrizione da sé ha di nuovo la sua lettura.
Il lotto 6 (D5, D6: F3, F4, F5, F12, F13 e il resto di F7: `20261214-50` … `-55`, §7.7) è scritto, provato, verificato con `/verifica-db`, applicato su dbdev coi pgTAP verdi e la doc rigenerata, e committato il 2026-12-15.
Il lotto 5 (D1, D8, D9: `20261214-47` e `-48`, §7.6) è scritto, provato, verificato con `/verifica-db`, applicato su dbdev coi pgTAP verdi come app e la doc rigenerata, e committato il 2026-12-14; con lui `test-funzioni-interne-riservate-v1` diventa verde.
Il lotto 4 (D3, D4, D7: `20261214-39` … `-43` e `-46`, §7.5) è scritto, provato, verificato con `/verifica-db`,
applicato su dbdev coi pgTAP verdi come app e la doc rigenerata, e committato il 2026-12-14. I lotti 1 … 3 sono
committati in `73c0a7223`, compreso `test-funzioni-interne-riservate-v1`, rosso in CI fino al lotto 5, che lo fa verde.** Il giro è partito il 2026-12-14 col range da
`20261214-27` e il via di Tid. La riga 5 è chiusa: sei difetti riprodotti in un pgTAP rosso, F7 verificato sul
catalogo, D5 e D6 decise come proposto (§2.1, §5). I non verificati del §3
sono verificati e la documentazione corretta il 2026-12-14, da committare. Il giro di F6 è chiuso: applicato su dbdev, pgTAP del §6.3 verdi, doc rigenerata, committato e
verificato con `/verifica-db` il 2026-12-14; la metà BE del §6.4 è committata in `fba74400a`.

⚠️ Fino al 2026-12-14 qui c'era «Riparte: `/verifica-db` sul giro di F6 (riga 4-bis); poi Tid, con l'apply (riga
4-ter)»: l'apply è venuto prima della verifica, e anche il commit (Tid, 2026-12-14); la verifica è fatta sul committato. D1 … D4, F1 e F6 sono decise da Tid il 2026-12-13 (§5). La documentazione è fatta (§1): 81 pagine `manual/` nuove, 10 blocchi comuni e i documenti esistenti
rimasti indietro, allineati al codice. Restano le cure dei difetti di codice (§2), riprodotti il 2026-12-14 (§2.1); i
punti del §3 sono verificati.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ sessione DB | Le 81 pagine mancanti, i 10 blocchi, l'allineamento dei documenti indietro (2026-12-12) | §1 | — |
| 2 | ~~Tid~~ | ~~La rigenerazione della doc auto-generata e il commit della documentazione~~ ✅ committata in `d3edf8b0b` | §1 | — |
| 3 | ~~Tid~~ | ~~D1 … D4~~ ✅ decise il 2026-12-13, con F1 e F6 | §5 | — |
| 4-bis | ~~`/verifica-db`~~ | ~~La verifica del giro di F6, in una sessione nuova~~ ✅ 2026-12-14, sul committato | §6 | — |
| 4-ter | ~~Tid~~ | ~~F6: apply, i pgTAP del §6.3 su dbdev, doc rigenerata, commit~~ ✅ 2026-12-14 | §6.3 | — |
| 4-quater | ~~team BE/FE~~ | ~~La richiesta del §6.4: l'elenco generato dei codici e chi aspetta `E_CODICE_NON_MODIFICABILE` su quelle colonne~~ ✅ 2026-12-14, committata in `fba74400a` | §6.4 | — |
| 4 | ~~sessione DB~~ | ~~I non verificati del §3: verificarli sul catalogo e correggere la documentazione dove regge~~ ✅ 2026-12-14, da committare | §3 | — |
| 5 | ~~sessione DB~~ | ~~Ogni difetto del §2 riprodotto con un caso costruito in un pgTAP, prima di scriverne la correzione~~ ✅ 2026-12-14: F1, F2, F8, F9, F10, F11 riprodotti, F7 verificato sul catalogo; F3, F4, F5, F12, F13 si provano col giro (D5, D6) | §2.1 | — |
| 6 | ✅ sessione DB | Il giro di codice, a lotti (§7): lotti 1 (F1), 2 (D2: F9, F10) e 3 (F2, F11) scritti, provati, applicati e verificati il 2026-12-14; lotti 4 (D3, D4, D7) e 5 (D1, D8, D9) scritti, provati, applicati, verificati e committati il 2026-12-14; lotto 6 scritto, provato, applicato, verificato e committato il 2026-12-15 | §7 | — |
| 6-undecies | ~~`/verifica-db`~~ | ~~Il lotto 6, in una sessione nuova~~ ✅ 2026-12-15 | §7.7 | — |
| 6-duodecies | Tid | Lotto 6: ~~apply, i pgTAP del §7.7 su dbdev, doc rigenerata, commit~~ ✅ 2026-12-15. ~~Resta la corsa a due sessioni per F4 e F5~~ ✅ 2026-12-15, su un cluster usa e getta | §7.7, §7.10 | — |
| 6-terdecies | ~~sessione DB~~ | ~~I lucchetti fuori da `anagrafiche`: K3, K1, K2 e K4~~ ✅ scritti e provati il 2026-12-15 | §7.10 | — |
| 6-sexdecies | ~~`/verifica-db`~~ | ~~Il lotto 7 (`20261214-63` … `-68`), in una sessione nuova~~ ✅ 2026-12-15 | §7.10, «La verifica» | — |
| 6-septdecies | ~~Tid~~ | ~~Lotto 7: apply, `db-ci-apply`, i pgTAP del §7.10 su dbdev, doc rigenerata, commit~~ ✅ 2026-12-15 | §7.10 | — |
| 6-quinquies | ~~`/verifica-db`~~ | ~~Il lotto 4, in una sessione nuova~~ ✅ 2026-12-14 | §7.5 | — |
| 6-bis | Tid | L'apply di ogni lotto, i suoi pgTAP su dbdev come app, la doc rigenerata: ✅ lotti 1 … 3 il 2026-12-14, committati in `73c0a7223`; ✅ lotto 4 il 2026-12-14 (apply, i pgTAP del §7.5 verdi come app, doc rigenerata, commit) | §7 | — |
| 6-ter | team BE | ~~La richiesta del §7.3: il catalogo delle policy rigenerato, il suggerimento allineato~~ ✅ 2026-12-15 | §7.3 | — |
| 6-septies | ~~Tid~~ ✅ 2026-12-14 | Lotto 5: D8 (le tre funzioni dei lucchetti restano dell'app?) e D9 (come si adeguano i pgTAP che chiamano una funzione chiusa) | §7.6 | — |
| 6-octies | ~~`/verifica-db`~~ | ~~Il lotto 5, in una sessione nuova~~ ✅ 2026-12-14 | §7.6 | — |
| 6-nonies | ~~Tid~~ | ~~Lotto 5: apply, `db-ci-apply`, i sette pgTAP del §7.6 su dbdev come app, doc rigenerata, commit~~ ✅ 2026-12-14 | §7.6 | — |
| 6-decies | team BE/FE | ~~La richiesta del §7.6: chi chiama per nome le undici funzioni chiuse~~ ✅ censite il 2026-12-15: una sola, e torna al DB (riga 6-quaterdecies) | §7.6 | — |
| 6-quaterdecies | ~~sessione DB~~ | ~~R-DB-ISCR: il modulo dell'iscrizione non ha più una lettura delle utility aperte~~ ✅ 2026-12-15, applicato su dbdev | §7.6, §7.10 | — |
| 6-quindecies | ~~team BE~~ | ~~K5-bis: nel push singolo delle commesse il lucchetto di sessione può restare preso~~ ✅ 2026-12-15 | §7.9, §7.11 | — |
| 6-sexies | team BE/FE | ~~La richiesta del §7.5: il codice nuovo, la colonna nel pannello, i lettori degli stati di fornitura, `fn_cliente_del_pdp`~~ ✅ 2026-12-15 | §7.5 | — |

**Decisioni aperte di Tid**: nessuna. (D12 decisa il 2026-12-15, strada (a), §7.6; D10 e D11 decise il 2026-12-15, §7.7; D8 e D9 decise il 2026-12-14, §7.6; D1 … D4, F1 e F6 decise il 2026-12-13; D5, D6 e D7 il 2026-12-14; le forme di F2 e F11 il 2026-12-14, §7.3.) **Da committare**: niente. Sono committati: K5-bis (§7.11) con l'archiviazione il 2026-12-15; il lotto 7 (§7.10) il 2026-12-15; il giro BE/FE (le etichette del pannello, K5 col suo test) il 2026-12-15; il lotto 6 (§7.7) il 2026-12-15; il lotto 5 (§7.6) il 2026-12-14; il lotto 4 (§7.5) il 2026-12-14; la documentazione del §1 in `d3edf8b0b`, il giro di F6 in `6e7b42776`, la metà BE del §6.4 in `fba74400a`, i lotti 1 … 3 con i pgTAP del §2.1 e le correzioni del §3 in `73c0a7223`.

**Brief vicini verificati**:
* `work-done/2026/brief-db-accessi-area-clienti` possedeva vesti, iscrizione e porte: è archiviato dal 2026-12-12,
  e il suo erede `brief-db-accessi-area-clienti-residui` ha chiuso il lato DB il 2026-12-13 e aspetta solo il BE/FE.
  Nessuno dei due tiene F2, F5, F8, F9, F10, F11 né M1: stanno qui (Tid, 2026-12-13);
* `brief-db-revisione-magazzino` cita `E_CODICE_NON_MODIFICABILE` solo per il magazzino;
* `piano-autenticazione-provider-esterni-oauth` (§B.0.4) aggiunge a `config.token_monouso` un tipo nuovo, l'OTP
  del collegamento, con la credenziale e senza veste, e tiene aperta la Q-10 (il reset e il TOTP), che tocca
  `fn_emetti_reset_password`. Il vocabolario dei tipi di D2 nasce qui; l'OTP vi entra come una riga, quando
  il piano parte;
* il registro dei residui, voce «`anagrafiche` sul verbo, per tutte le specializzazioni insieme», non tiene F1:
  F1 resta qui (Tid, 2026-12-13);
* il brief archiviato `work-done/2026/brief-db-revisione-anagrafiche` è la revisione di novembre, chiusa il
  2026-12-04: questi oggetti sono nati dopo.

**Guide verificate** (`scripts/guide_coinvolte.py` sui 81 oggetti, 2026-12-12):
* coerenti: `risorse-umane-e-accessi` (con N5), `architettura-permessi-e-autorizzazioni`, `emittenti-fiscali`,
  `gestione-conti-bancari`, `soggetti-e-ruoli-anagrafici`, `gestione-dei-contatti`, `gestione-degli-indirizzi`,
  `automazione-db`, `storicizzazione-tabelle`, `catasto-delle-istanze` (un'omissione, non una contraddizione);
* guide indietro, corrette il 2026-12-12: `generazione-cliente`, `gestione-delle-istanze-utility`,
  `architettura-multi-face-auth`;
* nessuna guida cita i lucchetti della catena, i tre guard delle istanze, `fn_crea_soggetto_da_iscrizione`,
  `trgfn_emittenti_fiscali_utilities_guard_aperta_senza_pdp`, `trgfn_soggetti_guard_da_verificare` (la regola
  però c'è) e `fn_dati_precontrattuali_nominati_da`. Sono dettagli interni: le loro pagine bastano.

---

## 0. Il piano da percorrere

**Fase 1 — La documentazione**
- [x] Le 81 pagine `manual/` e i 10 blocchi comuni (2026-12-12)
- [x] I documenti esistenti allineati al codice (2026-12-12)
- [x] La rigenerazione della doc auto-generata e il commit (Tid, `d3edf8b0b`)

**Fase 2 — Le verifiche**
- [x] N1 … N6 verificati sul catalogo, e la documentazione corretta dove regge — 2026-12-14
- [x] D1 … D4 decise, con F1 e F6 (2026-12-13)

**Fase 3 — I difetti di codice**
- [x] Ogni difetto del §2 riprodotto in un pgTAP (oppure smentito, e tolto)
  - [x] F1, F2, F8, F9, F10, F11 riprodotti, F7 verificato sul catalogo — 2026-12-14 (§2.1)
  - [x] F3, F4, F5, F12 (concorrenza) e F13 (costo): si provano col giro (D5, D6, Tid 2026-12-14)
- [x] Il giro di codice (§7, dal `20261214-27`, via di Tid 2026-12-14)
  - [x] Lotto 1, F1 e il COMMENT dei ruoli accesi (F7) — 2026-12-14, scritto e provato sullo scratch
  - [x] Lotto 1: apply, pgTAP su dbdev, doc rigenerata — 2026-12-14 (Tid)
  - [x] Lotto 2, i tipi di token (D2: F9, F10) — 2026-12-14, scritto e provato sullo scratch (§7.2)
  - [x] Lotto 2: apply, `db-ci-apply`, pgTAP su dbdev, doc rigenerata — 2026-12-14 (Tid)
  - [x] Lotto 3, le vesti (F2, F11) — 2026-12-14, scritto e provato sullo scratch (§7.3)
  - [x] Lotto 3: apply, pgTAP su dbdev, doc rigenerata — 2026-12-14 (Tid)
  - [x] Lotti 1 … 3: `/verifica-db` — 2026-12-14 (§7.4)
  - [x] Lotti 1 … 3: commit (Tid) — `73c0a7223`. ⚠️ Contiene anche `test-funzioni-interne-riservate-v1`, rosso in
    CI fino al lotto 5
  - [x] Lotto 3: il catalogo delle policy BE rigenerato e il suggerimento allineato (team BE, §7.3) — 2026-12-15
  - [x] Lotto 4, il soggetto da verificare e gli stati di fornitura (D3, D4) — 2026-12-14, scritto e provato sullo
    scratch (§7.5)
  - [x] Lotto 4: D7 decisa, la variante (2), «si cambia finché nessun cliente è nello stato» — 2026-12-14 (Tid);
    il lucchetto del registro sostituito dal guard `20261214-46`, scritto e provato lo stesso giorno
  - [x] Lotto 4: `/verifica-db` — 2026-12-14 (§7.5, «Verifica»)
  - [x] Lotto 4: apply, pgTAP su dbdev come app, doc rigenerata — 2026-12-14 (Tid)
  - [x] Lotto 4: commit — 2026-12-14
  - [x] Lotto 4: la richiesta al team BE/FE (§7.5) — 2026-12-15
  - [x] Lotto 5, le funzioni interne (D1: F8) — 2026-12-14
    - [x] Il censimento sul catalogo di dbdev: 11 funzioni da chiudere, 3 sospese su D8 — 2026-12-14 (§7.6)
    - [x] D8 e D9, come proposte — 2026-12-14 (Tid)
    - [x] Le quattro sedi di §11.8, D8, i pgTAP adeguati (D9), le pagine, la prova sullo scratch — 2026-12-14 (§7.6)
    - [x] Lotto 5: `/verifica-db`, in una sessione nuova — 2026-12-14 (§7.6, «La verifica»)
    - [x] Lotto 5: apply, `db-ci-apply`, i sette pgTAP del §7.6 su dbdev come app, doc rigenerata — 2026-12-14 (Tid)
    - [x] Lotto 5: commit — 2026-12-14
    - [x] Lotto 5: la richiesta al team BE/FE (§7.6) — 2026-12-15, il censimento
    - [x] D12, strada (a) — 2026-12-15 (Tid)
    - [x] Lotto 5: R-DB-ISCR, la lettura delle utility aperte di nuovo raggiungibile dal modulo (D12, §7.6) — 2026-12-15, scritto e provato (§7.10)
  - [x] Lotto 6, i lucchetti (F3, F4, F5, F12, F13) e gli altri COMMENT di F7 — 2026-12-15
    - [x] Scritto e provato sullo scratch, coi tre pgTAP di forma e le pagine — 2026-12-15 (§7.7)
    - [x] Le pagine `manual/`: 4 nuove, 20 aggiornate, tre note, due guide e `linee-guida-sql` §5b — 2026-12-15
    - [x] `/verifica-db`, in una sessione nuova — 2026-12-15 (§7.7, «La verifica»)
    - [x] D10 (b) e D11 (a) (Tid), costruite e provate — 2026-12-15 (§7.7)
    - [x] Apply, pgTAP su dbdev, doc rigenerata — 2026-12-15 (Tid)
    - [x] La corsa a due sessioni (D5) per F3 — 2026-12-15 (§7.7)
    - [x] La corsa a due sessioni (D5) per F4 e F5 — 2026-12-15 (§7.10)
    - [x] Commit — 2026-12-15
  - [x] Debito residuo, le chiavi dei lucchetti (§7.8; fuori dal lotto 6)
    - [x] Il censimento in sola lettura: il catalogo di dbdev e `backend/` — 2026-12-15
    - [x] La revisione critica di K1 … K5 — 2026-12-15 (§7.9)
    - [x] K3: l'offerta bloccata nel push a contratto, poi la forma della chiave; la corsa a due sessioni — 2026-12-15 (§7.10)
    - [x] K1: il registro letto con `FOR SHARE`, e la chiave in una funzione sola; la corsa a due sessioni — 2026-12-15 (§7.10)
    - [x] K2: la chiave in una sede sola, e il rilascio se l'apertura della corsa fallisce — 2026-12-15 (§7.10)
    - [x] K4: il prefisso dentro `fn_run_and_log` — 2026-12-15 (§7.10)
    - [x] Lotto 7 (R-DB-ISCR, K1 … K4): `/verifica-db`, in una sessione nuova — 2026-12-15 (§7.10, «La verifica»)
    - [x] Il verbale della corsa annullata, `20261214-69` (via di Tid) — 2026-12-15, scritto e provato (§7.10)
    - [x] Lotto 7: apply, `db-ci-apply`, pgTAP su dbdev, doc rigenerata (Tid), commit — 2026-12-15
    - [x] K5-bis: la richiesta al team BE, il rilascio nel push singolo — 2026-12-15 (§7.11)
    - [x] K5: la richiesta al team BE — 2026-12-15 (§7.8)
  - [x] F6: i lock delle sei colonne col codice del loro significato — 2026-12-14, scritto e provato sullo scratch (§6)
  - [x] F6: apply, pgTAP su dbdev come app, doc rigenerata — 2026-12-14 (Tid); su dbdev i sei lucchetti portano i
    codici nuovi (`dbops.vw_non_editable_fields`)
  - [x] F6: commit — 2026-12-14
  - [x] F6: `/verifica-db`, sul committato — 2026-12-14
  - [x] F6: la richiesta al team BE/FE (§6.4) — 2026-12-14, committata in `fba74400a`
- [x] Le pagine `manual/` toccate dal giro: tolto il punto dalla loro sezione «⚠️ Che cosa oggi non copre» —
  ricontrollate il 2026-12-15 le pagine della tabella del §2: nessuna porta più un difetto corretto

---

## 1. Fatto: la documentazione (2026-12-12)

81 oggetti di `anagrafiche` (78 funzioni, `iscrizioni`, `emittenti_fiscali_porte`, `vw_iscrizioni_lista`)
avevano la scheda auto-generata e non la pagina `manual/`. Erano tutti nati dopo la revisione di novembre. Sono
scritti secondo Q2 della revisione (Tid, 2026-11-22): un blocco comune per famiglia e una pagina corta per
oggetto, che lo include. I blocchi nuovi sono `_iscrizione`, `_porte-azienda`, `_veste-esterna`,
`_credenziale-dell-email`, `_reset-password`, `_catena-delle-istanze`, `_pdp-in-servizio`, `_filiale-e-iban`,
`_soggetto-da-verificare` e `_soggetto-acceso`.

Questi documenti erano indietro rispetto al codice. Ogni punto è stato verificato sul catalogo, poi corretto:
* le pagine `manual/` `bank_branches`, `trgfn_conti_bancari_normalize`, `istanze_utilities`, `soggetti`,
  `fn_id_fiscale_bloccato`, `trgfn_identita_digitali_sync_auth_user_active`, `fn_sync_auth_user_expired` e
  `identita_digitali` (una data nel corpo);
* il blocco `_sincronizzazione-accesso`;
* le guide `generazione-cliente`, `gestione-delle-istanze-utility` e `architettura-multi-face-auth` (§7.3, §8.2).

---

## 2. I difetti di codice

> ⚠️ Sono letture dei corpi dal catalogo, fatte mentre si scrivevano le pagine. Nessuno è stato riprodotto
> con un caso costruito: prima della correzione ognuno passa da un pgTAP. Quelli accertati sul corpo sono già
> scritti, al presente, nella sezione «⚠️ Che cosa oggi non copre» della pagina indicata.

| # | Oggetto | Che cosa | Pagina |
| --- | --- | --- | --- |
| F1 | `gestori` | Un gestore si accende su un soggetto spento. Un ruolo `GE` senza riga in `gestori` non risulta acceso per `vw_soggetti_ruoli_stato`, quindi non ferma lo spegnimento del soggetto. La riga del gestore scritta dopo accende il ruolo, e nessun guard guarda `soggetti.attivo`: `trgfn_specializzazione_guard_soggetto_acceso` non è montata su `gestori` | `trgfn_specializzazione_guard_soggetto_acceso` |
| F2 | `fn_invita_veste` | Crea sempre una veste nuova, e l'indice unico vale solo fra le vesti accese. Due inviti sulla stessa quaterna lasciano due vesti spente; il secondo link aperto si ferma sull'indice unico, non su `E_TOKEN`. Oggi lo evita il backend, che cerca prima la veste esistente | `_veste-esterna` |
| F3 | `trgfn_conti_bancari_guard_iban_filiale` / `trgfn_bank_branches_guard_iban_conti` | Un conto scritto mentre un'altra transazione cambia i codici della sua filiale legge i codici vecchi, senza lucchetto: passano tutte e due, e l'IBAN non porta i codici nuovi | `_filiale-e-iban` |
| F4 | `trgfn_bank_branches_guard_unica_per_paese` / `trgfn_soggetti_guard_filiali_unica_per_paese` | Una filiale nuova mentre la sua banca cambia stato: i due lucchetti cadono su paesi diversi, e può nascere un doppione dello sportello nel paese nuovo | `_filiale-e-iban` |
| F5 | `fn_crea_porta_emittente` / `fn_modifica_porta_emittente` | Il lucchetto è sull'azienda, non sull'indirizzo. Lo stesso indirizzo scritto insieme su due aziende riceve il `23505` del database invece di `E_PORTA_INDIRIZZO_OCCUPATO`. Nessun doppione nasce | `_porte-azienda` |
| F6 | ✅ 2026-12-14, scritto e provato (§6). `script.trgfn_lock_columns`, i codici passati come argomento | Il lucchetto risponde `E_CODICE_NON_MODIFICABILE`, un codice che parla di «codice», su colonne che non lo sono: `emittenti_fiscali_billing_account.utility_id`, `emittenti_fiscali_porte.emittente_soggetto_ruolo_id`, `emittenti_fiscali_utilities` (`emittente_soggetto_ruolo_id`, `utility_id`), `config.utilities_tipi_ruolo` (`tipo_ruolo_id`, `utility_id`). Letto da `pg_get_triggerdef` su dbdev il 2026-12-13 | `trgfn_emittenti_fiscali_ba_set_utility` |
| F7 | COMMENT | `fn_ricalcola_catena_istanze_pdp` e `fn_ricalcola_catena_istanze_chiave` elencano meno chiamanti di quelli reali (mancano i trigger di clienti e istanze). `trgfn_soggetti_guard_ruoli_accesi` dimentica il blocco dei titoli IVA. `fn_utilities_emittente` dice «la riga è accesa», ma il corpo legge se è accesa l'azienda (stessa ambiguità nella pagina `manual/fn_lookup_utilities_per_ba`). `vw_iscrizioni_lista` dice che `cliente_id` è il cliente «creato o agganciato», ma si scrive solo quando il cliente nasce | le pagine dicono il corpo |
| F8 | `EXECUTE` | Funzioni interne eseguibili da `PUBLIC` e da `zeroerp_app`: `fn_credenziale_di_altra_persona`, `fn_guard_credenziale_stessa_persona`, `fn_guard_riuso_credenziale_confermato`, `fn_guard_gestione_veste`, `fn_iscrizione_cliente_proposto`, `fn_check_decisione_iscrizione`, `fn_utility_aperte_iscrizione`. Sono INVOKER: chiamate dall'app, risponderebbero sotto la RLS, per esempio senza vedere le vesti `CLIENTE` di altre aziende. Non è un buco di sicurezza (§11.8: le INVOKER restano di PUBLIC), è una risposta sbagliata a chi non è un verbo. Il precedente: le 10 funzioni di `anagrafiche` già in `v_fn_riservate`, INVOKER comprese (`fn_crea_veste`, `fn_crea_auth_user`…). ⚠️ Fino al 2026-12-13 l'elenco portava anche `trgfn_emittenti_fiscali_utilities_guard_aperta_senza_pdp`: è una funzione trigger, non si chiama da sola, e l'`EXECUTE` non conta. Gli otto nomi sono quelli notati scrivendo le pagine, non un censimento: D1 | — |
| F9 | `fn_emetti_invito_veste` | Accetta ogni tipo di token tranne `RESET_PASSWORD` e `ISCRIZIONE`: nessun elenco dei tipi d'invito, e `config.token_monouso.tipo` non ha un `CHECK` | `_veste-esterna` |
| F10 | `fn_emetti_reset_password` | Spegne tutti i token della credenziale che non portano una veste. Il COMMENT dice «i reset di prima», ed è vero solo perché i token `ISCRIZIONE` non hanno credenziale (`chk_token_monouso_di_chi`). Un tipo nuovo di token senza veste verrebbe spento da ogni reset | `_reset-password` |
| F11 | `trgfn_identita_digitali_guard_conto_azienda` | Scatta solo sulla veste. Un billing account che poi cambia azienda, o sparisce, non viene ricontrollato | `_veste-esterna` |
| F12 | `trgfn_clienti_ricalcola_catena_istanze` | Sul cambio di PDP prende i lucchetti uno alla volta, senza `fn_prendi_lucchetti_catena`. Oggi è latente: `clienti.pdp_id` cambia solo come copia dall'istanza, il cui trigger ha già preso i due lucchetti in ordine | `_catena-delle-istanze` |
| F13 | `trgfn_istanze_utilities_ricalcola_catena` | La copia del PDP sui clienti fa scattare il trigger di ogni cliente, che ricalcola gli stessi perimetri senza scrivere niente: costo, non errore | `_catena-delle-istanze` |

### 2.1 La riproduzione (sessione DB, 2026-12-14)

Ogni test è scritto sulla regola corretta, quindi oggi è **rosso**: è la riproduzione del difetto e, dopo la cura, la
sua prova di mutazione. Provati sullo scratch con `scripts/prova_changeset.py` (un changeSet vuoto in testa, come
proprietario); il rosso è quello atteso, letto riga per riga. Su dbdev li lancia Tid col giro. ⛔ Non si committano
da soli: entrano in CI insieme alla cura che li fa verdi.

| # | pgTAP (`db/pgtap/anagrafiche/`) | Rosso oggi | Che cosa asserisce |
| --- | --- | --- | --- |
| F1 | `test-gestore-soggetto-acceso-v1` (plan 5) | 3: la riga del gestore nasce sul soggetto spento | `E_RUOLO_SOGGETTO_SPENTO`, il codice delle altre specializzazioni |
| F2 | `test-invito-stessa-quaterna-v1` (plan 3) | 3: dopo due inviti la quaterna ha due vesti | l'invariante (una veste sola), non la cura |
| F8 | `test-funzioni-interne-riservate-v1` (plan 7) | 1-6: eseguibili da app e PUBLIC | le sei funzioni chiuse; 7, la controprova, è verde |
| F9 | `test-invito-solo-tipi-d-invito-v1` (plan 2) | 1: un tipo inventato diventa il link dell'invito | `E_SCRIPT_CHIAMATA_NON_VALIDA`, come i tipi degli altri flussi (`config/test-token-verbi-v1`, 22) |
| F10 | `test-reset-spegne-solo-i-suoi-token-v1` (plan 2) | 2: il reset spegne il token di un altro tipo | il token di un tipo che il reset non spegne resta valido |
| F11 | `test-veste-cliente-conto-che-cambia-v1` (plan 3) | 3: la veste resta su un'azienda senza conti | l'invariante (nessuna veste CLIENTE su un'azienda senza conti del ruolo), non la cura |

Che cosa è emerso scrivendoli:

* **F1 vale per il primo gestore.** `gestori` è un singleton di installazione (`E_GESTORE_SINGLETON_VIOLATO`,
  `trgfn_gestori_guard` e `uq_gestori_singleton`): il soggetto spento riceve la riga del gestore solo dove un
  gestore non c'è ancora, cioè all'impianto. Dove c'è già (dbdev ne ha uno, letto il 2026-12-14) i casi 3-5 vanno
  in `skip()` col motivo; in CI e sullo scratch girano. Il 3 e il 4 scrivono in una sotto-transazione annullata,
  così non si occupano il posto a vicenda.
* **F2 e F11 asseriscono l'invariante** perché la forma della cura non è decisa: il secondo invito può riusare la
  veste o rifiutarsi, lo spostamento del conto può rifiutarsi o portarsi dietro la veste. Il giro sceglie, e allora
  il caso 2 dei due file si stringe sul codice.
* **F8: le funzioni da chiudere sono sei, non sette.** `fn_check_decisione_iscrizione` la legge anche
  `anagrafiche.vw_iscrizioni_azioni`, che è `security_invoker`: l'app deve poterla eseguire, e il test lo prova
  (7). Le altre sei le chiamano solo verbi DEFINER o madri già riservate (`fn_applica_crea_operatore`,
  `fn_applica_conferma_iscrizione`, `fn_esito_conferma_iscrizione`), letto sui corpi e sulle viste. L'elenco resta
  quello di F8: il censimento di D1 lo allarga col giro.
* **F10 gira da proprietario** (`pgtap-runner: owner`, col motivo): il soggetto del test è un token di un tipo che
  nessun verbo emette, e l'app non scrive `config.token_monouso`. Col vocabolario di D2 la fixture scriverà la riga
  del tipo, con «lo spegne il reset» a falso.
* **F7 è vero, e c'è un punto in più** (catalogo di dbdev, 2026-12-14). Le due `fn_ricalcola_catena_istanze_*` non
  nominano fra i chiamanti `trgfn_clienti_ricalcola_catena_istanze` e `trgfn_istanze_utilities_ricalcola_catena`.
  Il COMMENT di `trgfn_soggetti_guard_ruoli_accesi` non nomina il blocco dei titoli IVA
  (`trg_soggetti_a10_soggetti_titoli_iva_block_deact_upd`), e mette il gestore fra i ruoli «accesi finché
  esistono», mentre la vista lo dice acceso solo con la riga (è il caso di F1). `fn_utilities_emittente`: `gestita`
  legge se è accesa l'**azienda** (`ef.attivo`), e la riga di `emittenti_fiscali_utilities` non ha un `attivo`, quindi
  il COMMENT è solo ambiguo. `vw_iscrizioni_lista`: `fn_applica_conferma_iscrizione` scrive `cliente_id` solo
  quando il cliente nasce; se c'era già, resta vuoto. Sono testi: non si riproducono con un pgTAP, si correggono col
  giro.
* **F3, F4, F5, F12 sono difetti di concorrenza**: una sessione sola non li vede (guida pgTAP, «Ciò che una sessione
  sola non prova»), e due sessioni `dblink` vorrebbero fixture committate, che un pgTAP non scrive. **F13** è un
  costo, non un errore. Si provano col giro di codice: D5 e D6 (§5, Tid, 2026-12-14).

**Prove che mancano.** Nessun pgTAP chiama per nome `fn_credenziale_di_altra_persona` né
`fn_guard_credenziale_stessa_persona`: sono provate solo attraverso i verbi. Il percorso del collegamento
all'azienda (`trgfn_efba_ricalcola_catena_istanze`) non ha una prova sui lucchetti della chiave.

---

## 3. Non verificati

Segnalati dagli agenti che hanno scritto o allineato le pagine, fuori dal loro perimetro, e **non riletti sul
catalogo**:

| # | Dove | Che cosa |
| --- | --- | --- |
| N1 | guida `generazione-cliente`, «Ordine di esecuzione (visione rapida)» | Su INSERT istanza c'è la riga «normalize → non fa niente», ma sull'istanza non c'è nessun trigger `normalize`. Mancano `padri_esistenti` (`a09`) su istanza e billing account e `z90_guard_clienti_chiave_upd` sull'istanza |
| N2 | guida `architettura-multi-face-auth` | Date nel corpo alle righe 576 («Dal 2026-12-07»), 583 («Fino al 2026-12-04») e 697 («aggiornato il 2026-12-04», §8.3) |
| N3 | `_ultimo-super-admin.md` riga 74; `manual/trgfn_identita_digitali_guard_ultimo_super_admin.md` riga 83 | Dicono che il guard dell'ultimo SUPER_ADMIN sulla veste guarda solo `attivo` e le date, e che nessun test prova il cambio di credenziale, ruolo o tipo. L'intestazione di `test-vesti-sync-e-guard-v1.sql` (caso 10) dice invece che il guard scatta anche su credenziale, ruolo, tipo e `tecnica` |
| N4 | `fn_togli_revoca_veste` | Legge la veste senza `FOR UPDATE` e conta sul lucchetto di chi la chiama. `fn_emetti_invito_veste` il lucchetto lo prende; `script.fn_riattiva_utente_tecnico` non è stata guardata |
| N5 | guida `risorse-umane-e-accessi`, riga 352 | «`CLIENTE` sull'azienda di lavoro dell'operatore»: il database riceve l'azienda come argomento e controlla solo il perimetro di chi agisce. È il backend a passare l'azienda di lavoro |
| N6 | Note di migrazione delle pagine dell'iscrizione | La check della decisione è datata 2026-12-08 (dal prefisso dei changeSet), mentre `manual/vw_iscrizioni_azioni.md` dice 2026-12-09 (dal commit). Va scelta una data sola |

**Esito (sessione DB, 2026-12-14, sul catalogo di dbdev).** Tutti e sei reggono; nessuno è un difetto di codice.

* **N1** ✅ regge. Sull'istanza non c'è nessun `normalize`; mancavano `a09_padri_esistenti` su istanza e billing
  account, il clone del catasto all'INSERT e `z90_guard_clienti_chiave_upd`. Corretti lo schema rapido, le due
  tabelle di dettaglio e il «Vedi anche» di `generazione-cliente`.
* **N2** ✅ regge, e le date nel corpo erano sei, non tre (anche Q-PROFILO-1, «aggiornato il 2026-12-11», «dal
  2026-12-12»). Riscritte al presente; la provenienza non resta nella guida (nessuna guida ha «Note di migrazione»):
  sta nei brief e nella storia.
* **N3** ✅ regge, ed era più largo. Il guard della veste scatta anche su credenziale, rapporto, ruolo applicativo e
  `tecnica`, e il corpo li tratta come una riduzione della garanzia; il guard del rapporto scatta anche sul DELETE
  (`trg_risorse_umane_a10_guard_ultimo_super_admin_dlt`). Dal «Che cosa oggi non vede» di `_ultimo-super-admin`
  escono la veste spostata e la cancellazione del rapporto; resta il profilo che cambia tipo (nessun lucchetto e
  nessun guard su `config.profili_accesso.tipo`). Corrette anche le pagine dei due guard; i casi 10 e 11 del test
  provano solo la forma, ed è scritto.
* **N4** ✅ vero sul corpo, non è un difetto. `fn_togli_revoca_veste` non prende lucchetti; l'invito blocca la veste
  prima, la riattivazione del tecnico no. La quaterna letta è quella del permesso e della modifica, che rilegge le
  righe quando le scrive: una veste spostata nel frattempo esce dalla quaterna e tiene il suo segno. Scritto nella
  pagina; l'`EXECUTE` è del solo proprietario.
* **N5** ✅ regge. `fn_invita_veste` riceve l'azienda (`p_emittente_soggetto_ruolo_id`), e il permesso la vuole nel
  perimetro di chi agisce: l'azienda di lavoro la passa il backend. Corretta la riga della guida
  `risorse-umane-e-accessi`, con la riattivazione del tecnico fra chi arriva a `fn_togli_revoca_veste`.
* **N6** ✅ regge. La data del fatto è quella del commit che l'ha portato, non il prefisso del changeSet: la check
  della decisione, l'approva, il rifiuta («chiede chi può decidere») e la natura nel registra sono entrati il
  2026-12-09 (`1cfa549fb`, `80a3aa926`); il motivo diviso e la lista il 2026-12-08 (`49924e6cf`). Corrette quattro
  pagine; nel rifiuta i due fatti erano nella stessa riga.

---

## 4. Domande di modello

| # | Che cosa |
| --- | --- |
| M1 | `fn_check_verifica_soggetto` non ha eccezioni per il SUPER_ADMIN: un soggetto senza billing account non lo può verificare nessuno |
| M2 | Gli stati «è o è stato una fornitura» sono un elenco nel corpo di `fn_stati_cliente_fornitura`, non una colonna di `config.stati_cliente`: uno stato nuovo del catalogo non entra da sé |
| M3 | `fn_cliente_del_pdp` non ha chiamanti, né nel database né nel backend: la chiamano solo i pgTAP |

---

## 5. Le decisioni di Tid

| # | Domanda | Proposta | Decisione |
| --- | --- | --- | --- |
| D1 | F8: le funzioni interne perdono l'`EXECUTE` di `PUBLIC` e dell'app? | Sì, per tutte quelle che chiama solo un verbo; il `REVOKE` segue la regola §11.8 delle linee guida (dentro il loop dei grant) | ✅ Sì (Tid, 2026-12-13), col censimento di tutte le funzioni interne di `anagrafiche`, non solo le otto di F8. Le sedi di §11.8: il forward `90_end`, `v_fn_riservate`, `provision_zeroerp.sql` fase `post`, il pgTAP di postura. Il BE si adegua dopo, senza un censimento preventivo (non c'è produzione): il brief gli manda l'elenco delle funzioni chiuse |
| D2 | F9 e F10: i tipi di token diventano un elenco (un `CHECK`, o una colonna «è un invito» in un vocabolario)? | Un vocabolario dei tipi, con la colonna che dice se il token porta una veste: lo leggono l'emissione dell'invito e il reset | ✅ Il vocabolario sì, ma con due colonne invece di «porta una veste» (Tid, 2026-12-13): «è un invito» (la legge `fn_emetti_invito_veste`, F9) e «lo spegne il reset» (la legge `fn_emetti_reset_password`, F10). Le due domande non coincidono: l'OTP del piano OAuth non è un invito, e se il reset lo spenga si decide sulla sua riga |
| D3 | M1: chi verifica il soggetto senza conti? | Il SUPER_ADMIN, come negli altri guard d'azienda | ✅ Come proposto (Tid, 2026-12-13). È un cambio di modello: la guida `soggetti-e-ruoli-anagrafici`, «Il soggetto da verificare», dice che il soggetto «lo verifica l'azienda che lo serve». La guida si aggiorna nello stesso giro del codice |
| D4 | M2 e M3: la colonna su `config.stati_cliente`; il ritiro di `fn_cliente_del_pdp` | La colonna sì, per non avere l'elenco scritto nel corpo; `fn_cliente_del_pdp` resta, perché è la lettura che `fn_check_pdp_occupato` indica a chi chiede «quale cliente» | ✅ Sì a tutte e due (Tid, 2026-12-13). «Nessun chiamante nel backend» lo conferma il team BE/FE: da DB non si vede |
| F1 | Il gestore si spegne? | — | ✅ No (Tid, 2026-12-13): un gestore è sempre acceso, come lo legge già `vw_soggetti_ruoli_stato`. Quindi ogni riga di `gestori` scritta (INSERT, o UPDATE che cambia `soggetto_ruolo_id`) chiede il soggetto acceso. `trgfn_specializzazione_guard_soggetto_acceso` così com'è non si monta: legge `NEW.attivo`, che `gestori` non ha |
| F6 | Si corregge, e dove? | — | ✅ Sì, su tutte e quattro le tabelle del §2 (Tid, 2026-12-13): ogni colonna riceve un codice che parla di lei |
| D5 | F3, F4, F5, F12: come si riproducono i difetti di concorrenza? | (a) col giro di codice: il pgTAP asserisce la **forma** della cura (il lucchetto giusto nel corpo, come `vendite/test-ordini-lock-cliente`), e la corsa si prova una volta a mano con due sessioni sullo scratch, coi dati committati e poi cancellati, registrando l'esito qui. (b) un pgTAP a due sessioni `dblink` per ciascuno: oggi non si può, perché le fixture dovrebbero essere committate. Proposta: (a). F12 è latente (§2): basta la forma | ✅ (a), come proposto (Tid, 2026-12-14) |
| D6 | F13: si corregge? | È un costo, non un errore: il trigger di ogni cliente ricalcola gli stessi perimetri senza scrivere. Proposta: sì, nello stesso giro di F12, che tocca lo stesso trigger; la prova è la forma (il trigger del cliente tace quando il PDP gli arriva come copia dall'istanza) | ✅ Sì, come proposto, nel giro di F12 (Tid, 2026-12-14) |
| D7 | D4: la colonna `config.stati_cliente.fornitura` si può cambiare dopo la nascita dello stato? (emersa scrivendo il lotto 4, 2026-12-14) | No: la ferma il registro dei lucchetti (`E_STATO_CLIENTE_FORNITURA_IMMUTABILE`), alla nascita è libera. La tabella la scrive il pannello di configurazione; l'elenco nel corpo si riconosceva dal codice interno proprio perché il pannello non potesse cambiarlo (`manual/fn_stati_cliente_chiusi`). Cambiarla rifarebbe chi fa anello e chi occupa una chiave anche per i clienti già in quello stato | ✅ (2): si cambia finché nessun cliente è nello stato, con un guard dedicato al posto della riga del registro (Tid, 2026-12-14). Prima: sì al lucchetto, poi la variante: lasciarla cambiare al SUPER_ADMIN? Il rischio non dipende da chi la cambia ma dai clienti già nello stato (la catena non si ricalcola su un cambio di stato, le chiavi cambiano, un cliente senza attivazione resta fuori regola). Proposte: (1) lucchetto per tutti, com'è costruito; (2) si cambia finché nessun cliente è nello stato (un guard dedicato al posto della riga del registro); (3) un verbo del SUPER_ADMIN che controlla e ricalcola. Raccomandata (1), o (2) per correggere uno stato appena creato |
| D8 | Lotto 5: le tre funzioni dei lucchetti della catena (`fn_chiave_lucchetto_catena_pdp`, `fn_chiave_lucchetto_catena_chiave`, `fn_prendi_lucchetti_catena`) si chiudono? (emersa dal censimento, 2026-12-14) | No: non leggono tabelle, quindi il motivo di F8 non vale, e la cura di F12 le fa chiamare da un trigger INVOKER che gira come app. Il motivo si scrive nel loro COMMENT (§7.6) | ✅ Come proposto (Tid, 2026-12-14) |
| D9 | Lotto 5: come si adeguano i pgTAP che chiamano per nome una funzione chiusa? (2026-12-14) | (a) `pgtap-runner: owner` dove la funzione è il soggetto del file e non ci sono casi di RLS; (b) altrimenti il caso passa per il lettore pubblico che la chiama, e resta come app (§7.6) | ✅ Come proposto (Tid, 2026-12-14) |

---

## 6. Il giro di F6 (2026-12-14)

### 6.1 Che cosa cambia

Le sei colonne restano ferme come prima: cambia solo il codice con cui il lucchetto rifiuta la modifica. Ogni colonna
riceve un codice che dice il suo significato, come `E_PDP_PUNTO_IMMUTABILE` e `E_EMITTENTE_SOGGETTO_IMMUTABILE`:

| Colonna | Codice |
| --- | --- |
| `anagrafiche.emittenti_fiscali_porte.emittente_soggetto_ruolo_id` | `E_PORTA_AZIENDA_IMMUTABILE` |
| `anagrafiche.emittenti_fiscali_utilities.emittente_soggetto_ruolo_id`, `utility_id` | `E_UTILITY_GESTITA_IMMUTABILE` |
| `anagrafiche.emittenti_fiscali_billing_account.utility_id` | `E_BA_COLLEGAMENTO_UTILITY_IMMUTABILE` |
| `config.utilities_tipi_ruolo.utility_id`, `tipo_ruolo_id` | `E_UTILITY_TIPO_RUOLO_IMMUTABILE` |

I quattro codici sono `CONFLITTO_STATO`, come gli altri lucchetti, e hanno una frase italiana senza segnaposto (il nome
della colonna arriva nel contesto, `campo`). Il lucchetto è un trigger generato: lo dichiara il registro
`dbops.automation_lock_columns` e lo monta il runner. Quindi la correzione sta nel registro, non in un DDL sul trigger
(linee guida SQL §11.5).

### 6.2 I file

* `80_data/sql/dbops/automation_lock_columns.csv`: le sei righe, cambia solo `error_code`;
* `80_data/sql/config/codici_errore.csv` e `messaggi_errore.csv`: i quattro codici, con le frasi (id 1665 … 1668;
  il massimo era 1664, sul CSV, sullo scratch e su dbdev);
* `90_end/20261213-01-provision-lock-codici-chiavi-emittente-utility-mctit.yaml`: rigira il runner dei lock su
  `anagrafiche` e `config`, perché su dbdev il job dei lock è serale. Le preCondition chiedono le sei righe col codice
  nuovo e i quattro codici vivi con la frase, così il changeSet non può passare a vuoto. Stesso stampo di
  `20261121-09`;
* `db/pgtap/anagrafiche/test-lucchetti-chiavi-emittente-utility-v1.sql` (plan 3): i sei lucchetti vivi coi codici
  nuovi, letti dai trigger attraverso `dbops.vw_non_editable_fields`; i quattro codici della classe giusta con la
  frase; un `UPDATE` vero sull'azienda di una utility gestita, con le due aziende costruite dal builder;
* le pagine che citavano il codice vecchio su queste colonne: `_porte-azienda`, `emittenti_fiscali_porte`,
  `emittenti_fiscali_utilities`, `trgfn_emittenti_fiscali_ba_set_utility`, `config/utilities_tipi_ruolo`.

Nessuna funzione PL/pgSQL nuova o cambiata, quindi niente `%TYPE` da ancorare.

**Guide verificate** (`scripts/guide_coinvolte.py` sui file del giro, 2026-12-14): `emittenti-fiscali`,
`automazione-db` e `Messaggi-di-Errore-e-Generazione-Log` sono coerenti. La prima cita `E_CODICE_NON_MODIFICABILE`
solo per la sigla, che è un codice e lo tiene. Nessuna guida cita il codice di queste sei colonne.

### 6.3 La prova (scratch, 2026-12-14)

`scripts/prova_changeset.py` con una SIMULAZIONE dei tre mirror in testa (le righe generate dai CSV; non prova il
caricatore) e il `90_end`:

| pgTAP | Senza | Con |
| --- | --- | --- |
| `anagrafiche/test-lucchetti-chiavi-emittente-utility-v1` | 0/3 | 3/3 |
| `dbops/test-lock-columns-convergenza` (il presidio 4: nessun lock diverge dal registro) | 30/30 | 30/30 |
| `vendite/test-parametri-importo-utility-v1` (19-20: il lucchetto delle utility gestite) | 24/24 | 24/24 |
| `anagrafiche/test-emittente-soggetto-immutabile-v1` | 3/3 | 3/3 |
| `dbops/test-immutabilita-parla-per-prima-v1` | 10/10 | 10/10 |
| `anagrafiche/test-porte-emittente-v1` | 22/22 | 22/22 |

Il test nuovo è rosso senza il giro e verde con: è la sua prova di mutazione. Le preCondition del `90_end` si leggono
prima della simulazione, e sullo scratch danno 0: sul database vero i mirror di `80_data` girano prima, nello stesso
migrate. Su dbdev si lanciano gli stessi sei pgTAP come app: ✅ verdi il 2026-12-14 (Tid), dopo l'apply.

### 6.4 Richiesta al team BE/FE

Il DB emette i codici nuovi dall'apply: il DB cambia per primo, e il BE si adegua dopo (non c'è produzione).

* **R-F6-1**: rigenerare `error_policies_generated.py` da `config.vw_codici_errore_identita`. Ci sono quattro codici
  nuovi, e senza la rigenerazione il controllo in CI è rosso.
* **R-F6-2**: censire chi aspetta `E_CODICE_NON_MODIFICABILE` dalla modifica di queste sei colonne (test, mappe dei
  messaggi, form delle porte, delle utility gestite, del collegamento cliente–azienda e della matrice utility–tipo di
  ruolo) e portarlo al codice nuovo. L'elenco non è chiuso: va cercato per codice, non solo nei file noti.

**Esito (team BE/FE, 2026-12-14, `dev/backend-tid`)**:
* R-F6-1 ✅ `error_policies_generated.py` rigenerato: entrano i quattro codici, tutti `CONFLITTO_STATO`, nessuna
  classe cambiata; `--check` pulito. I quattro hanno anche il ripiego senza segnaposto in
  `error_messages_fallback.py` (la frase del catalogo, che non ne ha). Verdi `test_error_policies_classi` (coi due
  cancelli dei ripieghi), `test_error_policies_divergenza_db`, `test_error_codes_declared_guardrail` e
  `test_ui_action_e_canale_campi`, con `ZEROERP_TEST_DB_E2E=1`.
* R-F6-2 ✅ cercato per codice e per frase in `backend/` e `frontend/src`. Un solo lettore parlava di queste colonne:
  la docstring di `EmittentiFiscaliUtilitiesRepository`, corretta. Nessun test, nessuna mappa dei messaggi e nessun
  form aspettava il codice: i form leggono le colonne ferme da `non_editable_fields`, che non è cambiato. Le altre
  citazioni di `E_CODICE_NON_MODIFICABILE` (articoli, specializzazioni, emittente, `config_crud`) riguardano colonne
  `codice` o il codice in generale, e restano.

---

## 7. Il giro di codice (dal 2026-12-14)

Range da `20261214-27` (Tid, 2026-12-14). Un lotto per famiglia di oggetti: ognuno ha i suoi changeSet, la sua
prova sullo scratch, le sue pagine, e si applica da solo. I pgTAP del §2.1 entrano nel commit del lotto che li fa
verdi.

| Lotto | Difetti e decisioni | Oggetti |
| --- | --- | --- |
| 1 | F1; F7 per il guard dei ruoli accesi | `trgfn_specializzazione_guard_soggetto_acceso` su `gestori`; il COMMENT di `trgfn_soggetti_guard_ruoli_accesi` |
| 2 | D2: F9, F10 | il vocabolario dei tipi di token; `fn_emetti_invito_veste`, `fn_emetti_reset_password` |
| 3 | F2, F11 | `fn_invita_veste`; il collegamento del conto all'azienda |
| 4 | D3, D4 | `fn_check_verifica_soggetto`; `config.stati_cliente`, `fn_stati_cliente_fornitura` |
| 5 | D1: F8 | il censimento delle funzioni interne di `anagrafiche`, le quattro sedi di §11.8 |
| 6 | D5, D6: F3, F4, F5, F12, F13; il resto di F7 | i lucchetti di filiali, porte e catena; i COMMENT |
| residuo | K1 … K5 (§7.8) | le chiavi dei lucchetti fuori da `anagrafiche` |

### 7.1 Lotto 1 — il gestore nasce su un soggetto acceso (2026-12-14)

* `20_code/anagrafiche/20261214-27-update-trgfn-specializzazione-guard-soggetto-acceso-gestore`: la funzione resta
  una (regola del 2) e prende il sesto montaggio, `trg_gestori_z10_guard_soggetto_acceso_ins_upd`. Se la tabella ha
  l'interruttore lo dice il catalogo (`pg_attribute` del `TG_RELID`); la tabella senza `attivo` è sempre accesa, e la
  riga si giudica quando nasce e quando cambia ruolo. ⚠️ `attivo` si legge dalla riga in `jsonb`, non da
  `NEW.attivo`: `dbops/test-riferimenti-morti-v1` passa ogni funzione trigger a `plpgsql_check` per ciascuna tabella
  su cui è montata, e su `gestori` `NEW.attivo` non compila. Sul gestore il campo del rifiuto è
  `soggetto_ruolo_id`. Il singleton (`a10`) parla prima, il lucchetto del ruolo (`a03`) anche.
* `20_code/anagrafiche/20261214-28-comment-trgfn-soggetti-guard-ruoli-accesi`: solo il COMMENT (F7): il gestore è
  acceso quando la sua riga c'è, e lo spegnimento lo fermano anche i titoli IVA attivi.
* `%TYPE`: le due variabili che riflettono una colonna sono ancorate; le tre booleane senza colonna dietro (l'
  interruttore della tabella, `attivo` letto da una riga di tabella variabile) hanno il tipo esplicito con la
  ragione.
* Nessun seed scrive `gestori`: la scrivono l'applicazione e `dbops.fn_pgtap_crea_gestore`, che costruisce il
  soggetto acceso.

**Prova (scratch, 2026-12-14)**, `scripts/prova_changeset.py` coi due file:

| pgTAP | Senza | Con |
| --- | --- | --- |
| `anagrafiche/test-gestore-soggetto-acceso-v1` | 4/5 | 5/5 |
| `anagrafiche/test-spegnimento-soggetto-v1` | 19/19 | 19/19 |
| `dbops/test-riferimenti-morti-v1` (`plpgsql_check` su ogni montaggio) | 12/12 | 12/12 |
| `anagrafiche/test-ruoli-impresa-psp-vettore-gestore-v1` | 22/22 | 22/22 |
| `anagrafiche/test-ruolo-acceso-v1` | 22/22 | 22/22 |
| `dbops/test-immutabilita-parla-per-prima-v1` | 10/10 | 10/10 |

Su dbdev un gestore c'è già: lì i casi 3-5 del test nuovo vanno in `skip()` col motivo. `guardrail_forme_changeset`
verde.

**Guide verificate** (`scripts/guide_coinvolte.py`, 2026-12-14): `soggetti-e-ruoli-anagrafici` coerente (dice già
che una specializzazione non si accende su un soggetto spento, e che il gestore è acceso se la riga c'è); la nota
`_soggetto-acceso` era indietro e porta ora il gestore fra i montaggi; la pagina
`manual/trgfn_specializzazione_guard_soggetto_acceso` perde la sezione «⚠️ Che cosa oggi non copre», che diceva
solo il gestore, e prende il test nuovo; `manual/trgfn_soggetti_guard_ruoli_accesi` coerente (nomina già i titoli
IVA).

**Nessuna richiesta al team BE/FE**: il codice d'errore c'era già, e nessuna schermata scrive un gestore su un
soggetto spento.

### 7.2 Lotto 2 — i tipi di token diventano un vocabolario (D2: F9, F10; 2026-12-14)

| ChangeSet | Che cosa |
| --- | --- |
| `00_schema/config/20261214-29-create-tipi-token-monouso` | `config.tipi_token_monouso`: `codice_interno` (la chiave della FK), `descrizione`, `invito`, `spento_dal_reset`. Niente `codice`, `ordine`, `attivo`: nessuna schermata lo mostra, un tipo nasce col software |
| `80_data/changelog/20261214-30-seed-tipi-token-monouso` + `sql/config/tipi_token_monouso.csv` | seed di catalogo (§11.7), chiave `codice_interno`: i sei tipi d'invito delle tre porte (`invito`), `RESET_PASSWORD` (`spento_dal_reset`), `ISCRIZIONE` (né l'uno né l'altro) |
| `80_data/changelog/20261214-31-fk-token-monouso-tipi-token-monouso` | la FK `config.token_monouso.tipo` → `codice_interno`, in `80_data` dopo il seed; il COMMENT della colonna. Il tipo che l'elenco non ha lo rifiuta prima l'automazione `PADRI_ESISTENTI`, già montata sul token e che legge le FK a runtime: `E_PADRE_INESISTENTE` |
| `20_code/anagrafiche/20261214-32-update-fn-emetti-invito-veste-tipi-d-invito` | F9: il tipo dev'essere una riga con `invito`; ogni altro, `E_SCRIPT_CHIAMATA_NON_VALIDA` (prima: esclusi per nome `RESET_PASSWORD` e `ISCRIZIONE`) |
| `20_code/config/20261214-33-update-fn-spegni-token-pendenti-tipi-del-reset` | F10: con `p_identita_id` NULL (lo chiama solo il reset) spegne i token pendenti della credenziale dei tipi con `spento_dal_reset`, con la veste o senza; il ramo della veste non cambia |
| `20_code/anagrafiche/20261214-34-comment-fn-emetti-reset-password-tipi-del-reset` | il COMMENT del reset: quali token spegne |
| `90_end/20261214-35-postura-tipi-token-monouso` | all'app solo `SELECT` (§11.8); le altre due sedi: la voce in `v_tabelle_sola_lettura_app` del loop `ci_apply/20260205-41` e il blocco «I TIPI DI TOKEN MONOUSO» di `provision_zeroerp.sql`, fase post |

⚠️ Il loop `ci_apply/20260205-41` e `scripts/sql/provision_zeroerp.sql` li tocca anche la sessione dei pagamenti:
una voce in coda all'elenco e un blocco dopo il suo. Al commit si includono solo queste righe.

**I pgTAP.** I due rossi della riga 5 si fanno verdi: `test-invito-solo-tipi-d-invito-v1` (il tipo inventato lo
rifiuta il verbo) e `test-reset-spegne-solo-i-suoi-token-v1`, la cui fixture scrive ora la riga del tipo nuovo con
`spento_dal_reset` falso (resta da proprietario: l'app non scrive né il token né il vocabolario).
`config/test-token-sede-unica-v1` scriveva token di tipo `CONFERMA_ISCRIZIONE`, che nessun verbo usa: con la FK
diventano `ISCRIZIONE`, e il caso 19 nuovo prova il tipo inventato (`E_PADRE_INESISTENTE`).
`config/test-token-postura-app-v1` prende i casi 7 (all'app e a PUBLIC solo `SELECT`) e 8 (l'app legge, DML
`42501`): è il presidio delle tre sedi.

**Prova (scratch, 2026-12-14)**: i sette changeSet, col mirror simulato dal CSV al posto del `-30` e il giro
`ci_apply` simulato in coda.

| pgTAP | Senza | Con |
| --- | --- | --- |
| `anagrafiche/test-invito-solo-tipi-d-invito-v1` | 1/2 | 2/2 |
| `anagrafiche/test-reset-spegne-solo-i-suoi-token-v1` | interrotto (la tabella non c'è) | 2/2 |
| `config/test-token-sede-unica-v1` | 18/19 | 19/19 |
| `config/test-token-verbi-v1` | 26/26 | 26/26 |
| `config/test-token-postura-app-v1` | interrotto | 5/8: 2, 5, 8 rossi per costruzione da proprietario (il file lo dichiara); 7, che legge l'ACL, verde |
| 14 pgTAP che scrivono token o vesti (iscrizione, area accessi, vesti, porte, credenziale, riattivazione) | | nessun rosso nuovo; `test-veste-revocata`, `test-veste-accensione-invito-fixture`, `rls/test-rls-vesti-scope-emittente` hanno da proprietario gli stessi rossi senza e con |
| `dbops`: comment-al-presente, corpo-senza-commenti, fk-index-policy, fk-nome-dice-cosa-porta, padri-esistenti, riferimenti-morti, storico-scope-policy, definer-senza-public, lucchetto-colonne, security-definer-search-path, nomi-e-chiavi-registri, postura-proprietario-rls | verdi | verdi |

⚠️ Il caso 8 del test di postura non si è potuto provare come app: sullo scratch il proprietario non può
`SET ROLE zeroerp_app`. Lo prova il runner di Tid. Guardrail: forme, preambolo, testo di catalogo, COMMENT al
presente, preCondition/seed, runOnChange, letterali, timestamp, GRANT batch: verdi.

**Guide e note** (`scripts/guide_coinvolte.py`, 2026-12-14):

* `architettura-multi-face-auth` indietro: elencava i tipi di ogni porta senza dire dove stanno. Prende il
  paragrafo sull'elenco: un tipo nuovo entra nel seed prima che il backend lo emetta.
* `risorse-umane-e-accessi`, `architettura-permessi-e-autorizzazioni`: coerenti (nominano i verbi, non i tipi).
* `_veste-esterna` indietro («il database esclude soltanto i tipi degli altri due flussi»), `_reset-password`
  indietro (spegneva «i link di reset»): aggiornate. `_iscrizione` coerente.
* Pagine `manual/`: nuova `config/tipi_token_monouso`; aggiornate `config/token_monouso` (il tipo non è più testo
  libero; la tabella dei tipi porta `ISCRIZIONE` col suo nome), `fn_emetti_invito_veste`,
  `fn_emetti_reset_password`. `config.fn_spegni_token_pendenti` non ha pagina `manual/`: basta il COMMENT.

**Nessuna richiesta al team BE/FE.** I tipi che il backend scrive (`apps/core/services/invito_veste.py`: le tre
porte; il reset e la domanda li scrivono i verbi) sono tutti nel seed; `ISCRIZIONE_CONFERMA` e `RESET_REQUIRED`,
gli altri due codici in maiuscolo del backend, non sono tipi di token (il template della domanda, un modo della
pipeline). Da sapere: un tipo di token nuovo è prima una riga del CSV, lavoro DB.

### 7.3 Lotto 3 — le vesti: l'invito che riusa, il conto che cambia azienda (F2, F11; 2026-12-14)

**Le forme, decise da Tid il 2026-12-14** (§2.1 lasciava la scelta al giro):

* **F2: il secondo invito riusa la veste.** È ciò che fa già il backend (un referente già invitato è un
  reinvio). L'alternativa, un rifiuto con un codice nuovo, chiedeva al backend un ramo in più.
* **F11: lo spostamento del conto si ferma solo sulle vesti accese.** Fatto letto sul catalogo il 2026-12-14:
  **nessun verbo cancella una veste** (la cancella solo la fixture `dbops.fn_pgtap_cancella_veste`). Fermarsi su
  ogni veste, anche revocata, avrebbe reso immobile il conto di un cliente invitato una volta. Far seguire la
  veste al conto avrebbe cambiato in silenzio da quale azienda il cliente vede. La veste spenta o revocata rimasta
  sull'azienda di prima la ferma il guard della veste quando si riaccende.

**Le strade di F11, censite sul catalogo (2026-12-14).** L'azienda di un conto è quella del suo collegamento, poi
la predefinita (`script.fn_get_ba_emittente_sr_id_installazione`). Il collegamento non si cancella e non passa a
un altro conto, il billing account non si cancella (i tre `a03` senza porte), il suo ruolo è immutabile
(`lock_columns`), e ogni billing account nasce col suo collegamento: la predefinita non decide l'azienda di nessun
cliente. Il «conto che sparisce» del §2 non è una strada. Resta il cambio d'azienda del collegamento di un conto
senza storia.

| ChangeSet | Che cosa |
| --- | --- |
| `20_code/anagrafiche/20261214-36-update-fn-invita-veste-riusa-la-veste` | F2: trovata la credenziale (sotto il lucchetto sull'email della madre), il verbo cerca la veste della quaterna e la rende com'è; senza, la crea spenta come prima. Fra due vesti nate prima della cura vince l'accesa, poi la più vecchia. Firma invariata |
| `20_code/anagrafiche/20261214-37-update-trgfn-identita-digitali-guard-conto-azienda-accensione` | il guard della veste guarda anche `attivo`: controlla alla nascita, ai cambi della chiave e all'accensione; tace sul cambio che lascia la chiave e trova la veste spenta (la revoca passa sempre) |
| `20_code/anagrafiche/20261214-38-create-trgfn-efba-guard-vesti-accese-conto` | F11: trigger differito `a10` sul collegamento che cambia azienda (non sulla predefinita): se il conto era l'ultimo del ruolo con l'azienda di prima e lì c'è una veste `CLIENTE` accesa, `E_VESTE_AZIENDA_SENZA_CONTO`, il codice dell'invariante |
| `80_data/sql/config/codici_errore.csv`, `messaggi_errore.csv` | `E_VESTE_AZIENDA_SENZA_CONTO`: la descrizione nomina le due strade; il suggerimento dice di revocare prima l'accesso. ⚠️ I due CSV li ha modificati anche la sessione dei pagamenti: al commit, solo questa riga |

**I pgTAP.** `test-invito-stessa-quaterna-v1`: il caso 2 si stringe sulla forma (il secondo invito rende la stessa
veste). `test-veste-cliente-conto-che-cambia-v1` riscritto sulla forma (plan 7): con la veste accesa il
collegamento non si sposta (2); revocata, sì (3); la revoca di nuovo, sull'azienda senza conti, passa (4); nessuna
veste accesa senza conti (5); il nuovo invito toglie la revoca e passa (6); l'accensione si ferma (7). Una veste
revocata non si riaccende direttamente: lo ferma prima `E_VESTE_REVOCATA`, per questo 6 viene prima di 7.

**Prova (scratch, 2026-12-14)**:

| pgTAP | Senza | Con |
| --- | --- | --- |
| `anagrafiche/test-invito-stessa-quaterna-v1` | 1/3 | 3/3 |
| `anagrafiche/test-veste-cliente-conto-che-cambia-v1` | 5/7 (rossi 2 e 7, le due cure) | 7/7 |
| 114 pgTAP che nominano vesti, collegamenti dei conti, invito, accensione, conferma o approvazione dell'iscrizione | | nessun rosso nuovo: 99 verdi senza e con; 15 con gli stessi rossi senza e con (perimetro di RLS da proprietario, per costruzione; `config/test-token-sede-unica-v1` 19 è il caso del lotto 2, che questa prova non porta) |

Guardrail: forme, preambolo, testo di catalogo, COMMENT al presente, letterali, timestamp, runOnChange,
preCondition/seed, DDL su trigger di automazione: verdi.

**Guide e note** (`scripts/guide_coinvolte.py`, 2026-12-14):

* `_veste-esterna` indietro: diceva che l'invito crea «sempre una veste nuova», e aveva «⚠️ Che cosa oggi non
  copre» coi due difetti. L'invito ora riusa, e la sezione diventa «Il conto che cambia azienda dopo».
* `_emittente-del-billing-account` e la guida `emittenti-fiscali`: i cancelli del cambio d'azienda sono sei, col
  nuovo.
* `risorse-umane-e-accessi`: la riga dell'invito dice il riuso.
* `architettura-multi-face-auth`, `architettura-permessi-e-autorizzazioni`, `soggetti-e-ruoli-anagrafici`,
  `generazione-cliente`, `_credenziale-dell-email`: coerenti (non dicono né il riuso né il conto che cambia
  azienda).
* Pagine `manual/`: nuova `trgfn_efba_guard_vesti_accese_conto`; aggiornate `fn_invita_veste` e
  `trgfn_identita_digitali_guard_conto_azienda`.

**Richiesta al team BE** (elenco chiuso):

1. Rigenerare `backend/apps/core/services/error_policies_generated.py`: è cambiata la descrizione di
   `E_VESTE_AZIENDA_SENZA_CONTO` (la classe, `CONFLITTO_STATO`, resta).
2. Nello stesso codice è cambiato anche il suggerimento in `messaggi_errore.csv` («Se l'ultimo conto passa a
   un'altra azienda, revocare prima l'accesso del cliente da quella di prima»): se
   `backend/apps/core/services/error_messages_fallback.py` riporta il suggerimento, si allinea (aggiunto da
   `/verifica-db`, 2026-12-14).

Nient'altro. Il backend non cambia oggi l'azienda di un conto già nato: l'unico `UPDATE` del collegamento
(`emittenti_fiscali_repository.py`, `imposta_predefinita`) tocca la riga predefinita, che il guard non giudica.
Il riuso della veste di F2 non cambia ciò che il backend riceve: lui cerca già la veste prima di invitare.

**Esito (team BE/FE, 2026-12-15)**: niente da modificare. `error_policies_generated.py` porta già la descrizione
nuova di `E_VESTE_AZIENDA_SENZA_CONTO` (rigenerato con un giro precedente; `--check` pulito).
`error_messages_fallback.py` riporta solo la frase, non il suggerimento.

### 7.4 `/verifica-db` dei lotti 1 … 3 (2026-12-14)

Sui file non applicati (nessun `20261214-*` è nel `databasechangelog` di dbdev né dello scratch). Corretto:

* `20261214-38`: la `trgfn_efba_guard_vesti_accese_conto`, `SECURITY DEFINER`, nasceva eseguibile da PUBLIC;
  prende il suo `REVOKE … FROM PUBLIC`, come il gemello `trgfn_identita_digitali_guard_conto_azienda`
  (`20261203-53`). Senza, `dbops/test-definer-senza-public-v1` 1 è rosso su dbdev fino al primo `db-ci-apply`
  (nella prova era il solo rosso nuovo).
* `20261214-32`: il `comment:` del changeSet portava una riga di un altro brief, rimasta da un copia-incolla.
* Pagine `manual/` rimaste indietro: `gestori` (il trigger nuovo, `E_RUOLO_SOGGETTO_SPENTO`, il test),
  `emittenti_fiscali_billing_account` (il cancello delle vesti accese, il codice, il test), `identita_digitali` (il
  guard della veste controlla anche all'accensione).
* `test-gestore-soggetto-acceso-v1`: l'intestazione diceva «rosso fino alla correzione», la cura è nel lotto; prende
  la riga `ChangeSet:`. `test-veste-cliente-conto-che-cambia-v1`: l'elenco diceva `plan 6`, il file ne ha 7.
* La richiesta al team BE del §7.3 prende il punto 2 (il suggerimento cambiato).

**Guide verificate in più** (`guide_coinvolte.py` sui tre lotti, che le §7.1 … §7.3 non nominavano): tutte
coerenti. `_guard-di-ruolo` (non guarda il soggetto, lo fanno altri trigger), `_chiave-unica-cliente` e
`gestione-delle-istanze-utility` (il cambio d'azienda del conto, per la chiave e la catena: il cancello nuovo non le
tocca), `_sincronizzazione-accesso` (i trigger di sync della veste, non il guard del conto), `automazione-db`
(PADRI_ESISTENTI legge le FK a runtime: è ciò su cui conta `20261214-31`), `pgtap-come-si-scrive-un-test` (la
fixture del gestore costruisce il soggetto acceso), `uso-di-obsoleto` (nomina la tabella dei collegamenti, non i
suoi guard). Orfano `config.fn_spegni_token_pendenti`: dettaglio interno, ha il COMMENT.

**Prova (scratch)**, i tredici file nell'ordine fase → numero, col mirror del `-30` simulato dal CSV e il giro
delle automazioni di `ci_apply` in coda: estratto intero, catalogo identico dopo il `ROLLBACK`. I sei pgTAP del §2.1
come atteso (cinque verdi con la cura; `test-funzioni-interne-riservate-v1` 1-6 rossi, è del lotto 5);
`test-token-sede-unica-v1` 19/19, `test-token-verbi-v1` 26/26, `test-token-postura-app-v1` 5/8 (2, 5, 8 da
proprietario per costruzione); i vicini (spegnimento, ruoli e gestore, vesti per azienda, invito, collegamento
sempre presente, storia del cambio d'azienda, iscrizione, `dbops` riferimenti-morti, definer-senza-public,
comment-al-presente, padri-esistenti) uguali senza e con; `test-veste-revocata-v1` interrotto da proprietario
senza e con, come prima. `pre-commit` sui file del perimetro: verde.

⚠️ `test-funzioni-interne-riservate-v1` è rosso finché il lotto 5 non c'è: non entra nel commit dei lotti 1 … 3.

**Su dbdev (Tid, 2026-12-14)**: i dodici changeSet `20261214-27` … `-38` sono `EXECUTED`; i pgTAP come atteso,
`test-funzioni-interne-riservate-v1` compreso (1-6 rossi, è F8 del lotto 5; 7, la controprova, verde); la doc
auto-generata rigenerata.


### 7.5 Lotto 4 — il soggetto che nessuna azienda serve, gli stati di fornitura dal catalogo (D3, D4; 2026-12-14)

**D3, cambio di modello** (Tid, 2026-12-13). La regola resta «lo verifica l'azienda che lo serve». Il SUPER_ADMIN
verifica il soggetto solo quando **nessuna azienda lo serve**, cioè quando nessun suo billing account ha un'azienda
(`fn_aziende_dei_conti_del_soggetto` non dà righe, oppure solo righe senza azienda). Quando un'azienda lo serve, anche
per il SUPER_ADMIN risponde il perimetro: tutte le aziende, o quella di lavoro, che è l'emittente attivo di sessione
(`script.fn_check_user_emittente_scope`, regola 2). Lo stampo è la finestra di correzione dell'identificativo
fiscale, che ha già l'eccezione del SUPER_ADMIN. Il motivo per l'operatore non cambia.

**D4**. «È o è stato una fornitura» diventa la colonna `config.stati_cliente.fornitura`. La funzione
`fn_stati_cliente_fornitura` resta la sede unica della domanda: ha la stessa firma e gli stessi chiamanti, ma
risponde dalla colonna. **D7** (Tid, 2026-12-14, §5): la colonna si cambia finché nessun cliente è nello stato; dopo
la ferma il guard `config.trgfn_stati_cliente_guard_fornitura_in_uso`, con `E_STATO_CLIENTE_FORNITURA_IN_USO`.

| ChangeSet | Che cosa |
| --- | --- |
| `00_schema/config/20261214-39-alter-stati-cliente-add-fornitura` | `fornitura boolean NOT NULL DEFAULT false`, col COMMENT. Il valore arriva dal CSV; un backfill per `codice_interno` sui database già popolati, no-op da zero (precedente `20261024-07`): scrive il valore prima che nasca il guard, e il mirror che passa dopo lo riscrive uguale. Senza, su dbdev il mirror cambierebbe la colonna su stati con clienti, e il guard lo rifiuterebbe |
| `80_data/sql/config/stati_cliente.csv` + mirror `20250813-04` | la colonna in coda (vera su `AT`, `RS`, `SF`, `SC`, `CH`, `CM`, `CW`, `CF`) e la sua riga `- column:` nel mirror `runOnChange` |
| `20_code/anagrafiche/20261214-40-update-fn-stati-cliente-fornitura-dalla-colonna` | dalla colonna, in ordine di codice interno; elenco vuoto se nessuno stato è di fornitura. `STABLE` (era `IMMUTABLE`: nessun indice, vincolo, policy o vista lo chiedeva, letto su `pg_depend` e sui corpi). `BEGIN ATOMIC` (§5c). COMMENT riscritto |
| `20_code/anagrafiche/20261214-41-…-fn-clienti-stessa-chiave-stati-una-volta`, `-42-…-fn-ricalcola-catena-istanze-pdp-stati-una-volta` | i due chiamanti di insieme prendono la funzione come sottoquery non correlata, `IN (SELECT unnest(…))`, calcolata una volta per istruzione (§13.2). Nient'altro cambia; testata ri-ancorata dalle revisioni precedenti, COMMENT e GRANT conservati |
| `20_code/anagrafiche/20261214-43-update-fn-check-verifica-soggetto-senza-aziende-super-admin` | D3: una lettura dei conti (`bool_or` sul perimetro e sull'azienda presente), poi l'eccezione del SUPER_ADMIN. COMMENT riscritto |
| `20_code/config/20261214-46-create-trgfn-stati-cliente-guard-fornitura-in-uso` | D7: il guard `a05` («non in questo stato»: torna scrivibile quando lo stato si svuota), `BEFORE UPDATE OF fornitura` col `WHEN` sul cambio. Conta ogni cliente nello stato, di qualunque azienda, acceso o no. `SECURITY DEFINER` (i clienti sono sotto RLS, e chi scrive dal pannello vede solo la sua azienda), `REVOKE` da `PUBLIC`; la frase dice il codice interno, non quanti clienti (parlerebbe delle altre aziende). `FOR UPDATE` sulla riga dello stato prima di contare: il controllo della FK di un cliente che entra tiene solo `FOR KEY SHARE`, che non ferma l'`UPDATE` della colonna. Entra nell'elenco `a05` di `dbops/test-immutabilita-parla-per-prima-v1` |
| `config/codici_errore.csv`, `config/messaggi_errore.csv` | D7: `E_STATO_CLIENTE_FORNITURA_IN_USO` (`CONFLITTO_STATO`, un segnaposto, il codice interno; messaggio id 1698: il massimo era 1697 sul CSV, sullo scratch e su dbdev). ⚠️ I due CSV dei codici li ha toccati anche la sessione dei pagamenti, solo su righe esistenti: al commit, solo le righe in coda di questo lotto |

**I pgTAP.**
* `test-stati-cliente-fornitura-dalla-colonna-v1` (plan 9): la colonna; la funzione `STABLE`; il seed; uno stato
  nuovo di fornitura che entra da sé (4) e uno che resta fuori (5); lo stato senza clienti si cambia (6); su uno
  stato con un cliente dell'azienda A l'operatore di B è rifiutato (7: come app, la controprova del `DEFINER`); la
  riscrittura identica passa (8); la funzione è `SECURITY DEFINER` (9: la forma, che vale anche da proprietario).
* `dbops/test-immutabilita-parla-per-prima-v1`: il guard nuovo nell'elenco chiuso `a05`.
* `test-verifica-soggetto-senza-aziende-v1` (plan 7): sul soggetto senza conti, l'operatore riceve il motivo (1, 2)
  e il SUPER_ADMIN lo verifica (3, 4). Sul cliente servito da A, il SUPER_ADMIN senza azienda di lavoro non riceve
  motivi (5); quello che lavora su B riceve il motivo (6, la controprova); l'operatore di A lo verifica (7).

**Prova (scratch, 2026-12-14, rifatta dopo D7)**: i sei changeSet nell'ordine fase → numero, poi una SIMULAZIONE
dei mirror generata dal CSV (gli stati, scritti tutti come fa il mirror, dopo il guard; il codice col messaggio).

| pgTAP | Senza | Con |
| --- | --- | --- |
| `anagrafiche/test-stati-cliente-fornitura-dalla-colonna-v1` | interrotto (la colonna non c'è) | 9/9 |
| lo stesso, senza il `-46` | | 7 rosso |
| lo stesso, con un `-46` mutante `INVOKER` | | 9 rosso. Il 7 resta verde: la prova gira come proprietario, senza RLS, e sullo scratch il proprietario non può fare `SET ROLE zeroerp_app`; il 7 distingue solo come app, su dbdev |
| `dbops/test-immutabilita-parla-per-prima-v1` | interrotto (la funzione non c'è) | 10/10 |
| `dbops/test-definer-senza-public-v1` | 5/5 | 5/5 |
| `storico/test-storico-tabelle-del-pannello-v1` | 9/9 | 9/9 |
| `anagrafiche/test-verifica-soggetto-senza-aziende-v1` | 2 ok, 3 rosso, poi interrotto dal verbo (4) | 7/7 |
| lo stesso, con un `-43` mutante (il SUPER_ADMIN passa sempre) | | 6 rosso: la controprova prende la cura troppo larga |
| `anagrafiche/test-soggetto-da-verificare-v1` | 20/23 | 20/23 (4, 7, 19 rossi da proprietario, per costruzione: il file lo dice) |
| `anagrafiche/test-soggetti-finestra-id-fiscale-v1` | 24/24 | 24/24 |
| `anagrafiche/test-cliente-chiusura-inclusiva-e-nascita-v1` | 13/13 | 13/13 |
| `anagrafiche/test-catena-istanze-v1` | 34/35 | 34/35 (16, una precondizione di RLS: rossa da proprietario per costruzione) |
| `anagrafiche/test-catena-istanze-cancellazione-v1` | 4/4 | 4/4 |
| `anagrafiche/test-cliente-manuale-chiave-unica-v1` | 30/30 | 30/30 |
| `dbops/test-lock-columns-convergenza` | 30/30 | 30/30 |
| `dbops/test-riferimenti-morti-v1` | 12/12 | 12/12 |
| `config/test-fn-pannello-colonne-scrivibili-v1`, `config/test-fn-pannello-scrivi-v1` | 9/9, 18/18 | 9/9, 18/18 |

Guardrail: forme, COMMENT al presente, letterali, timestamp, runOnChange, preCondition/seed, DDL su trigger di
automazione, GRANT batch, preambolo e testo di catalogo dei pgTAP: verdi. Il pre-commit è rosso solo sul controllo
i18n, per 11 chiavi `pagamenti.righe.*` dell'altro cantiere.

**Vicoli ciechi della prova** (per non riprovarli):
* `RETURNS colonna%TYPE[]` non è sintassi nella firma di una funzione: `%TYPE[]` vale solo nel `DECLARE` del
  plpgsql. Il risultato resta `varchar[]`, con la ragione scritta accanto.
* `= ANY ((SELECT f()))` il parser la legge come `ANY` di una sottoquery, e confronta il codice con l'elenco intero
  («operatore non esiste»). La forma senza tipi scritti a mano è `IN (SELECT unnest(f()))`.
* Forzare la RLS su `anagrafiche.clienti` per provare il `DEFINER` da proprietario non vale: con `FORCE` la RLS si
  applica anche al proprietario, cioè anche dentro la `DEFINER`, e il guard vero diventa cieco come il mutante.
* Il «mondo cliente» delle fixture (`fn_pgtap_crea_mondo_cliente`) non crea la riga di `anagrafiche.clienti`: il
  cliente in uno stato si crea con `fn_pgtap_crea_cliente(…, <azienda>, '<stato>')`.
* Il SUPER_ADMIN non si «porta su un'azienda» con `fn_pgtap_sposta_scope_operatore`: la whitelist non lo
  restringe, e se è l'ultimo SUPER_ADMIN attivo il cambio è vietato. Lo restringe l'emittente attivo di sessione,
  `app.current_emittente_id`.

**Guide e note** (`scripts/guide_coinvolte.py`, 2026-12-14):
* `soggetti-e-ruoli-anagrafici` **contraddetta** da D3: è il cambio di modello deciso da Tid, e la guida è
  aggiornata («Il soggetto da verificare»). Aggiornata anche la nota `_soggetto-da-verificare`.
* `_chiave-unica-cliente`: indietro (la sede dell'elenco ora legge la colonna), aggiornata. `_catena-delle-istanze`,
  `generazione-cliente`, `gestione-delle-istanze-utility` (`fn_cliente_del_pdp` resta, D4),
  `_emittente-del-billing-account`: coerenti.
* D7, rilanciato sul guard nuovo e su `config.stati_cliente`: `generazione-cliente` coerente (rimanda alla tabella
  e alla funzione, non al lucchetto); le altre guide citano solo `anagrafiche.clienti` o
  `script.fn_log_and_raise_error`, coerenti. Pagina nuova `config/manual/trgfn_stati_cliente_guard_fornitura_in_uso`;
  le pagine che dicevano «ferma dopo la nascita» ora dicono «non cambia su uno stato con clienti».
* Pagine `manual/` aggiornate: `fn_stati_cliente_fornitura` (perde «⚠️ Uno stato nuovo si decide qui»),
  `fn_check_verifica_soggetto` (perde «nessuno lo può verificare»), `fn_stati_cliente_chiusi` («la stessa scelta
  della sede gemella» non era più vera), `config/stati_cliente`. Quest'ultima era indietro anche su fatti più
  vecchi, corretti dalla scheda auto-generata: diceva `CHECK` che non esistono, e nomi di trigger e codici vecchi.

**Verifica (`/verifica-db`, 2026-12-14).** Nessun difetto nei changeSet. I corpi di `-41` e `-42` confrontati con
`pg_get_functiondef` su dbdev: cambia solo il predicato degli stati, le proprietà sono ripetute. I chiamanti di
`fn_stati_cliente_fornitura` cercati sul catalogo: quattro, i due di insieme in questo lotto, gli altri due
(`trgfn_clienti_guard_stato_date`, `dbops.fn_pgtap_crea_cliente`) la chiamano una volta per riga. La colonna nuova
non chiede niente allo storico (snapshot della riga intera), e non ha scrittori SQL di `config.stati_cliente` fuori
dal mirror. Prova rifatta con la simulazione del mirror generata dal CSV: 9/9, 7/7, 10/10, 30/30, 34/35 (16, il
rosso da proprietario), 5/5; cancelli statici verdi. Due correzioni, nei file non applicati:

* `messaggi_errore.csv`, id 1698: la frase diceva *«se è una fornitura non si cambia più»*, che si legge come «lo
  stato non si cambia», e la causa cominciava con *«Lo direbbe anche…»*, senza soggetto. Ora: *«Lo stato del
  cliente %s ha già dei clienti: non si può più cambiare se è una fornitura.»*, con la causa che dice che cosa
  cambierebbe per i clienti già nello stato. Stesso segnaposto; nessun pgTAP e nessuna pagina citano la frase.
* `test-stati-cliente-fornitura-dalla-colonna-v1`: l'intestazione diceva «plan 7», il piano è 9.

**Su dbdev (Tid, 2026-12-14)**: i changeSet `20261214-39` … `-43` e `-46` applicati; i pgTAP del lotto verdi come
app, compreso il caso 7 del test della fornitura, l'unico che distingue il guard `DEFINER` solo come app; doc
rigenerata; committato lo stesso giorno.

**Richiesta al team BE/FE** (il DB cambia per primo; elenco chiuso tranne il punto 3):
1. Rigenerare `error_policies_generated.py`: c'è il codice nuovo `E_STATO_CLIENTE_FORNITURA_IN_USO`
   (`CONFLITTO_STATO`), con un segnaposto (il codice interno dello stato); se serve, il ripiego in
   `error_messages_fallback.py`.
2. Il pannello di configurazione di `config.stati_cliente` riceve la colonna `fornitura`: serve l'etichetta della
   colonna. Resta modificabile; su uno stato con clienti il salvataggio che la cambia riceve
   `E_STATO_CLIENTE_FORNITURA_IN_USO` (campo `fornitura`).
3. Censire chi, nel backend o nel frontend, ripete l'elenco degli stati di fornitura (`AT`, `RS`, `SF`, `SC`,
   `CH`, `CM`, `CW`, `CF`, o «non `AN`/`PR`/`AG`»): va cercato per valore, non solo nei file noti. Chi lo ripete
   legge la colonna, o chiede al DB.
4. D4/M3: confermare che `anagrafiche.fn_cliente_del_pdp` non ha chiamanti nel backend (da DB non si vede).
5. D3: niente da cambiare. Il backend legge già la check per proporre la verifica, e ora la propone al
   SUPER_ADMIN anche sul soggetto che nessuna azienda serve.

**Esito (team BE/FE, 2026-12-15, `dev/backend-tid`)**:
1. ✅ `E_STATO_CLIENTE_FORNITURA_IN_USO` è già in `error_policies_generated.py` e, senza segnaposto, in
   `error_messages_fallback.py`; `--check` pulito, `test_error_policies_divergenza_db` verde.
2. ✅ L'etichetta `config_panel.campi.fornitura` in `it.json` e `en.json`. Il pannello legge le colonne dal catalogo:
   nient'altro da scrivere. Nello stesso giro, col via di
   Tid, le etichette di quattro colonne di `pagamenti` che tenevano rosso `test_config_panel_registro_db`:
   `nascita_ammessa`, `is_registrata` (`vendite_contabili_stati`), `ha_movimento`,
   `codice_interno_alla_registrazione` (`vendite_contabili_righe_stati`).
3. ✅ Cercato per valore in `backend/`, `frontend/src` e `scripts/`: nessuno ripete l'elenco. L'unico posto coi codici
   di stato è `STATO_CLIENTE_MAP` (`frontend/src/core/utils/severity.js`), che dà il colore del tag a ogni stato e non
   dice quali sono una fornitura: non dipende dalla colonna.
4. ✅ `fn_cliente_del_pdp` non ha chiamanti in `backend/` né in `frontend/src`.

### 7.6 Lotto 5 — le funzioni interne di `anagrafiche` (D1: F8; 2026-12-14)

**Il censimento** (catalogo di dbdev, 2026-12-14). D1 lo vuole su tutte le funzioni interne dello schema, non
solo sulle otto di F8. Le funzioni trigger sono escluse: l'`EXECUTE` si guarda quando si crea il trigger, non quando
scatta. Il metodo è un punto fisso sul grafo dei chiamanti, letti dai corpi (`prosrc`). Una funzione è
**interna** se:

* ha almeno un chiamante e nessuna vista, policy, `CHECK` o default la nomina;
* ogni chiamante gira come proprietario, cioè è una `DEFINER`, un trigger su una tabella che l'app non scrive,
  oppure una funzione già chiusa all'app o chiusa nello stesso giro.

Un chiamante INVOKER che l'app esegue, o un trigger INVOKER su una tabella che l'app scrive, gira come app, e
allora la funzione resta dell'app.

Dal punto fisso escono 16 INVOKER e 6 DEFINER fra quelle aperte all'app. Il COMMENT le divide in due gruppi: gli
aiutanti, e i verbi o le letture che il backend chiama per nome (da DB non si vede, D1).

| Funzione | Sicurezza | Chiamanti | Esito |
| --- | --- | --- | --- |
| `fn_credenziale_di_altra_persona` | INVOKER | `fn_esito_conferma_iscrizione` (chiusa), `fn_guard_credenziale_stessa_persona` (chiusa qui) | si chiude (F8) |
| `fn_guard_credenziale_stessa_persona` | INVOKER | `fn_applica_crea_operatore` (chiusa), `fn_invita_veste` | si chiude (F8) |
| `fn_guard_riuso_credenziale_confermato` | INVOKER | `fn_applica_crea_operatore` (chiusa), `fn_invita_veste` | si chiude (F8) |
| `fn_guard_gestione_veste` | INVOKER | `fn_invita_veste`, `fn_revoca_veste`, `fn_segna_invito_inviato`, `fn_togli_revoca_veste` | si chiude (F8) |
| `fn_iscrizione_cliente_proposto` | INVOKER | `fn_applica_conferma_iscrizione` (chiusa) | si chiude (F8) |
| `fn_utility_aperte_iscrizione` | INVOKER | `fn_registra_iscrizione` | si chiude (F8) |
| `fn_crea_indirizzi_operatore` | INVOKER | `fn_applica_crea_operatore` (chiusa), `fn_crea_primo_amministratore` | si chiude |
| `fn_check_ba_coppia_emittente_omogenea` | INVOKER | `fn_guard_albero_ba_emittente`, `fn_guard_istanza_ba_emittente` | si chiude |
| `fn_aziende_dei_conti_del_soggetto` | DEFINER | `fn_check_verifica_soggetto`, `fn_check_correzione_id_fiscale` | si chiude: vede tutti i conti oltre la RLS |
| `fn_get_storia_emittente_ba` | DEFINER | `script.fn_check_ba_cambio_emittente` (`script.fn_check_famiglia_documento_disattivabile` la nomina solo in un commento: falso positivo di `prosrc`, `/verifica-db` 2026-12-14) | si chiude: conta i documenti oltre la RLS |
| `fn_soggetto_ha_documento_fiscale` | DEFINER | `fn_check_correzione_id_fiscale` | si chiude: guarda i documenti delle altre aziende |
| `fn_chiave_lucchetto_catena_pdp`, `fn_chiave_lucchetto_catena_chiave`, `fn_prendi_lucchetti_catena` | INVOKER | i ricalcoli della catena e i due trigger `DEFINER` della catena | **D8** |
| `fn_check_elimina_dati_societari` | INVOKER | `fn_elimina_dati_societari` | resta: il COMMENT dice che la legge anche «chi spegne l'azione» |
| `fn_copia_indirizzo_soggetto_su_ruolo`, `fn_crea_fornitore` | INVOKER | la conferma dell'iscrizione; il provisioning di sviluppo | restano: sono verbi (il gesto «Copia come…»; la madre del fornitore, gemella di `fn_crea_psp` e `fn_crea_vettore`) |
| `fn_annulla_movimento_titolo_iva` | INVOKER | nessuno: il chiamante trovato è un falso positivo | resta: madre dell'app, con un `GRANT` esplicito |
| `fn_sync_auth_user_expired` | INVOKER | il job pgAgent | resta: la chiama anche il management command Django |
| `fn_check_verifica_soggetto`, `fn_clienti_stessa_chiave`, `fn_revoca_veste` | DEFINER | — | restano: la check la legge il backend (lotto 4, richiesta 5), la chiave l'avviso del pre-contrattuale (BE), la revoca è un verbo |
| `fn_check_decisione_iscrizione` | INVOKER | — | resta: la legge `vw_iscrizioni_azioni`, `security_invoker` (controprova del test, 7) |

Non entrano nel lotto le funzioni che l'app raggiunge da un chiamante che gira come app. Per esempio
`fn_tipo_indirizzo_ammesso_per_natura` è chiamata dai guard INVOKER degli indirizzi, e
`fn_plafond_restituibile` dal guard dei movimenti del plafond.

**Le sedi** (linee-guida-sql §11.8): il forward `90_end` (`REVOKE … FROM PUBLIC` e poi `FROM zeroerp_app`), le
voci in `v_fn_riservate` del loop `90_end/ci_apply/20260205-41` con l'intestazione, il blocco «LA PORTA SULLE
FUNZIONI» di `scripts/sql/provision_zeroerp.sql`, e il pgTAP di postura, cioè `test-funzioni-interne-riservate-v1`
allargato all'elenco chiuso.

**I pgTAP che chiamano per nome una funzione da chiudere, come app** (su dbdev si lanciano come app; i tre file
che le nominano solo nei commenti o nel catalogo non cambiano):

| pgTAP | Casi | Che cosa chiama |
| --- | --- | --- |
| `anagrafiche/test-utility-aperte-iscrizione-v1` (plan 11) | 4, 6, 11 e altri: la funzione è il soggetto del file | `fn_utility_aperte_iscrizione` |
| `anagrafiche/test-guard-albero-ba-omogeneo-v1` (plan 12) | 7 | `fn_check_ba_coppia_emittente_omogenea` |
| `anagrafiche/test-soggetti-finestra-id-fiscale-v1` (plan 24) | 14, 19 | `fn_soggetto_ha_documento_fiscale` |
| `anagrafiche/test-ba-cambio-emittente-storia-v1` (plan 15), `anagrafiche/test-ba-storia-qualunque-documento-v1` (plan 7) | i conteggi della storia | `fn_get_storia_emittente_ba` |
| `vendite/test-famiglie-documento-crud-v1` (plan 28) | 27 | `fn_get_storia_emittente_ba` |
| `anagrafiche/test-catena-istanze-v1` (plan 35) | 32-35 | le tre funzioni dei lucchetti (D8) |

**D8, le tre funzioni dei lucchetti della catena** (✅ come proposto, Tid, 2026-12-14). Il censimento le trova interne, ma non leggono tabelle: due
calcolano una chiave, la terza prende lucchetti `pg_advisory_xact_lock`. Il motivo di F8 («risponderebbero sotto
la RLS») per loro non vale. Inoltre la cura di F12 nel lotto 6 fa prendere i lucchetti a
`trgfn_clienti_ricalcola_catena_istanze` con `fn_prendi_lucchetti_catena`, e quel trigger è INVOKER su una tabella
che l'app scrive. Chiuse oggi, il lotto 6 dovrebbe riaprirle oppure fare il trigger `DEFINER`. Proposta: restano
dell'app, col motivo scritto nel loro COMMENT. I casi 32-35 di `test-catena-istanze-v1` non cambiano.

**D9, i pgTAP che chiamano per nome una funzione chiusa** (✅ come proposto, Tid, 2026-12-14). Proposta, in due forme a seconda del file:

* (a) se la funzione è il soggetto del file e il file non ha casi di RLS, il file passa a `pgtap-runner: owner`,
  col motivo. Vale per `test-utility-aperte-iscrizione-v1`, che è INVOKER e non fa casi per perimetro;
* (b) se il caso prova che una `DEFINER` vede oltre la RLS, la prova da proprietario diventa verde per
  sottrazione. Allora il caso passa per il lettore pubblico che la chiama, e resta come app:
  * la storia, da `script.fn_check_ba_cambio_emittente`, che ne compone la frase;
  * il documento fiscale, da `fn_check_correzione_id_fiscale`;
  * il caso 7 dell'albero, dal guard, cioè da una scrittura rifiutata;
  * il caso 27 delle famiglie, dalla stessa `script.fn_check_ba_cambio_emittente`, su un conto con una commessa.

  Che la funzione sia chiusa all'app lo asserisce il pgTAP di postura. La forma `DEFINER` la asserisce il
  catalogo dove il caso parla di RLS: il caso 1 di `test-soggetti-finestra-id-fiscale-v1`, e il 12 di
  `test-guard-albero-ba-omogeneo-v1` per i due guard dell'albero (aggiunto dalla `/verifica-db`, 2026-12-14).

**Guide e note** (`scripts/guide_coinvolte.py` sulle 12 funzioni, 2026-12-14): `risorse-umane-e-accessi`,
`architettura-multi-face-auth`, `generazione-cliente`, `architettura-permessi-e-autorizzazioni`,
`emittenti-fiscali` e le note `_credenziale-dell-email`, `_emittente-del-billing-account`,
`_identificativo-fiscale`, `_iscrizione`, `_catena-delle-istanze`, `_veste-esterna` sono **coerenti**: nessuna
dice chi esegue queste funzioni. La postura va scritta nelle pagine `manual/` delle funzioni chiuse, col lotto.

**Garanzie ritirate**: nessuna. Il lotto toglie un privilegio, non una proprietà che un lettore dia per scontata.
Il backend riceve l'elenco delle funzioni chiuse (D1: si adegua dopo, senza censimento preventivo).

**Scritto e provato (sessione DB, 2026-12-14).**

| File | Che cosa |
| --- | --- |
| `90_end/20261214-47-postura-funzioni-interne-anagrafiche` | il forward: `REVOKE EXECUTE` delle undici funzioni `FROM PUBLIC`, e anche `FROM zeroerp_app` dove il ruolo c'è. Firme ancorate, preCondition sul catalogo (le undici esistono), rollback che riapre all'app |
| `90_end/ci_apply/20260205-41` | le undici voci in `v_fn_riservate` e la sezione in testata. È `runOnChange` in `ci_apply` (§11.1): si cambia sul posto |
| `scripts/sql/provision_zeroerp.sql` | le undici voci nel blocco «LA PORTA SULLE FUNZIONI» |
| `20_code/anagrafiche/20261214-48-comment-lucchetti-catena-restano-dell-app` | D8: il COMMENT delle tre funzioni dei lucchetti dice perché restano dell'app. Dice solo il motivo di oggi (non leggono tabelle); il trigger INVOKER del lotto 6 non c'è ancora |
| `anagrafiche/test-funzioni-interne-riservate-v1` | il pgTAP di postura, da plan 7 a plan 13: 1-11 le chiuse, 12 la check dell'iscrizione, 13 i lucchetti (D8) |
| D9 (a): `anagrafiche/test-utility-aperte-iscrizione-v1` | `pgtap-runner: owner`, col motivo |
| D9 (b): `anagrafiche/test-guard-albero-ba-omogeneo-v1` (7), `anagrafiche/test-soggetti-finestra-id-fiscale-v1` (14, 19), `anagrafiche/test-ba-cambio-emittente-storia-v1` (2, 4), `anagrafiche/test-ba-storia-qualunque-documento-v1` (5), `vendite/test-famiglie-documento-crud-v1` (27) | il caso passa dal lettore pubblico. Il 7 dal guard, con una scrittura rifiutata. Il 14 e il 19 da `fn_check_correzione_id_fiscale`. I conteggi della storia dal `dettaglio.storia` di `script.fn_check_ba_cambio_emittente`. Il 2 della storia da `fn_ba_ha_storia_emittente`, perché senza storia la check esce prima di contare. Il 27 costruisce un conto con una commessa, perché la check arrivi al giro delle famiglie |
| 14 pagine `manual/` | le undici chiuse dicono «riservata al proprietario», con la voce nei test e nelle note di migrazione; le tre dei lucchetti dicono perché restano dell'app |

⚠️ **Il caso 7 dell'albero non distingue un guard che vede da uno cieco**, e non lo faceva nemmeno prima con la
chiamata diretta. «Azienda non risolta» dà `false`, e il guard rifiuta lo stesso. Che veda oltre la RLS lo dice la
forma: `fn_guard_albero_ba_emittente` è `DEFINER`. È scritto nel test. Non è un difetto nuovo di questo lotto.

**Prova (scratch, 2026-12-14)**: i due changeSet in ordine fase → numero, come proprietario.

| pgTAP | Senza | Con |
| --- | --- | --- |
| `anagrafiche/test-funzioni-interne-riservate-v1` | 2 ok, 11 rossi (la riproduzione) | 13/13 |
| `anagrafiche/test-utility-aperte-iscrizione-v1` | 11/11 | 11/11 |
| `anagrafiche/test-guard-albero-ba-omogeneo-v1` | 12/12 | 12/12; 13/13 col caso 12 della `/verifica-db` |
| `anagrafiche/test-soggetti-finestra-id-fiscale-v1` | 24/24 | 24/24 |
| `anagrafiche/test-ba-cambio-emittente-storia-v1` | 15/15 | 15/15 (anche dopo il caso 4 rafforzato dalla `/verifica-db`) |
| `anagrafiche/test-ba-storia-qualunque-documento-v1` | 7/7 | 7/7 |
| `vendite/test-famiglie-documento-crud-v1` | 28/28 | 28/28 |
| `anagrafiche/test-catena-istanze-v1` | 34/35 | 34/35 (16: rosso da proprietario per costruzione, noto dal lotto 4) |
| `dbops/test-definer-senza-public-v1` | 5/5 | 5/5 |

⚠️ La prova gira come proprietario, che esegue tutto: non vede il `42501` che i casi riscritti evitano. Lo vede solo
la corsa come app su dbdev, dopo l'apply. Per questo, nella riga di Tid, i sette file adeguati vanno lanciati
**come app**. Cancelli statici verdi: forme, COMMENT al presente, letterali, timestamp, runOnChange,
preCondition/seed, DDL su trigger di automazione, GRANT batch, v1 congelato, preambolo e testo di catalogo dei pgTAP.

**La verifica (`/verifica-db`, sessione nuova, 2026-12-14).** Il censimento regge: i chiamanti letti da `prosrc`
su dbdev sono quelli della tabella, `pg_depend` non trova chiamanti `BEGIN ATOMIC`, viste o policy, nessuna delle
undici ha overload. I pgTAP che le chiamano per nome senza essere adeguati (`test-crea-primo-amministratore-v1`,
`test-iscrizione-v1`) girano già da proprietario; gli altri le nominano solo nei commenti o nel catalogo. I COMMENT
del `-48` sono quelli vivi più la frase del motivo. Corretto:

* il censimento dava a `fn_get_storia_emittente_ba` un secondo chiamante,
  `script.fn_check_famiglia_documento_disattivabile`, che la nomina solo in un commento. Il caso 27 delle famiglie,
  infatti, passa da `script.fn_check_ba_cambio_emittente`; tabella e D9 allineate;
* `test-guard-albero-ba-omogeneo-v1`: il 7 riscritto non distingue un guard che vede da uno cieco, e il commento
  rimandava alla forma `DEFINER` del guard senza che un caso la asserisse. Nasce il 12, la forma dei due guard
  dell'albero (plan 13; l'intestazione diceva ancora plan 8);
* `test-ba-cambio-emittente-storia-v1`: il 2 asseriva con la chiamata diretta che le famiglie a zero non escono, e
  riscritto non lo dice più. Il 4 ora asserisce l'insieme intero della storia (`COMMESSA:1` e nient'altro);
* le 14 pagine `manual/` non avevano la data di revisione aggiornata.

Prova: i due changeSet sullo scratch con l'albero (13/13), la storia (15/15) e la postura (da 2/13 a 13/13).

**Su dbdev (Tid, 2026-12-14)**: `20261214-47` e `-48` applicati, `db-ci-apply` passato; i pgTAP del lotto verdi
come app; doc rigenerata; committato lo stesso giorno.

**Richiesta al team BE/FE** (D1: il backend si adegua dopo, senza censimento preventivo; il DB cambia per primo).
Dopo l'apply, queste funzioni rispondono `42501` (permesso negato) a una chiamata per nome dell'app:

* `anagrafiche.fn_credenziale_di_altra_persona`, `fn_guard_credenziale_stessa_persona`,
  `fn_guard_riuso_credenziale_confermato`, `fn_guard_gestione_veste`;
* `anagrafiche.fn_iscrizione_cliente_proposto`, `fn_utility_aperte_iscrizione`;
* `anagrafiche.fn_crea_indirizzi_operatore`, `fn_check_ba_coppia_emittente_omogenea`;
* `anagrafiche.fn_aziende_dei_conti_del_soggetto`, `fn_get_storia_emittente_ba`, `fn_soggetto_ha_documento_fiscale`.

Va censito chi nel backend le chiama per nome: va cercato per nome in tutto `backend/`, non solo nei file noti. Chi
le chiama passa dal verbo o dalla check pubblica:
* la storia del conto da `script.fn_check_ba_cambio_emittente`;
* il documento fiscale e le aziende dei conti da `anagrafiche.fn_check_correzione_id_fiscale` e
  `anagrafiche.fn_check_verifica_soggetto`;
* le utility aperte e il cliente proposto da `anagrafiche.fn_registra_iscrizione` e dai verbi della conferma.

Se una lettura non ha un verbo che la porti, la richiesta torna al DB.

**Esito (team BE/FE, 2026-12-15, `dev/backend-tid`)**: le undici cercate per nome in `backend/` e `frontend/src`. Dieci
non hanno chiamanti (le altre citazioni sono commenti). **Una sì, e non ha un verbo che la porti**:

* `IscrizioniRepository.utility_aperte` (`backend/apps/anagrafiche/db/iscrizioni_repository.py`) legge
  `fn_utility_aperte_iscrizione` per il modulo della porta, `GET /api/v1/auth/iscrizione/modulo/`. La legge chi si
  iscrive **prima** di scrivere la domanda: `fn_registra_iscrizione` è una scrittura e non la sostituisce. Il
  censimento del lotto, fatto sui soli chiamanti del catalogo, non poteva vederla; la pagina `manual/` della funzione
  però nomina il modulo fra i lettori («La legge il modulo della porta»).
* **Effetto su dbdev**: `permesso negato per la funzione fn_utility_aperte_iscrizione`. La pagina d'iscrizione non
  riceve il modulo, e il link «Iscriviti» del login chiama lo stesso endpoint. `test_iscrizione_da_se_db`: 3 errori su
  13, tutti i casi che chiedono il modulo.

**R-DB-ISCR, la richiesta al DB.** Il backend non cambia: con (a) la chiamata di oggi torna a funzionare.

| # | Decisione | Strade |
| --- | --- | --- |
| D12 | Come torna al backend la lettura delle utility aperte (rivede D1 per questa sola funzione) | (a) `fn_utility_aperte_iscrizione` torna eseguibile dall'app, col motivo nel COMMENT, come i lucchetti di D8: è una lettura pubblica del modulo, gira coi diritti di chi chiama e non dà dati di clienti. Si toccano le sedi di §11.8 (un forward nuovo col `GRANT`, `v_fn_riservate`, `provision_zeroerp.sql`), i casi di `test-funzioni-interne-riservate-v1`, `test-utility-aperte-iscrizione-v1` (che torna a girare come app) e la pagina `manual/`. (b) una funzione pubblica nuova che chiama questa: un secondo nome per la stessa lettura. Il team BE/FE raccomanda **(a)**. ✅ **(a)** (Tid, 2026-12-15): si riapre questa sola funzione, le altre dieci restano chiuse. Lo sviluppo aspetta il via di Tid |

⛔ Scartata: rileggere `emittenti_fiscali_utilities` con una query del backend. Sarebbe una seconda copia della regola
che `fn_registra_iscrizione` applica alla domanda, e il modulo potrebbe proporre un'utility che la domanda rifiuta.

### 7.7 Lotto 6 — i lucchetti di filiali, porte e catena; gli altri COMMENT (D5, D6: F3, F4, F5, F12, F13; F7; dal 2026-12-15)

**Guide e note** (`scripts/guide_coinvolte.py` sui 13 oggetti, 2026-12-15): `gestione-conti-bancari`,
`emittenti-fiscali`, `generazione-cliente`, `gestione-delle-istanze-utility`, `architettura-multi-face-auth` e le
note `_filiale-e-iban`, `_porte-azienda`, `_catena-delle-istanze`, `_chiave-unica-cliente`, `_iscrizione`,
`_pdp-in-servizio`. Esito (2026-12-15): `gestione-conti-bancari`, `emittenti-fiscali`,
`gestione-delle-istanze-utility`, `architettura-multi-face-auth`, `_chiave-unica-cliente`, `_iscrizione`,
`_pdp-in-servizio` e `_emittente-del-billing-account` **coerenti**; **indietro, corrette nel giro**: `generazione-cliente` (il trigger del cliente
scattava «sul PDP»), `_filiale-e-iban` e `_porte-azienda` (i limiti di concorrenza tolti, i lucchetti scritti),
`_catena-delle-istanze` (F12, F13) e, dalla verifica, `catasto-delle-istanze` (lo schema diceva che il trigger del
cliente scatta sul PDP). Corrette anche `manual/clienti.md` e `manual/istanze_utilities.md`, che dicevano lo stesso del
trigger, e `manual/trgfn_clienti_sync_pdp.md`, che dava il PDP dell'istanza in ritardo sul cliente.

**Le cure** (corpi letti dal catalogo di dbdev, 2026-12-15). Tranne F3 (D10), tutti i lucchetti sono di transazione
(`pg_advisory_xact_lock`), come quelli che ci sono già: un guard INVOKER che prendesse un lucchetto di riga
(`FOR SHARE`) avrebbe bisogno del privilegio di `UPDATE` e passerebbe dalle policy di modifica, e su una riga che
non vede tacerebbe. Ogni chiave ha la sua funzione, come quelle della catena (D8: non leggono tabelle, restano
dell'app); una chiave scritta in due corpi è una copia (regola del 2).

* **F3, il conto e i codici della filiale** (forma di D10). I due lati si incontrano sulla riga della filiale: il guard
  del conto ne legge i codici con `FOR KEY SHARE`; l'`UPDATE` dei codici la blocca da sé, prima del suo guard, il cui
  corpo non cambia. Chi arriva secondo aspetta il COMMIT del primo, poi legge: il conto i codici nuovi, la filiale il
  conto confermato.
* **F4, la filiale nuova e lo stato della banca.** Un lucchetto per soggetto della banca: lo prende il guard della
  filiale **prima** di leggere il paese, e il guard del soggetto prima di cercare le filiali. Chi arriva secondo
  legge il paese nuovo, o vede la filiale nuova. Il lucchetto della terna resta: mette in fila lo stesso
  sportello sotto due banche. La sua chiave, scritta oggi uguale nei due guard, passa a una funzione sua.
* **F5, le porte.** Dopo il lucchetto dell'azienda (e della porta, in modifica) i due verbi prendono quello
  dell'indirizzo canonico. Il secondo dei due vede la porta del primo e risponde `E_PORTA_INDIRIZZO_OCCUPATO`.
* **F13, il trigger del cliente sul PDP copiato.** `clienti.pdp_id` è sempre la copia di quello dell'istanza
  (`trgfn_clienti_sync_pdp`, `BEFORE`), e l'istanza del cliente non cambia (`E_CLIENTE_FORNITURA_IMMUTABILE`).
  Quindi un `UPDATE` del cliente cambia il PDP solo quando lo copia `trgfn_istanze_utilities_ricalcola_catena`,
  che ricalcola già il PDP lasciato (passo 3) e la catena nuova (passo 4). Il `WHEN` di
  `trg_clienti_z10_ricalcola_catena_istanze_upd` perde `pdp_id`, e il corpo perde il ramo «il PDP che il
  cliente lascia».
* **F12 si chiude con F13, ed è più largo** (letto scrivendo la cura). Il ramo del PDP sparisce, ma restano due
  punti che prendono più lucchetti uno alla volta: la cancellazione del cliente di un'istanza senza PDP (la catena
  dell'istanza, poi la chiave del cliente tolto) e `fn_ricalcola_catena_dell_istanza` su un'istanza fittizia coi
  clienti di più chiavi (un lucchetto per giro del ciclo). Tutti e due li prendono prima, con
  `fn_prendi_lucchetti_catena`. Le chiavi dei clienti di un'istanza le legge una funzione nuova, `DEFINER`
  (i clienti sono in RLS, e il trigger del cliente è INVOKER: linee-guida-trigger, «Un guard che decide su una
  riga correlata»), che usa anche il trigger dell'istanza al posto della sua lettura nel corpo.
* **F7, gli altri COMMENT.** `fn_ricalcola_catena_istanze_pdp` e `_chiave` nominano tutti i chiamanti;
  `fn_utilities_emittente` dice che `gestita` legge l'azienda accesa (la riga della utility non ha uno stato);
  `vw_iscrizioni_lista` dice che il cliente c'è solo quando la conferma l'ha creato.

**La prova** (D5): un pgTAP per famiglia asserisce che l'istruzione **tiene** il lucchetto giusto, letto da
`pg_locks` nella stessa transazione, e il `WHEN` del trigger; la corsa si prova una volta a mano con due sessioni.

**Scritto e provato (sessione DB, 2026-12-15).**

| File | Che cosa |
| --- | --- |
| `20_code/anagrafiche/20261214-50-create-fn-chiavi-lucchetto-filiali` | le chiavi dello sportello e delle filiali di una banca: IMMUTABLE, eseguibili dall'app (D8) |
| `20_code/anagrafiche/20261214-51-update-guard-filiali-conti-lucchetti` | F3, F4: tre guard e quattro COMMENT (il guard dei codici della filiale non cambia corpo). L'ordine dei lucchetti è lo stesso per tutti: la riga che si scrive, banca, sportello, e gli sportelli di una banca in ordine di codici |
| `20_code/anagrafiche/20261214-52-update-porte-lucchetto-indirizzo` | F5: la chiave dell'indirizzo e i due verbi, coi COMMENT |
| `20_code/anagrafiche/20261214-53-create-fn-lucchetti-catena-clienti-istanza` | F12: le chiavi dei clienti di un'istanza, `DEFINER`, eseguibile dall'app e non da PUBLIC |
| `20_code/anagrafiche/20261214-54-update-catena-istanze-lucchetti-prima` | F13 e F12: il `WHEN` e il corpo del trigger del cliente, il ricalcolo dell'istanza, i trigger dell'istanza e del collegamento; F7 per i chiamanti dei due ricalcoli e di `fn_prendi_lucchetti_catena` |
| `20_code/anagrafiche/20261214-55-comment-utilities-emittente-iscrizioni-lista` | F7: i due COMMENT |
| `anagrafiche/test-filiali-conti-lucchetti-v1` (plan 8) | la forma dei guard; i codici in un indice unico intero, da cui dipende F3; la filiale che nasce tiene banca e sportello (`pg_locks`) |
| `anagrafiche/test-porte-lucchetto-indirizzo-v1` (plan 5) | la forma dei due verbi; l'apertura tiene il lucchetto del suo indirizzo |
| `anagrafiche/test-catena-lucchetti-prima-v1` (plan 8) | il montaggio senza `pdp_id`, l'ordine dei lucchetti nei quattro corpi, la postura della funzione delle chiavi |

⚠️ **F12 era più largo del §2**, e la cura lo copre tutto: oltre al ramo del PDP (sparito con F13) prendevano più
lucchetti uno alla volta la cancellazione del cliente da un'istanza senza PDP e il ricalcolo di un'istanza fittizia
coi clienti di più chiavi. Il trigger del collegamento prendeva in anticipo le sole chiavi dei clienti del suo BA, e
il ricalcolo dell'istanza poi chiedeva anche quelle degli altri clienti: ora le prende tutte prima. Sulla
cancellazione da un'istanza **vera** senza PDP il trigger del cliente prende anche le chiavi dei clienti rimasti, che
il ricalcolo non chiede: un lucchetto in più, non un errore (il trigger è INVOKER e non legge l'istanza).

**Prova (scratch, 2026-12-15)**: i sei changeSet in ordine, come proprietario.

| pgTAP | Senza | Con |
| --- | --- | --- |
| `anagrafiche/test-filiali-conti-lucchetti-v1` | rosso (si ferma: le chiavi non esistono) | 8/8 |
| `anagrafiche/test-porte-lucchetto-indirizzo-v1` | rosso (idem) | 5/5 |
| `anagrafiche/test-catena-lucchetti-prima-v1` | rosso (idem) | 8/8 |
| `anagrafiche/test-conti-bancari-forma-e-legami-v1` | 26/26 | 26/26 |
| `anagrafiche/test-porte-emittente-v1` | 22/22 | 22/22 |
| `anagrafiche/test-porte-url-principale-v1` | 22/22 | 22/22 |
| `anagrafiche/test-catena-istanze-v1` | 34/35 | 34/35 (16: rosso da proprietario per costruzione, noto dal lotto 4) |
| `anagrafiche/test-catena-istanze-cancellazione-v1` | 4/4 | 4/4 |
| `anagrafiche/test-funzioni-interne-riservate-v1` | 13/13 | 13/13 |
| `dbops/test-definer-senza-public-v1` | 5/5 | 5/5 |

Catalogo identico prima e dopo. Cancelli statici verdi: COMMENT al presente, DDL su trigger di automazione, forme,
GRANT batch, preCondition/seed, runOnChange, letterali, timestamp, preambolo e testo di catalogo dei pgTAP.

**La corsa a due sessioni (D5) è fatta per F3** (2026-12-15, cluster usa e getta su PostgreSQL 19, tabelle minime coi
corpi veri: il guard del conto dallo YAML, quello della filiale da dbdev; la regola dell'IBAN e il logger finti).

| Ordine | Corpo di prima | Corpo nuovo |
| --- | --- | --- |
| la filiale cambia codici, poi il conto | passano tutti e due, conto incoerente | il conto aspetta, `E_CONTO_IBAN_FILIALE_INCOERENTE` |
| il conto, poi la filiale cambia codici (il conto fermo fra guard e FK) | passano tutti e due, conto incoerente | la filiale aspetta, `E_FILIALE_CODICI_CONTI_INCOERENTI`; nessuno stallo |

**Per F4 e F5 è fatta il 2026-12-15, su un cluster usa e getta: l'esito è nel §7.10.** Quando il lotto è nato mancava: vuole la cura **confermata** su un database e i dati di prova
confermati e poi cancellati: sullo scratch la prova gira in `ROLLBACK`. Si fa dopo l'apply su dbdev, oppure su un
cluster usa e getta; decide Tid dove. (D5 diceva «sullo scratch»: anche lì la cura va prima applicata.)

**La verifica (`/verifica-db`, 2026-12-15).** Corretti nei file non applicati:

* il guard del soggetto prendeva gli sportelli in ordine di **id**: due banche che passano insieme allo stesso paese,
  con le stesse filiali nate in ordine opposto, si aspettavano a vicenda. Ora scorre in ordine di codici;
* quattro documenti che il censimento non aveva preso (sopra, «Guide e note»).

**F3 lasciava uno stallo possibile fra un conto e un cambio di codici**, provato su un cluster usa e getta con due
tabelle minime e la finestra allargata da una pausa (`40P01`). La prima forma della cura era un lucchetto di
transazione per filiale. L'`UPDATE` dei codici blocca la riga della filiale prima dei trigger `BEFORE` (`FOR UPDATE`,
perché i codici stanno nell'indice unico `uq_bank_branches_soggetto_ruolo_bank_branch_code`), poi chiedeva il lucchetto;
il conto prendeva il lucchetto, e la riga la blocca la FK a fine istruzione. Ritirata con D10.

| # | Decisione | Strade |
| --- | --- | --- |
| D10 | Lo stallo di F3 | (a) si accetta, com'è ora: dura il tempo di un'istruzione e non lascia dati incoerenti. (b) il guard del conto legge i codici della filiale con `FOR KEY SHARE`, lo stesso lucchetto di riga che la FK prende poco dopo: da solo mette in fila i due lati, senza stallo (provato sullo stesso cluster), e la chiave della filiale non serve più. Le due ragioni contrarie scritte sopra qui non pesano: `bank_branches` non è in RLS, e l'app ha già l'`UPDATE` sulla tabella. ✅ **(b)** (Tid, 2026-12-15): `-50` e `-51` riscritti |
| D11 | La forma delle chiavi dei lucchetti | `linee-guida-sql.md` §5b pretende la forma a **due** argomenti (`hashtext`, `hashtext`). Le chiavi della catena (dal 2026-12-01) e le tre di questo lotto usano quella a **un** argomento, `hashtextextended` con un prefisso per famiglia; lo sportello era nella forma della regola, e il lotto lo sposta. Il prefisso separa gli spazi, e 64 bit rendono trascurabile la collisione. (a) la linea guida ammette anche questa forma, quando la chiave sta in una funzione sola. (b) le chiavi nuove tornano a due argomenti. ✅ **(a)** (Tid, 2026-12-15): §5b aggiornato, con la regola del lucchetto di riga |

**Garanzie ritirate**: nessuna. Il trigger del cliente smette di ricalcolare sul PDP copiato, ma la proprietà «la
catena è giusta dopo un cambio di PDP» la tiene il trigger dell'istanza (passi 3 e 4), l'unico che cambia il PDP.

### 7.8 Debito residuo — le chiavi dei lucchetti fuori da `anagrafiche` (2026-12-15)

⚠️ **Superata in parte dal §7.9** (stesso giorno). Qui c'era scritto «nessun difetto attivo»: il censimento guardava
la forma delle chiavi, non che cosa si legge prima di prenderle. Le cure di K1 … K4 da seguire sono quelle del §7.9.

Nasce da D11. Con la regola di `linee-guida-sql.md` §5b aggiornata, il 2026-12-15 sono state lette tutte le funzioni di
dbdev che nominano un lucchetto consultivo, e `backend/`. Le chiavi scritte due volte oggi
coincidono. Si fa in una sessione nuova, fuori dal lotto 6 (Tid, 2026-12-15).

| # | Dove | Che cosa non va | Cura proposta |
| --- | --- | --- | --- |
| K1 | `vendite.trgfn_registri_fatturazione_guard_coppia_unica` e `vendite.trgfn_tipi_doc_fiscale_registri_guard_coppia_unica` | La stessa chiave, `hashtext('vendite.coppia_registro_fattura')` con l'emittente, è scritta nei due corpi. Se cambia in uno solo, i due guard non si aspettano più, senza errore, e possono passare due registri per la stessa coppia | Una `vendite.fn_chiave_lucchetto_…` `IMMUTABLE`, letta dai due guard, come `anagrafiche.fn_chiave_lucchetto_sportello` |
| K2 | `script.fn_job_run_start` e `script.fn_job_run_end` | Una prende e l'altra rilascia: `c_lock_class`, `hashtext('zeroerp:job_run_log')`, e la chiave sono ripetute nei due corpi. Se divergono, il lucchetto di sessione non si rilascia | Da valutare insieme a K1: una sede sola per la chiave |
| K3 | `vendite.fn_push_offerta_a_contratto` | Un argomento solo a 32 bit: `hashtext('vendite.contratti.overlap:' …)`. Il prefisso c'è, ma lo spazio è quello comune a tutto il database | Una delle due forme di §5b |
| K4 | `maintenance.fn_run_and_log` | `p_lock_key` è un `bigint` nudo, scelto dal chiamante, senza prefisso | Prima si censiscono i chiamanti e i valori che passano, poi si decide la forma |
| K5 | `backend/apps/vendite/services/commesse_push_orchestrator.py`, righe 81 e 91 (**team BE**) | `pg_try_advisory_lock(hashtext(%s))` e il suo `pg_advisory_unlock`: un argomento solo a 32 bit | Richiesta al team BE: le due chiamate passano alla forma a due argomenti **insieme**, altrimenti il rilascio manca il lucchetto |

**K5, esito (team BE, 2026-12-15, via di Tid)**: ✅ presa e rilascio usano la stessa espressione a due argomenti,
`hashtext('vendite.commesse_push'), hashtext('globale')`, scritta una volta sola in testa al modulo. Il nuovo
`apps.vendite.tests.db.test_commesse_push_lucchetto_db` lo prova sul database vero, da `pg_locks`. K1 … K4 restano
alla sessione DB.

Per K3, K4 e K5 una collisione farebbe aspettare o saltare un turno senza motivo, e non rovinerebbe dati.

**Guardati e a posto**: gli accrediti dei resi (il lucchetto lo prende solo `vendite.fn_accredita_riga_reso`;
`fn_annulla_accredito_riga_reso` e `trgfn_resi_accrediti_guard` lo nominano in un commento). Le altre funzioni hanno
ciascuna la propria chiave, scritta in un corpo solo.

⚠️ Chi riparte rifà il censimento sul catalogo prima di scrivere: questo è datato.

### 7.9 La revisione critica di K1 … K5 (sessione DB, 2026-12-15)

Corpi letti dalla doc auto-generata, chiamanti da `backend/`. K1 è **riprodotto**; K2, K3 e K5-bis sono **letti nel
codice, non riprodotti**: la prova si fa col giro. K1 e K3 riguardano `vendite` ma si curano qui (Tid, 2026-12-15),
perché il §7.8 tocca già quelle funzioni.

| # | Che cosa non va | Cura |
| --- | --- | --- |
| K3 | 🔴 `vendite.fn_genera_ordine_da_offerta` blocca l'offerta (`FOR UPDATE`) perché «un genera e un push» si mettano in fila; `vendite.fn_push_offerta_a_contratto` la legge senza lucchetto, e cerca i documenti vivi prima del suo lucchetto consultivo. Dalla stessa offerta possono nascere insieme un ordine e un contratto: i due indici unici sulla provenienza stanno su tabelle diverse e non lo vedono. Due push insieme li ferma l'indice, ma senza `E_OFFERTA_CONTRATTO_GIA_GENERATO` | `FOR UPDATE` sull'offerta anche nel push, come nel gemello; poi la chiave dell'overlap in una forma di §5b |
| K1 | 🔴 `vendite.trgfn_tipi_doc_fiscale_registri_guard_coppia_unica` legge emittente e utility del registro **prima** del lucchetto. Se il registro cambia intanto, il guard giudica i valori vecchi; se cambia l'emittente, i due lati prendono anche chiavi diverse | Il guard legge il registro con `FOR SHARE`, che aspetta l'`UPDATE` in corso. `FOR KEY SHARE` non basta: le due colonne non stanno in un indice unico intero. Poi la chiave in una funzione sola (§7.8), che da sola non cura la corsa |
| K2 | 🟡 `script.fn_job_run_start` prende il lucchetto di sessione e poi scrive la corsa: se l'`INSERT` fallisce (la FK sul processo, il CHECK sull'origine), il lucchetto resta preso fino alla fine della connessione. `maintenance.fn_run_and_log` cura già lo stesso caso | Il rilascio nel ramo d'errore, come in `fn_run_and_log`, e la chiave in una sede sola |
| K4 | 🟢 Solo forma. I chiamanti che passano una chiave sono 12, tutti con `hashtext('<nome del job>')` | Il prefisso si aggiunge dentro `fn_run_and_log`, in una variabile usata dalla presa e dai tre rilasci: firma e chiamanti non cambiano |
| K5-bis | 🟠 La forma della chiave è a posto. Resta un difetto di prima: il push singolo (`pr_run_commesse_push_one`) gira dentro `transaction.atomic()`. Se un errore SQL annulla la transazione, fallisce anche `pg_advisory_unlock`, e il `ROLLBACK` non toglie un lucchetto di sessione. Resta sulla connessione, riusata fino a `CONN_MAX_AGE` (600 secondi di default), e i push dalle altre connessioni escono `SKIPPED` | **Richiesta al team BE**: nel push singolo `pg_try_advisory_xact_lock` con la stessa chiave, che cade da sé con la transazione; il batch, che non ha una transazione sola, tiene quello di sessione |

**La corsa di K1** (cluster usa e getta su PostgreSQL 19: i tre corpi veri dalla doc auto-generata, tabelle minime,
logger finto; il registro cambia e resta aperto due secondi, il collegamento nasce nel mezzo).

| Caso | Corpo di oggi | Con `FOR SHARE` |
| --- | --- | --- |
| in sequenza | `E_REGISTRO_COPPIA_GIA_COPERTA` | non rifatto |
| il registro cambia emittente | passano tutti e due, due registri sulla coppia | `E_REGISTRO_COPPIA_GIA_COPERTA` |
| il registro cambia utility, stesso emittente | passano tutti e due, due registri sulla coppia | `E_REGISTRO_COPPIA_GIA_COPERTA` |

Il backend non cambia emittente né utility di un registro (`_CAMPI_UPDATE` in `registri_repository.py`): alla corsa
si arriva da SQL. Il modello però ammette il cambio, e il guard esiste per quello.

**Da non dimenticare nel giro**:
* i pgTAP che riscrivono una chiave a mano: `maintenance/test-job-run-saltata-v1` e
  `maintenance/test-job-run-ruolo-sessione-v1`, per K2 e per K4;
* `FOR SHARE` e `FOR UPDATE` chiedono il privilegio di `UPDATE` e passano dalle policy di modifica (§5b): per K1 e K3
  si prova come app, con un operatore che vede la riga ma non la può modificare;
* le guide trovate da `scripts/guide_coinvolte.py`, da leggere prima di scrivere: `analisi-tracciamento-processi-e-job`,
  `fatturazione`, `gestione-offerte-commerciali`, `numerazione-documenti-e-codici`, `automazione-db`,
  `emittenti-fiscali`, e la nota `_iscrizione`.

### 7.10 Lotto 7 — R-DB-ISCR, K1 … K4 (2026-12-15)

Via di Tid il 2026-12-15. K2, K3 e i due ordini di K1, che il §7.9 dava per letti nel codice, sono riprodotti qui.

| File | Che cosa |
| --- | --- |
| `20_code/anagrafiche/20261214-63-comment-utility-aperte-iscrizione-resta-dell-app` | D12: il COMMENT dice perché la funzione resta dell'app |
| `90_end/20261214-64-postura-utility-aperte-iscrizione-all-app` | D12: `GRANT EXECUTE` a `zeroerp_app`. `PUBLIC` resta fuori: la chiama solo l'app. La voce esce da `v_fn_riservate` (`ci_apply/20260205-41`) e da `provision_zeroerp.sql` |
| `20_code/vendite/20261214-65-update-fn-push-offerta-a-contratto-blocca-l-offerta` | K3: l'offerta `FOR UPDATE`, la chiave della successione a due argomenti, il `RETURNS` ancorato |
| `20_code/vendite/20261214-66-update-guard-coppia-registro-legge-il-registro-in-fila` | K1: il registro `FOR SHARE`; nasce `vendite.fn_chiave_lucchetto_coppia_registro`, letta dai due guard |
| `20_code/script/20261214-67-update-fn-job-run-start-end-lucchetto-in-una-sede` | K2: la start rilascia se l'apertura fallisce o viene annullata; nasce `script.fn_chiave_lucchetto_job_run`; la firma della end ancorata (stessi tipi, nessun overload) |
| `20_code/maintenance/20261214-68-update-fn-run-and-log-lucchetto-col-suo-spazio` | K4: lo spazio di nomi dentro la funzione; il rilascio quando la corsa viene annullata; firma e chiamanti invariati |
| `20_code/maintenance/20261214-69-update-fn-run-and-log-verbale-della-corsa-annullata` | Il lavoro annullato lascia il verbale col `57014`; il lucchetto si rilascia prima di scriverlo |

**Prova sullo scratch** (`prova_changeset.py`, come proprietario, in `ROLLBACK`). I rollback rimettono corpi, COMMENT e
ACL identici. Cancelli statici verdi.

| pgTAP | Senza | Con |
| --- | --- | --- |
| `anagrafiche/test-funzioni-interne-riservate-v1` (il caso 11 è la controprova di D12) | 12/13 | 13/13 |
| `anagrafiche/test-utility-aperte-iscrizione-v1` (torna a girare come app) | 11/11 | 11/11 |
| `vendite/offerte_commerciali/test-push-offerta-lucchetti-v1` (nuovo) | 2/4 | 4/4 |
| `vendite/test-registro-coppia-lucchetti-v1` (nuovo) | 4 rossi, poi si ferma | 6/6 |
| `maintenance/test-job-run-lucchetto-corsia-v1` (nuovo) | 2 rossi, poi si ferma | 10/10 |
| `maintenance/test-fn-run-and-log-lock-ed-esito-v1` (casi 12-18 nuovi) | 16/18 col solo `-68` | 18/18 col `-69` |
| `maintenance/test-job-run-saltata-v1`, `maintenance/test-job-run-ruolo-sessione-v1` (la chiave della seconda sessione) | — | 11/11, 10/10 |

Invariati, senza e con: `maintenance/test-job-run-attore`, `-registrazione`, `-sqlstate-e-codice-v1`, i pgTAP del push
(`test_fn_push_offerta_a_contratto`, `_successione`, `test_push_offerta_fissa_qta_operativa`),
`vendite/test-registro-fattura-nasce-con-emittente-v1`, `vendite/test-sorgente-testate-ordini-contratti-v1`,
`vendite/test-provenienza-prezzo-copie-v1`, `dbops/test-definer-senza-public-v1`. Un rosso ciascuno, uguale senza e con
i changeSet, in `maintenance/test-app-postura-job-run-log-v1` e `vendite/test-annullo-documento-con-legami-v1`:
rossi da proprietario per costruzione (provano un privilegio che il proprietario ha).

**La corsa a due sessioni** (cluster usa e getta su PostgreSQL 19, copia intera dello scratch, dati costruiti e
confermati; il primo resta aperto 2,5 secondi, il secondo parte nel mezzo). K1, K2, K3 e F5 girano come
`zeroerp_app`. Per F4 si gira come superuser, coi trigger di `anagrafiche.soggetti` spenti tranne il guard delle filiali.

| Caso | Corpo di prima | Corpo nuovo |
| --- | --- | --- |
| K3, ordine e push sulla stessa offerta, nei due ordini | un ordine **e** un contratto vivi | il secondo si ferma: `E_OFFERTA_ORDINE_GIA_GENERATO`, o `E_OFFERTA_CONTRATTO_GIA_GENERATO` |
| K3, due push insieme | `23505` sull'indice | `E_OFFERTA_CONTRATTO_GIA_GENERATO` |
| K1, il registro cambia azienda e il collegamento nasce, nei due ordini | due registri sulla coppia | `E_REGISTRO_COPPIA_GIA_COPERTA` |
| K1, il registro cambia utility, poi il collegamento | due registri sulla coppia | `E_REGISTRO_COPPIA_GIA_COPERTA` |
| K2, apertura respinta, poi una corsa da un'altra connessione | saltata | parte |
| F4, la banca cambia paese e la filiale nasce, nei due ordini | due sportelli uguali nel paese | `E_FILIALE_DUPLICATA` |
| F5, lo stesso indirizzo su due aziende | `23505` sull'indice | `E_PORTA_INDIRIZZO_OCCUPATO` |

Nello stesso cluster, coi changeSet applicati, girano verdi **come app** i pgTAP di D12, K1 e K3: è la prova che lo
scratch non dà.

⚠️ K2 cambia la chiave: una corsa aperta prima del migrate e chiusa dopo dà un `WARNING` (lucchetto non posseduto), e il
lucchetto vecchio cade con la sua connessione. Meglio applicare senza un lavoro del backend in corso.

**Guide e note**: `gestione-offerte-commerciali` e `analisi-tracciamento-processi-e-job` **indietro**, aggiornate (la fila
sull'offerta; il rilascio se l'apertura fallisce). `emittenti-fiscali` e la nota `_iscrizione` **coerenti**: dicono già
che il modulo legge quella funzione. `fatturazione`, `numerazione-documenti-e-codici` e `automazione-db` non parlano di
questi lucchetti. Pagine `manual/`: due nuove (le due chiavi), sei aggiornate.

**Garanzie ritirate**: nessuna. **Al BE/FE**: nessun adeguamento per questo lotto; `IscrizioniRepository.utility_aperte`
torna a funzionare con l'apply. Nei due casi di corsa di K3 il BE riceve un errore di dominio già noto al posto di un
`23505`.

**La verifica (`/verifica-db`, sessione nuova, 2026-12-15).** Corretti nei file non applicati:

* **K2 e K4, la corsa annullata.** `WHEN OTHERS` non prende `query_canceled` (`statement_timeout`,
  `pg_cancel_backend`). Riprodotto sullo scratch: il lucchetto restava preso nell'apertura di `fn_job_run_start` e nel
  lavoro di `fn_run_and_log`, il cui COMMENT dice «si rilascia su ogni uscita». Ora l'annullamento rilascia e si
  propaga. Tre casi nuovi sono rossi senza la cura: `test-job-run-lucchetto-corsia-v1` (10) e
  `test-fn-run-and-log-lock-ed-esito-v1` (15, 16).
* **K3**: `SECURITY INVOKER` esplicito nel push (§5b), come nelle altre funzioni del lotto.

Reggono: i corpi di partenza del push e di `fn_run_and_log` contro la doc viva, le tre sedi di D12, le chiavi vecchie
(nessun altro corpo, test o file di `backend/` le scrive), la policy unica dell'offerta, i due registri senza RLS, gli
indici unici parziali di K1. Guide in più: `gestione-ordini` e `gestione-contratti` coerenti (dicono già che
un'offerta genera un contratto oppure un ordine).

**La corsa annullata lascia il verbale** (Tid, 2026-12-15; `20261214-69`, nato dopo l'apply del `-68`). Prima la sua
riga cadeva con la transazione, e un job che supera sempre il tempo massimo sembrava mai partito. Con un
`statement_timeout` vero sullo scratch la funzione arriva al verbale; la scrittura sul giornale lì non si vede, perché
il canale non è configurato. Comparirà una riga rossa anche per un job fermato a mano: è voluto.

⚠️ **Non provato**: una
transazione che collega due registri della stessa azienda mentre il secondo cambia azienda o utility può finire in
stallo (`40P01`), perché il registro ora si blocca prima del lucchetto. PostgreSQL ne annulla una, e i dati restano
giusti.

**I pgTAP da lanciare su dbdev (Tid)**: gli otto della tabella, più i tre del push e
`vendite/test-registro-fattura-nasce-con-emittente-v1`.

### 7.11 K5-bis — il lucchetto del push singolo (team BE, 2026-12-15)

Via di Tid il 2026-12-15. `CommessaPushOrchestrator.run` sceglie il lucchetto da `connection.in_atomic_block`, non da un
parametro: così nessun chiamante può sbagliare variante.

* **Dentro una transazione** (`pr_run_commesse_push_one`, da preventivo, ordine e DDT): `pg_try_advisory_xact_lock`,
  senza rilascio. Cade col `COMMIT` o col `ROLLBACK`.
* **Fuori** (`pr_run_commesse_push`, il batch): il lucchetto di sessione, com'era.
* La chiave è la stessa, quindi push singolo e batch si escludono ancora.

Due effetti in più. L'errore SQL di partenza ora esce com'è: prima lo copriva quello di `pg_advisory_unlock`
(«la transazione corrente è interrotta»). E il lucchetto dura fino al `COMMIT`: prima cadeva a fine giro, e un altro
push poteva partire senza vedere le scritture non ancora confermate.

**Prova**: `apps.vendite.tests.db.test_commesse_push_lucchetto_db`, sul database vero, tre casi nuovi. Col codice di
prima due sono rossi: l'errore SQL e la durata fino al `COMMIT`. Il terzo (batch e push singolo si escludono, da due
connessioni) è un presidio: verde anche prima.

**Guide**: `fatturazione` e `gestione-commesse` coerenti (parlano di un lucchetto consultivo, senza la variante).
`docs/it/backend/vendite/manual/api_run_commesse_push.md` **indietro**: portava ancora la chiave di prima di K5; aggiornata.
