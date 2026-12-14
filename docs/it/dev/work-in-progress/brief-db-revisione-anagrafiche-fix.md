# Brief DB — `anagrafiche`: i difetti emersi scrivendo le pagine mancanti

## ⏭️ Chi riparte — aggiornato al 2026-12-14

**Riparte: `/verifica-db` sul giro di F6, in una sessione nuova (riga 4-bis), sul lavoro già committato; la
sessione DB, con le verifiche del §3 e i pgTAP che riproducono gli altri difetti del §2.** La richiesta del §6.4 è
fatta dal team BE/FE il 2026-12-14 (riga 4-quater), da committare. F6 è applicato su dbdev il 2026-12-14 da Tid,
coi pgTAP del §6.3 verdi e la doc rigenerata, e committato lo stesso giorno (§6).

⚠️ Fino al 2026-12-14 qui c'era «Riparte: `/verifica-db` sul giro di F6 (riga 4-bis); poi Tid, con l'apply (riga
4-ter)»: l'apply è venuto prima della verifica, e anche il commit (Tid, 2026-12-14): la verifica resta, sul committato. D1 … D4, F1 e F6 sono decise da Tid il 2026-12-13 (§5). La documentazione è fatta (§1): 81 pagine `manual/` nuove, 10 blocchi comuni e i documenti esistenti
rimasti indietro, allineati al codice. Restano i difetti di codice (§2), letti sui corpi e mai riprodotti, e i
punti non verificati (§3).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ sessione DB | Le 81 pagine mancanti, i 10 blocchi, l'allineamento dei documenti indietro (2026-12-12) | §1 | — |
| 2 | ~~Tid~~ | ~~La rigenerazione della doc auto-generata e il commit della documentazione~~ ✅ committata in `d3edf8b0b` | §1 | — |
| 3 | ~~Tid~~ | ~~D1 … D4~~ ✅ decise il 2026-12-13, con F1 e F6 | §5 | — |
| 4-bis | `/verifica-db` | La verifica del giro di F6, in una sessione nuova | §6 | — |
| 4-ter | ~~Tid~~ | ~~F6: apply, i pgTAP del §6.3 su dbdev, doc rigenerata, commit~~ ✅ 2026-12-14 | §6.3 | — |
| 4-quater | ~~team BE/FE~~ | ~~La richiesta del §6.4: l'elenco generato dei codici e chi aspetta `E_CODICE_NON_MODIFICABILE` su quelle colonne~~ ✅ 2026-12-14, da committare | §6.4 | — |
| 4 | sessione DB | I non verificati del §3: verificarli sul catalogo e correggere la documentazione dove regge | §3 | — |
| 5 | sessione DB | Ogni difetto del §2 riprodotto con un caso costruito in un pgTAP, prima di scriverne la correzione | §2 | 3 |
| 6 | sessione DB | Il giro di codice, coi range dati da Tid | §2 | 5 e il via |

**Decisioni aperte di Tid**: nessuna (D1 … D4, F1 e F6 decise il 2026-12-13). **Da committare**: la metà BE del §6.4 (2026-12-14, su `dev/backend-tid`); la documentazione del §1 è in `d3edf8b0b`, il giro di F6 è committato il 2026-12-14.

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
- [ ] N1 … N6 verificati sul catalogo, e la documentazione corretta dove regge
- [x] D1 … D4 decise, con F1 e F6 (2026-12-13)

**Fase 3 — I difetti di codice**
- [ ] Ogni difetto del §2 riprodotto in un pgTAP (oppure smentito, e tolto)
- [ ] Il giro di codice
  - [x] F6: i lock delle sei colonne col codice del loro significato — 2026-12-14, scritto e provato sullo scratch (§6)
  - [x] F6: apply, pgTAP su dbdev come app, doc rigenerata — 2026-12-14 (Tid); su dbdev i sei lucchetti portano i
    codici nuovi (`dbops.vw_non_editable_fields`)
  - [x] F6: commit — 2026-12-14
  - [ ] F6: `/verifica-db`, sul committato
  - [x] F6: la richiesta al team BE/FE (§6.4) — 2026-12-14, da committare
- [ ] Le pagine `manual/` toccate dal giro: tolto il punto dalla loro sezione «⚠️ Che cosa oggi non copre»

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
