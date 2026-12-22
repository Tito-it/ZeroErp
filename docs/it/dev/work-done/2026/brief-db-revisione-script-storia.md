# Brief DB — Revisione dello schema `script`: archivio dei giri chiusi

> **Ultima revisione: 2026-12-22.** Archivio dei giri chiusi del brief di revisione dello schema `script`, aperto il
> 2026-12-20. Il documento vivo, con chi riparte, il piano a spunta, i lavori ancora da fare e le decisioni da
> costruire, è [brief-db-revisione-script.md](../../work-in-progress/brief-db-revisione-script.md); i rapporti delle nove
> aree sono nel suo allegato [brief-db-revisione-script-censimento.md](../../work-in-progress/brief-db-revisione-script-censimento.md).
> Due spostamenti, tutti e due di Tid e senza riscrivere il contenuto: i numeri dentro sono fatti datati.
> * **Il 2026-12-20**, in testa: la forma della documentazione com'era al censimento (§2), la doc falsa da correggere
>   (§3.2), le guide non coerenti (§3.6), le verifiche della sessione che coordina (§3.7), EH-12 (§4.1), come si è
>   fatto il giro 0 (§6) e il giro 0 area per area (§8), più i COMMENT rimasti indietro, per il giro dei metadati (§9).
> * **Il 2026-12-22**, in fondo, in «Spostato dal documento vivo il 2026-12-22»: il piano com'era (§0), il racconto e
>   le righe chiuse di «Chi riparte», le guide verificate dei giri chiusi, i difetti più gravi (§3.1), i ritirati
>   (§3.4), i giri 1a e 1b (§4.2), l'esito dei ritiri (§4.3), D-21 (§4.4), Q-S-23 (§4.5), la mappa (§4.6), le decisioni
>   (§5), il censimento di Q-S-15 (§5.1), le richieste al BE fatte (§7), i difetti nuovi (§8.1) e l'analisi critica
>   del piano (§9-bis, perché il §9 qui è già dei COMMENT).
> I titoli portano la numerazione del documento vivo, perché changeSet, pgTAP e pagine citano quei paragrafi; i
> rimandi dentro i pezzi sono al documento vivo.

## Il piano a spunta com'era al 2026-12-20

* **Fase 1 — Il censimento in sola lettura** (§2, §3)
  * [x] La forma delle 356 pagine `manual/` e gli oggetti senza pagina (2026-12-20)
  * [x] I chiamanti di ogni oggetto, ricalcolati con `pg_depend` (2026-12-20)
  * [x] Le nove aree lette contro codice e guide, i rapporti nell'allegato (2026-12-20)
  * [x] Le verifiche a campione della sessione che coordina (§3.7, 2026-12-20)
* **Fase 2 — Le decisioni** (§5)
  * [x] EH-12: nel giro della mail, prima dell'apply; nota in testa a quel brief (Tid, 2026-12-20, §4.1)
  * [x] Q-S-1 … Q-S-5, Q-S-7 … Q-S-10, Q-S-12, accolte come proposte (Tid, 2026-12-20)
* **Fase 3 — Giro 0, la documentazione** (§6, §8), un'area per volta, nell'ordine A1, A2, B, C1, C2, D, EH, F, G
  * [x] A1: 42 pagine conformi (2 nuove), tre guide (2026-12-20, §8.1)
  * [x] A2: 55 pagine conformi (9 nuove), tre guide (2026-12-20, §8.2)
  * [x] B: 36 pagine conformi (6 nuove), quattro guide (2026-12-20, §8.3)
  * [x] C1: 46 pagine conformi (4 nuove), quattro guide (2026-12-20, §8.4)
  * [x] C2: 53 pagine conformi (11 nuove), due guide (2026-12-20, §8.5)
  * [x] D: 57 pagine conformi (13 nuove), una guida (2026-12-20, §8.6)
  * [x] EH: 37 pagine conformi (12 nuove), due guide; `sorgente-polimorfa` lasciata al giro della mail (2026-12-20, §8.7)
  * [x] F: 41 pagine conformi (4 nuove), due guide; la parte di `gestione-degli-indirizzi` contraddetta resta a Q-S-6 (2026-12-20, §8.8)
  * [x] G: 60 pagine conformi (10 nuove), quattro guide (2026-12-20, §8.9)
  * [x] Le pagine `manual/` riportate alla cornice; il contenuto falso e stantio corretto al presente, i difetti
    ancora aperti in «⚠️ Che cosa oggi non copre» (2026-12-20, aree del §8)
  * [x] Le pagine mancanti dei concetti di dominio (2026-12-20); gli oggetti senza pagina sono dettagli interni,
    elencati area per area
  * [x] Le guide indietro del §3.6 (2026-12-20); `sorgente-polimorfa` completata dalla sessione che coordina dopo il
    commit del giro della mail. Restano le parti **contraddette**: `gestione-degli-indirizzi` (Q-S-6), `distinta-dei-kit`
    §5 (Q-S-11)
  * [x] Il file vuoto `docs/it/dbzero/script/views/Nuovo Documento di testo.txt` tolto (2026-12-20)
  * [x] La doc auto-generata rigenerata (Tid, 2026-12-20)

## «Chi riparte» com'era al 2026-12-20

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ sessione DB | Il censimento in sola lettura: forma delle pagine, chiamanti, nove aree lette da agenti, verifiche a campione (2026-12-20) | §2, §3, [censimento](../../work-in-progress/brief-db-revisione-script-censimento.md) | — |
| 2 | ✅ Tid | EH-12: il preambolo comune va in un BB nel giro della mail, prima dell'apply; nota scritta in testa a [brief-db-email-documenti-stampati](brief-db-email-documenti-stampati.md) (2026-12-20) | §4.1 | — |
| 3 | ✅ Tid | Le decisioni del §5: accolte come proposte, tranne Q-S-6 e Q-S-11 (2026-12-20) | §5 | 1 |
| 3-bis | ✅ Tid | Il via al giro 0, da A1 a G in ordine (2026-12-20) | §6 | 3 |
| 4 | ✅ sessione DB | Giro 0: la documentazione, un'area per volta (forma, contenuto falso, pagine mancanti, guide indietro), tutte e nove le aree (2026-12-20) | §6, §8, fase 3 | 3-bis |
| 4-bis | ✅ Tid | Rigenerare la doc auto-generata di `script` (le righe di inclusione delle pagine nuove: nota in fondo al §8), 2026-12-20 | §8 | 4 |

## 2. La forma della documentazione

Controlli di `standard-guide.md` §«Verifica di una pagina `manual/`», lanciati su tutte le pagine il 2026-12-20.

* **Schede auto-generate**: allineate al catalogo, nessun oggetto senza scheda e nessuna scheda senza oggetto. Resta un
  file vuoto, `views/Nuovo Documento di testo.txt`.
* **Pagine `manual/`**: 356, di cui **72 conformi**. Le altre:

| Difetto | Pagine |
| --- | --- |
| «Ultimo aggiornamento» assente | 202 |
| marcatori `rev`, `latest review`, `brief-` fuori da «Note di migrazione» | 196 |
| primo paragrafo dello Scopo che comincia con `(` (finisce nell'indice dello schema) | 164 |
| firma `signature-core.md` assente | 119 |
| blocchi di codice (`sql`, `json`…) | 97 (più 17 con blocco senza lingua) |
| «🎯 Scopo Principale» assente | 65 |
| titolo fuori cornice | 61; 23 con un `#`, 26 con più `##` |
| etichette del «Vedi anche» senza `>` | 37 |
| «Vedi anche» assente | 24 |
| link `/dbzero/…` morti | 3 |

* **Oggetti senza pagina**: 124 su 480. Gli agenti li hanno divisi fra **concetti di dominio**, che vogliono una pagina,
  e **dettagli interni**, a cui basta un COMMENT giusto (elenco per area nell'allegato, sezione DOC-MANCANTE).


## 3. Il censimento: le parti chiuse

### 3.2 La doc che dice il falso

Le voci DOC-FALSA (circa 60) si correggono nel giro 0. Le più gravi, perché portano chi legge a una regola sbagliata:

* B-6, B-7: la pagina di `fn_scope_ef_whitelist` («utente NULL → true», «whitelist vuota → accesso globale»: il codice
  dà `false`); i COMMENT di cinque `via_*` descrivono deleghe che non esistono; la guida dei permessi §7.1 e
  `contratto-guc-app` mettono le policy su funzioni che non le reggono più (la sede è `fn_get_emittenti_scope_pk_ids`);
* A2-8: `fn_veste_utilizzabile` «legge solo tabelle senza RLS» (`identita_digitali` è sotto RLS e la funzione è INVOKER);
* A1: `fn_guard_soggetto_ruolo` «crea il record» (non scrive niente); quattro pagine con la catena dei permessi di
  prima e una tabella che non esiste;
* C1-6: `fn_stato_emissione_id` «il reso non si emette»; C1-7: sette capability su otto non dicono la regola del permesso;
* C2-3, C2-4: colonne ritirate il 2026-10-20 descritte come vive; «`fn_check_preventivo_accettabile` non esiste»;
* D-8: la pagina di `trgfn_righe_default_fonte_qta` (CHECK che non esistono, una regola rovesciata, una matrice
  fotografata);
* G-11 … G-14: `fn_log_and_raise_error` consiglia una chiamata a cinque argomenti che non si risolve; `vw_audit_sources`,
  `trgfn_audit_data_user_generic`, `trgfn_canale_origine_immutable` descrivono colonne, ripieghi e fasi diverse dal vero;
* EH-5 … EH-7: codici di sorgente vecchi, un errore che non si solleva, una cascata messa nella vista invece che nella
  funzione;
* F-3, F-8: una colonna che non esiste, il validatore CF/P.IVA descritto com'era prima.


### 3.6 Le guide

Esiti non coerenti (dettaglio nell'allegato, sezione «Guide» di ogni area):

| Guida | Esito | Da |
| --- | --- | --- |
| `architettura-permessi-e-autorizzazioni` §2.3, §6.1, §7.1, §7.3, §13.3 | indietro | A1, B |
| `contratto-guc-app` §6, §7.2, §7.3, riquadro in testa | indietro, e in parte contraddetta dal codice (la sede della veste di sessione, Q-S-2) | A1, A2, B |
| `processi-automatici-classe-e-identita` | indietro (la riattivazione) | A2 |
| `emittenti-fiscali` | contraddetta dal codice sul banner di setup (Q-S-3) | A2 |
| `gestione-magazzino` r. 83 | indietro (`via_lotto` è il lotto di fatturazione) | B |
| `linee-guida-sql` §2 (r. 163), §12.4 | indietro | B, C2 |
| `modello-documento-di-vendita` §4, §6 | indietro (la scadenza; «domani» superato) | C1, C2 |
| `gestione-commesse`, `gestione-ordini` §4-5, `gestione-ddt` §4.4 | indietro | C1, EH |
| `gestione-preventivi` ~619-621 | indietro | C2 |
| `gestione-listini` §5.2.1, §6.1 | indietro | D |
| `distinta-dei-kit` §5 | contraddetta in parte dal codice (Q-S-11) | D |
| `sorgente-polimorfa` §4, §7.2 | indietro (non nomina `fn_sorgente_provenienza`) | EH |
| `gestione-conti-bancari` | indietro rispetto all'uso (Q-S-9) | EH |
| `gestione-degli-indirizzi` | contraddetta dal codice (Q-S-6), e indietro | F |
| `soggetti-e-ruoli-anagrafici` r. 183 | indietro, minore | F |
| `Messaggi-di-Errore-e-Generazione-Log` | indietro (volatilità, canali, le funzioni morte) | G |
| `storicizzazione-tabelle` | indietro, e il codice non la rispetta (G-1) | G |
| `linee-guida-trigger` r. 103 | indietro | G |
| `pgtap-come-si-scrive-un-test` | indietro, lieve | A1 |

Le altre guide e le note di dominio sono coerenti. Una guida indietro si aggiorna nel giro 0; una contraddetta aspetta
la decisione.


### 3.7 Le verifiche della sessione che coordina (2026-12-20)

Rilette sul catalogo di dbdev, per controllare i rapporti a campione:

* **B-1**: confermato sul corpo (colonna assente → NULL → `RETURN NEW`); i 36 montaggi di oggi puntano tutti a una
  colonna che esiste. È una fragilità, non un buco aperto.
* **A1-1**: confermato, il corpo filtra `id.attivo` e `ru.attivo`.
* **F-1**: confermato, `v_search := NULLIF(BTRIM(p_search), '')` poi `ILIKE '%' || v_search || '%'` su
  `indirizzo_normalizzato`.
* **G-6**: confermato, con id inesistente `v_already_ended` è NULL, `COALESCE(…, TRUE)` salta il rilascio, nessun errore.
* **D-21**: confermato, quattro funzioni per cinque tabelle (`script` su contratti ed eccezioni d'offerta, `vendite`
  su preventivi, ordini, DDT).
* **C2-2**: confermato, la `EXISTS` del punto 5 filtra `drc.attivo` e non `dr.attivo`.
* **I morti**: ricalcolati con `pg_depend` e i corpi senza commenti, perché il primo conteggio non vedeva i chiamanti
  `BEGIN ATOMIC` (così `fn_segment_key_riga` sembrava morta, e non lo è).


## 4. I lavori proposti: le parti chiuse

### 4.1 Urgente, fuori dai giri: EH-12

Nel working tree, non committate, ci sono `script.fn_get_sorgente_controparte_sr_id` e `script.fn_get_sorgente_altre_parti`
(`20_code/script/20261219-28`, `-29`, giro di [brief-db-email-documenti-stampati](brief-db-email-documenti-stampati.md)).
Ripetono il preambolo di circa 40 righe di `fn_get_sorgente_emittente_sr_id` (tipo, `E_SORG_CONF`, `E_SORG_KEY_MISSING`,
`fn_sorgente_documento`, lettura della colonna con `EXECUTE`), e le copie già divergono: per il documento assente
l'emittente solleva `E_SORG_EMITTENTE_NON_RISOLTO`, la controparte `E_SORG_NOT_FOUND`; l'emittente sceglie la colonna
per presenza, la controparte per dichiarazione (`controparte_selector`). Prima del commit le due funzioni sono ancora
file nuovi e si possono rifare sopra un BB comune; dopo, servono changeSet nuovi. Non verificato dalla sessione che
coordina.

**Riletto sui corpi e deciso (Tid, 2026-12-20).** Il preambolo è identico nelle tre funzioni, e la divergenza sul
documento inesistente è confermata. Le due funzioni nuove non sono applicate né committate. Si corregge **nel giro
della mail, prima dell'apply**: un BB che risolve tipo, chiave e documento con un codice solo (`E_SORG_NOT_FOUND`);
le due nuove riscritte; la gemella sul BB nel lotto H, che già la ricrea (D-27 di quel brief). La nota, con la
garanzia che cambia e i lettori del codice, è in testa a
[brief-db-email-documenti-stampati](brief-db-email-documenti-stampati.md). La scelta della colonna dell'emittente
resta qui (Q-S-5).


## 6. Il giro 0: come si fa

Come il giro 0 di `ui` e di `anagrafiche`: un'area per volta, un agente per area e la sessione che coordina che
rilancia i sei controlli e legge le pagine riscritte. Ogni pagina:

* prende la cornice di `standard-guide.md` e perde codice, marcatori, nomi di brief e fotografie di dati;
* descrive il comportamento di **oggi**, difetti compresi: un difetto ancora aperto sta in «⚠️ Che cosa oggi non copre»,
  con il suo id, e si toglie quando il giro che lo corregge è applicato;
* corregge le voci DOC-FALSA e DOC-STANTIA della sua area;
* nasce, se manca, solo per i concetti di dominio; a un dettaglio interno basta il COMMENT, che si corregge nel giro dei
  metadati.

Le guide indietro del §3.6 si aggiornano nel giro 0 dell'area che le ha trovate. Le guide contraddette aspettano la
decisione. La doc auto-generata la rigenera Tid alla fine di ogni area.


## 8. Il giro 0 — lo stato per area

Un agente per area, in ordine; la sessione che coordina rilancia i controlli di forma su tutte le pagine dell'area,
legge il diff delle guide e controlla a campione le pagine contro il corpo vivo. La doc auto-generata la rigenera Tid
alla fine del giro (le schede includono le pagine `manual/`).

### 8.1 A1 — permessi (2026-12-20)

* **Pagine.** Le 42 pagine dell'area sono conformi ai controlli (rilanciati dalla sessione che coordina). Due nuove:
  `fn_get_permessi_ereditati_aree` e `fn_get_permessi_ereditati_azioni`. `fn_get_override_scaduti`, senza consumatori,
  resta in cornice col fatto scritto in «Che cosa oggi non copre». Riscritte nel contenuto le pagine false del
  rapporto: `fn_guard_soggetto_ruolo`, `fn_resolve_livello_area`, `fn_get_user_permissions_map`,
  `fn_get_profili_accesso_applicabili`, `fn_is_super_admin`, `fn_resolve_emittente_for_user`, `fn_guard_azione`,
  `fn_guard_livello_area`, `fn_area_consente_azione`. I difetti aperti (A1-1 la veste da `attivo`, A1-2 il super admin
  fuori catalogo e gli altri) stanno al presente in «⚠️ Che cosa oggi non copre».
* **Guide.** `architettura-permessi-e-autorizzazioni` §2.3 (via le azioni ritirate), §6.1 (il tetto d'area, via l'id
  di seed), §7.3 (la catena in sei passi su tre funzioni), §13.3 (quattro guard, «senza scadenza»);
  `contratto-guc-app` §7.2 (`fn_is_super_admin` legge la GUC come controllo di contesto); `pgtap-come-si-scrive-un-test`
  (il livello d'area si cerca sempre). Data aggiornata, nessun nome di brief.
* **Il rapporto smentito in due punti:** `fn_applica_crea_operatore` non chiama `fn_guard_soggetto_pf_pura` e
  `trgfn_profili_accesso_bindings_guard_coerenza` non chiama `fn_get_profili_accesso_applicabili`: il nome compare solo
  in un commento.
* **Difetti nuovi, trovati scrivendo** (da verificare col pgTAP nel giro che li tocca):
  * `fn_resolve_livello_area` dà `TUTTO` al super admin anche su un'area che il catalogo non ha (provato su dbdev
    dall'agente): è lo stesso tema di Q-S-7 e va nello stesso giro;
  * `fn_check_azione_processo` risponde anche per un'azione spenta: `fn_get_permessi_effettivi_azioni` non guarda
    `attivo`;
  * oltre a `E_COD_INT_RUOLO`, anche `E_SOGGETTI_RUOLI` riceve un segnaposto sbagliato in `fn_guard_soggetto_ruolo`.
* **Per i giri dopo:** il COMMENT di `fn_get_permessi_ereditati_azioni` nomina chiamanti che non la chiamano più
  (giro dei metadati); `fn_ambiente_dichiarato` è dell'area G.

### 8.2 A2 — accessi (2026-12-20)

* **Pagine.** 55 pagine conformi ai controlli (rilanciati dalla sessione che coordina): 43 riscritte, 9 nuove (le
  quattro delle porte, `fn_vesti_della_porta`, `fn_veste_della_sessione`, `fn_riattiva_utente_tecnico`,
  `fn_username_di_default`, `fn_password_inutilizzabile`), 3 già conformi. Senza pagina, perché dettagli interni:
  `fn_check_ponte_django_presente`, `fn_denominazione_della_credenziale`, `fn_iscrizione_parametri`. I difetti aperti
  (A2-1 il banner, A2-2 la riattivazione, A2-3 l'errore generico della porta di manutenzione, A2-9 i tre ordinamenti
  della veste) stanno in «⚠️ Che cosa oggi non copre».
* **Guide.** `contratto-guc-app` §6 (la sede unica c'è per l'utente, non per veste e identità: oggi le policy e più
  funzioni leggono le GUC direttamente, con due significati della GUC vuota; nessuna sede anticipata, Q-S-2), §7.3 (il
  `NULLIF` solo su `current_identita_id`), il riquadro dell'area tecnica (`current_identita_id`);
  `processi-automatici-classe-e-identita` (i livelli del tesserino sono tre: legame, veste, utente; la regola «la
  riattivazione li riaccende tutti» resta, è il codice a non rispettarla, A2-2); `architettura-multi-face-auth` §6.2.
  `emittenti-fiscali` non toccata (Q-S-3 corregge il codice).
* **Il rapporto smentito:** `fn_get_operatore_detail` non chiama `fn_has_identita_attiva` (solo un commento); A2-8
  tocca più chiamanti INVOKER dei tre elencati; `fn_veste_utilizzabile` ha anche il lettore
  `fn_get_identita_ba_perimetro`.
* **Una domanda nuova per Tid — il cambio password obbligato non lo accende nessuno.** Pagina e COMMENT di
  `fn_imposta_deve_cambiare_password` dicevano che l'invito lo accende. Riletto dalla sessione che coordina: la
  chiamano il backend (`auth_repository.set_deve_cambiare_password`, che il suo commento dice usato al cambio password
  e all'attivazione, col valore falso) e `anagrafiche.fn_conferma_reset_password`, che lo spegne. Nessuno lo mette a
  vero. Il modello lo vuole acceso all'invito, o a una password data dall'amministratore? Oggi la pagina dice il vero
  (nessuno lo accende).
* **Per i giri dopo:** `processi-automatici-classe-e-identita`, riga 229, cita ancora un brief per percorso (fuori dai
  punti di A2: si toglie nel giro di B o alla chiusura).

### 8.3 B — perimetro RLS (2026-12-20)

* **Pagine.** 36 pagine conformi ai controlli (rilanciati dalla sessione che coordina): le 30 esistenti riscritte, 6
  nuove (`fn_get_identita_ba_perimetro`, `fn_scope_ba_perimetro`, `fn_scope_sr_perimetro`, `fn_scope_note_ef_perimetro`,
  `fn_scope_note_cliente_perimetro`, `trgfn_guard_riferimento_stesso_emittente`). Senza pagina: i `via_*` senza pagina
  (Q-S-1, si ritirano o confluiscono nel BB) e due dettagli, `fn_scope_email_ambito` e
  `trgfn_righe_guard_erogazione_perimetro` (quest'ultimo è un guard di riga: lo riguarda l'area D). In «⚠️ Che cosa oggi
  non copre»: B-1 (fragilità del montaggio, coi montaggi di oggi giusti), B-3 e B-4 (l'assegnazione del super admin),
  B-5, B-11 (il registro che nessuno legge), i sette `via_*` con pagina e senza consumatori.
* **Guide.** `architettura-permessi-e-autorizzazioni` §7.1 (la sede delle regole è `fn_get_emittenti_scope_pk_ids`;
  le policy non passano da `fn_check_user_emittente_scope`); `contratto-guc-app`, il riquadro in testa e la tabella
  §7.1; `gestione-magazzino` (tolto `via_lotto`, che è il lotto di fatturazione); `linee-guida-sql` §2, la frase sugli
  adattatori dello scope.
* **Guide segnalate e non toccate:** `contratto-guc-app` §5.1 usa ancora `fn_scope_ef_whitelist` e
  `fn_scope_ba_ownership` come esempi (cadono con Q-S-1); `soggetti-e-ruoli-anagrafici` §5b, sospetta come B-8, all'area
  F; `emittenti-fiscali` non dice che cosa fa la riga di un super admin (B-3, insieme a Q-S-3); la voce del registro dei
  residui sui COMMENT dei `via_*` conta male (B-15): si corregge chiudendola alla fine di questo brief.
* **Il rapporto smentito o completato:** B-5 (la riga del fornitore si vede anche per la policy di proprietà); B-6
  (anche i COMMENT di `via_commessa` e `via_listino` dicono «delega a `via_sr`», falso); `fn_scope_identita_processo`
  aveva pagina e COMMENT falsi; `trgfn_guard_riferimento_stesso_emittente` protegge anche i magazzini degli eventi
  asset; `vw_preventivi_list`, citata da una pagina, non esiste più.
* **Il confine col giro della mail.** La pagina di `fn_scope_email_ambito_perimetro` porta già la regola «dentro
  l'azienda scelta», scritta dalla sessione della mail per il suo `20261219-43` non ancora applicato; qui se n'è
  sistemata solo la forma. Dalle aree successive le pagine degli oggetti di quel giro non si toccano (elenco nelle
  istruzioni degli agenti: le tre funzioni della parte del documento, `fn_get_sorgente_emittente_sr_id`, le funzioni
  dello scope e dell'esito delle mail, `fn_check_invia_email_documento`).
* **Per il giro dei metadati:** i COMMENT dell'elenco nel resoconto dell'area, più `trgfn_guard_emittente_scope` e la
  riga `EF_WHITELIST` del seed di `config.scope_policy` («whitelist vuota = accesso globale», falso).

### 8.4 C1 — modello del documento (2026-12-20)

* **Pagine.** 46 pagine conformi ai controlli (rilanciati dalla sessione che coordina): 42 riscritte, 4 nuove
  (`fn_stato_iniziale_id`, `trgfn_doc_guard_listino_documento`, `trgfn_doc_terminale_senza_uscita_manuale`,
  `vw_stati_doc_reso_merce_rientrata`). Senza pagina, dettagli interni: `fn_doc_indirizzi_sede` (il COMMENT falso,
  C1-9, al giro dei metadati) e `fn_doc_lock_condizione_vale`. Le capability descrivono il contratto di oggi; in «⚠️ Che
  cosa oggi non copre» stanno `can_change_state` coi suoi tre significati, `reason`/`reasons`, la precedenza dei motivi,
  i motivi del lotto scelti dal nome dell'azione, `'CHIUSA'` scritto nel codice, la ristampa del lotto solo da
  `DEFINITIVA`. Q-S-4 non è descritta come fatta; D-1 … D-3 del rapporto restano domande (§4.5).
* **Guide.** `modello-documento-di-vendita` §4 (la scadenza fra i significati; i nomi-porta `fn_stato_*_id` detti
  scelta voluta; «da uno stato terminale non si esce a mano» per i vocabolari che hanno la colonna `terminale`, niente
  per commessa e fiscale), il «Vedi anche», §6 (gli esempi veri delle azioni di riga al posto del «domani»);
  `gestione-commesse` (azioni, permesso, `can_change_state`); `gestione-ordini` §4.4 e `gestione-ddt` §4.4 (le azioni
  spente restano nell'elenco col motivo).
* **Il rapporto corretto:** `trgfn_doc_stato_solo_dal_verbo` è montato su tutte le dieci testate della mappa
  (riverificato sul catalogo dalla sessione che coordina; la pagina diceva solo bolla e reso); `reasons` è null anche
  nella bolla; `stato_codice` del contratto porta il codice dello stato; il `can_change_state` dell'offerta conta
  anche le azioni che non cambiano stato.
* **Doc falsa trovata scrivendo:** la pagina di `fn_get_stato_push_segment` negava un consumatore vero
  (`fn_list_consumi_da_pushare`); quella di `fn_doc_stato_codice` ripeteva «il reso non si emette».
* **Segnalati e non toccati:** `modello-documento-di-vendita` §10 (una fotografia datata) e §12 (link ai brief);
  `fn_doc_riga_modificabile` (area D) fuori cornice.
* **Per il giro dei metadati:** il COMMENT di `trgfn_doc_guard_listino_documento` («OFFERTA»), quello di
  `vw_stati_doc_ddt_merce_partita` (non nomina `fn_magazzino_documenti_aperti`, che la legge).
* **Il giro della mail ha fatto EH-12** (§4.1): `20261219-62` crea il BB `fn_sorgente_documento_richiesto`, `-63`
  porta sopra `fn_get_sorgente_emittente_sr_id`. Non committati, non letti da questa sessione; la pagina del BB è di
  quel giro.

### 8.5 C2 — le check dei documenti (2026-12-20)

* **Pagine.** 53 pagine conformi ai controlli (rilanciati dalla sessione che coordina): 42 riscritte, 11 nuove. Senza
  pagina, dettagli interni: `fn_get_cliente_testata_documento`, `fn_indirizzo_documento_fuori_cliente`,
  `trgfn_guard_date_validita`. In «⚠️ Che cosa oggi non copre»: C2-1 (i motivi del preventivo annullabile senza i
  valori del messaggio) e C2-2 (la bolla e il componente della riga spenta), riconfermati sul corpo; C2-15 (offerta
  annullabile), confermato ma oggi non raggiungibile; C2-7 su lotto annullabile ed escludibile dal giro (la frase del
  catalogo parla dell'azione di un'altra porta). La sezione già presente in `fn_check_documento_interno_registrabile`
  (il seriale in un magazzino che l'operatore non vede) è tenuta. Tolto il «debito FE» falso.
* **Guide.** `gestione-preventivi` (i prezzi all'accettazione passano da `fn_check_preventivo_accettabile`, chiamata
  dal guard); `linee-guida-sql` §12.4: commessa e lotto non sono muti, portano in `reasons` i motivi delle loro check
  con `reason` e `reason_key`; manca solo la coppia sull'azione. Tolta la fotografia datata. ⚠️ Riletto dalla sessione
  che coordina: in bolla e reso `reasons` c'è solo sulle azioni con una check (emissione, annullo, merce) e vale null
  sulle altre; la tabella e il rapporto C1 dicono due metà dello stesso fatto.
* **Il rapporto smentito:** C2-16 non è raggiungibile (l'unico chiamante ricava l'ordine dalla riga); C2-17 resta una
  domanda (§4.5), la pagina dice solo che la funzione è INVOKER; il terzo caso di C2-7; la pagina di
  `fn_check_registro_forma_modificabile` era falsa (quattro colonne protette, non tre); il «nessun pgTAP» di più voci;
  la check della bolla ha tredici motivi e il verbo non la chiama; `attivita_fatturabili` ha la RLS.
* **Per il team BE/FE** (fuori dal perimetro DB, da girare con la prossima richiesta): in `it.json` la frase di
  `righe_rettificate` sembra rovesciata; un commento stantio in `resi_service.py` (riga 786 al 2026-12-20).
* **Per il giro dei metadati:** l'elenco dei COMMENT indietro nel resoconto dell'area.

### 8.6 D — righe del documento (2026-12-20)

* **Pagine.** 57 pagine conformi ai controlli (rilanciati dalla sessione che coordina): 36 riscritte, 13 nuove, 8 già
  conformi; 9 oggetti senza pagina, dettagli interni col COMMENT coerente. I due oggetti di confine: una pagina breve per
  `trgfn_righe_guard_erogazione_perimetro` (la sede sulla tabella della regola del perimetro),
  `fn_doc_riga_modificabile` riportata alla cornice. In «⚠️ Che cosa oggi non copre»: il prezzo in attesa (D-1, D-21:
  riverificato dall'agente sul catalogo, **nessuna** delle quattro copie blocca `listino_versione_id`,
  `listino_riga_id` e `prezzo_resolver_context`, non solo quella di `script`), D-2, D-3 (in cinque pagine), D-4, D-5,
  D-6, D-16. Q-S-11 descritta senza prendere posizione; la pagina di `trgfn_componenti_calcola_quantita` dice l'ordine
  vero dei trigger (D-7).
* **Guida.** `gestione-listini` §5.2.1 (il prezzo del kit nei tre casi del corpo, compreso il prezzo vuoto, e la
  provenienza `COMPONENTI`) e §6.1 (il guard del prezzo in attesa per dominio su preventivi, ordini, bolle, generico su
  contratti ed eccezioni d'offerta; tutti a elenco fisso di colonne, la riga padre ad allowlist). Non toccate:
  `distinta-dei-kit` §5 (Q-S-11 aperta); `fatturazione` §importo, indietro su «default 2 / HALF_UP» (all'area G, se è
  di `fn_arrotonda_importo`).
* **Una domanda nuova per Tid — il componente obbligatorio si cancella.** `trgfn_componenti_guard_obbligatorio` è
  montato sulle cinque tabelle dei componenti solo per `UPDATE` (riletto dalla sessione che coordina): spegnere un
  componente obbligatorio si rifiuta, cancellarlo no; sulla cancellazione c'è solo il trigger «documento in bozza».
  Cancellare in bozza un componente obbligatorio è ammesso dal modello, o è un buco?
* **Presidi deboli:** il caso 25 del pgTAP del prezzo in attesa sui contratti si salta quando manca un componente in
  attesa: può essere verde senza provare niente (corollario sui test di `.codex/AGENTS.md`).
* **Fuori area:** `fn_check_listino_cambiabile` ha lo stesso difetto di D-3 (motivi senza `reason_key`).
* **Il rapporto smentito** in dieci punti (D-7 sulle offerte, D-8 (d), metà di D-19, pagine date per buone ed erano
  false): l'elenco nel resoconto dell'area.

### 8.7 EH — sorgente polimorfa, segment key, check di dominio (2026-12-20)

* **Pagine.** 37 pagine conformi ai controlli (rilanciati dalla sessione che coordina): 19 riscritte o corrette, 12
  nuove (le sette della sorgente polimorfa con `fn_sorgente_provenienza`, `fn_segment_key`, e quattro di dominio:
  magazzino dell'emittente, codice bancario, porta quantità, conti del ruolo), 8 già conformi; 5 oggetti senza pagina
  (`fn_segment_key_riga/_sorgente/_uid`, `fn_sorgente_guard_argomenti/_montaggi`), dettagli interni. Esclusa la pagina
  di `fn_get_sorgente_emittente_sr_id`, del giro della mail.
* **Pagine false corrette dal corpo:** EH-5 (`fn_get_testata_id_di_riga` elencava codici di sorgente che non esistono
  più), EH-6 (il clone del catasto risponde NULL, non solleva), EH-7 (la cascata del conto sta nella funzione, non nella
  vista), EH-8 ed EH-9 (il `search_path`). Stantie corrette: EH-10, EH-17, EH-18, EH-20, EH-21.
* **In «⚠️ Che cosa oggi non copre»:** EH-1, EH-2, EH-3, EH-13 e la funzione del conto senza consumatori. Q-S-8 e
  Q-S-9 non sono descritte come fatte.
* **Guide.** `gestione-conti-bancari` (la funzione del conto oggi non ha lettori e aspetta il primo consumatore, come
  dice Q-S-9); `gestione-commesse`, solo l'esempio di `fn_upsert_commessa_attivita`: la chiave fuori grammatica passa a
  `fn_segment_key` (firma riscontrata sul catalogo), e la guida dice che la chiave la costruisce solo lei. Restano in
  quella guida due nomi di brief più vecchi (righe 85 e 847), per il giro dei metadati delle guide.
* **Lasciata al giro della mail: `sorgente-polimorfa`.** Le mancano `fn_sorgente_provenienza` (§4, §7.2, «Vedi
  anche») e la riga «di chi è?» per la controparte; la grammatica della segment key non sta in nessuna guida (oggi solo
  nella pagina di `fn_segment_key`). Si aggiunge dopo il commit di quel giro.
* **Il rapporto smentito:** su EH-9, `pagamenti.fn_get_saldo_rata` nomina `fn_check_scadenza_di_fattura` solo in un
  commento, non la chiama.
* **Presidi deboli:** nessun pgTAP prova da sole `fn_sorgente_provenienza`, `fn_segment_key` e
  `fn_get_catasto_source_by_istanza`.
* **COMMENT indietro** (per il giro dei metadati): quattordici, fra cui `fn_get_testata_id_di_riga` (codici corti),
  `fn_get_conto_bancario_predefinito` («cascata 7 livelli»), `fn_sorgente_chiave_uuid` (tabelle testuali),
  `fn_segment_key_riga` e `_sorgente` (un brief e «L2e-2», EH-19); l'elenco nel resoconto dell'area.

### 8.8 F — anagrafiche (2026-12-20)

* **Pagine.** 41 pagine conformi ai controlli (rilanciati dalla sessione che coordina): 33 riscritte, 4 nuove
  (`fn_resolve_controparte_ba_id`, `fn_check_codice_fiscale_coerente`, `fn_id_fiscale_univoco_cf_piva`,
  `fn_identificativo_fiscale_forma`), 4 già conformi; 7 oggetti senza pagina (le sei parti del CF e
  `fn_ragione_sociale_completa`), dettagli interni. Nessun oggetto del giro della mail nell'area.
* **Pagine false corrette dal corpo:** `fn_validate_cf_piva_it` e `fn_get_soggetto_dati_by_ruolo` (F-8),
  `fn_disdetta_cliente`, `fn_get_indirizzo` (non è «multi-row»), `fn_get_entita_ruolo_detail`,
  `trgfn_default_emittente_fiscale` (montata su 12 tabelle, mancava `magazzino.lotti`).
* **In «⚠️ Che cosa oggi non copre»:** F-1 … F-6, F-12, F-13, F-17, F-19; Q-S-6 senza prendere posizione; gli oggetti
  senza chiamanti, fra cui `fn_disdetta_cliente` e `fn_subentro_cliente`, che aspettano il consumatore.
* **Guide.** `gestione-degli-indirizzi`: solo `fn_get_indirizzi_by_soggetto`, oggi senza chiamanti (si legge la vista
  resolved). `soggetti-e-ruoli-anagrafici`: «due aspetti» diventa «tre» (presenza, formato, coerenza); in §5b un
  paragrafo su quale delle due funzioni di perimetro usano le policy. Sospetto B-8 **smentito** sulla guida: la tabella
  era giusta. Riscontrato dalla sessione che coordina su `pg_policy`: 182 policy usano `_pk_ids`, 7 `_sr_ids` (la
  famiglia del billing account).
* **Lasciate a Tid (Q-S-6), `gestione-degli-indirizzi`:** le righe 155–159, 196, 198 e 806 dicono che processi e
  documenti scelgono l'indirizzo con la catena fra tipi o con `fn_get_indirizzo`; il codice dei documenti non lo fa.
* **Il rapporto smentito:** `fn_tipo_contatto_proposto_id` e `fn_get_entita_ruolo_detail` erano date conformi e non lo
  erano; tre lettori di `vw_indirizzo_completo` stanno solo in un commento; il guard della bolla non usa più
  `fn_indirizzi_obbligatori_mancanti`; F-6 oggi non si raggiunge; `fn_disdetta_cliente` non è viva: il riferimento
  del BE è un commento.
* **Domande nuove per Tid** (verificate sul catalogo dall'agente):
  1. `fn_get_indirizzo` non dice da quale livello viene la riga: al livello del soggetto l'id è quello di
     `indirizzi_soggetti`, non di `indirizzi`. Oggi è latente (l'unico chiamante legge solo indirizzo e comune); va
     con Q-S-6.
  2. Per Q-S-6: le catene fra tipi sono tre, le due matrici di `fn_get_indirizzo` e il ripiego dello slot dei
     documenti (`tipi_indirizzi_allowed.ripiego_tipo_indirizzo_id`).
  3. `trgfn_sync_stato_iso2`: la copia di `stato_iso2` in `forme_giuridiche` e `tipi_soggetto_dettaglio` non segue un
     cambio di `config.stati.codice_iso2`. Si propaga, o la colonna copiata si ritira?
  4. Q-S-9 vale anche per `fn_disdetta_cliente` (verbo del modello senza chiamante)? Le pagine oggi dicono che aspetta
     il consumatore.
  5. Nella ricerca (`fn_search_soggetti_universale`, `fn_search_stradario`) `%` e `_` del termine fanno da jolly.
* **Presidi deboli:** diverse funzioni senza pgTAP proprio; il test di F-3 fissa il testo grezzo del RAISE.
* **COMMENT indietro:** una ventina, l'elenco nel resoconto dell'area (per il giro dei metadati).

### 8.9 G — infrastruttura (2026-12-20)

* **Pagine.** 60 pagine conformi ai controlli (rilanciati dalla sessione che coordina): 31 riscritte, 10 corrette in un
  punto, 10 nuove, 9 già conformi; 3 oggetti senza pagina (`fn_intero_positivo_da_testo`, `fn_stato_id_dichiarato`,
  `fn_pgtap_registro_fattura`), dettagli interni. `fn_ambiente_dichiarato` ha una pagina breve: ha lettori veri (due
  viste di presidio, un guard, `dbops.fn_processo_acceso_dichiarato`, due chiamate del backend).
* **In «⚠️ Che cosa oggi non copre», al presente:** G-1, G-3, G-4, G-5, G-6 (decisi, non fatti), G-2, G-7 … G-10,
  G-26, G-31.
* **Guide.** `Messaggi-di-Errore-e-Generazione-Log` (`fn_get_messaggio` è STABLE; i canali sono tre, con `DATATYPE`;
  le façade `fn_log` e `log` senza chiamanti; G-11 la guida non lo ripeteva); `storicizzazione-tabelle` (`p_as_of` è
  `timestamptz`; G-1 come limite di oggi, correzione decisa); `linee-guida-trigger` r. 103 (la fase è `a15`);
  `fatturazione` §importo: «default 2 / HALF_UP» non è un ripiego, valgono le regole dell'articolo, poi i parametri
  dell'azienda per l'utility, e senza nessuno dei due la riga si rifiuta con `E_CONFIG_MANCANTE` (la pagina di
  `fn_arrotonda_importo` era giusta). Fuori area, corretta dalla sessione che coordina: `architettura-multi-face-auth`,
  il trigger del canale è in fase `a03`, non `a10` (riscontrato sul catalogo).
* **Il rapporto smentito:** `trgfn_note_validate_generic` è montata su nove partizioni, non otto (mancava `note_resi`);
  `fn_get_search_detail` era falsa in tre punti; `fn_get_record_id_as_of` restituisce l'id della versione, non della
  riga; `trgfn_storico_generic` e `trgfn_prevent_modification_generic` erano indietro. G-7 … G-10 confermati sul corpo.
* **Domande nuove per Tid** (verificate sul catalogo dall'agente):
  1. `fn_log_error_only` compone la frase coi valori e poi la scarta: nel registro restano solo il codice e il contesto.
     Il registro deve conservare la frase o i valori?
  2. Il permesso di esecuzione a PUBLIC è la regola di tutto lo schema: il dubbio resta solo per le funzioni DEFINER di
     `postgres` (`fn_log_error_only`).
  3. G-8 si allarga: togliere l'esecuzione a `zeroerp_app` su `trgfn_seed_primo_impianto` e aggiungere il controllo del
     proprietario come nello storico? Lo stesso dubbio vale per gli altri trigger DEFINER eseguibili dall'app (non
     censiti); e `trgfn_padri_esistenti` (INVOKER) è eseguibile dall'app: voluto?
  4. G-31: la copia del giorno operativo dentro `vendite.fn_sync_contabili_fondo_fattura` si allinea nel giro 1, o
     aspetta un presidio che cerchi le copie?
  5. G-10: `fn_get_vie_discendenti` non resiste a un ciclo nelle trasformazioni, ed è morta: si ritira invece di
     correggerla?
* **COMMENT indietro:** l'elenco nel resoconto dell'area (per il giro dei metadati).

### 8.10 `sorgente-polimorfa`, completata dopo il commit del giro della mail (2026-12-20)

`fn_sorgente_provenienza` entra nel «Vedi anche», nella tabella del §4 (la domanda «che cosa scrivo, se il tipo lo
conosco per codice?») e nel passo 2 del §7. La terna che restituisce (tipo, `sorgente_id`, `sorgente_uid`) è
riscontrata sul catalogo. La grammatica della segment key resta solo nella pagina di `fn_segment_key`: nessuna guida la
descrive, e la si scrive nella guida delle commesse o in questa quando serve a un lettore.

### Nota sul giro 0 — la doc auto-generata (2026-12-20)

Nelle schede auto-generate di `script/funzioni` ci sono 32 modifiche non committate, fatte dagli agenti del giro 0
contro le loro istruzioni. Sono tutte e sole la riga `{% include-markdown "it/dbzero/script/manual/<nome>.md" %}` in
testa alla scheda di una pagina `manual/` nuova, la stessa riga che scrive il generatore (`scripts/gen_db_docs.py`,
riga 58). Le lascio: la rigenerazione di fine giro le riproduce identiche, e intanto la pagina nuova si vede. Nessun'altra
riga della doc auto-generata è cambiata (riscontrato sul diff).

## 9. I COMMENT rimasti indietro, per il giro dei metadati

Raccolti dai resoconti degli agenti del giro 0 (2026-12-20), che stavano in una cartella temporanea; il testo è il loro.
Ogni voce si riscontra sul COMMENT vivo prima di correggerlo.

### Area A1

* COMMENT stantio per il giro metadati: `fn_get_permessi_ereditati_azioni` nomina chiamanti che non la chiamano più.

### Area A2

* 3 oggetti senza pagina (dettagli interni, basta il COMMENT): `fn_check_ponte_django_presente`,
* `fn_imposta_deve_cambiare_password` (parte 1): pagina e COMMENT dicevano che l'invito dell'operatore accende il
* COMMENT per il giro dei metadati: elencati nelle parti (fn_current_identita_context falso, fn_stato_veste,
* `fn_login_freno_passo` — stantia (A2-14): diceva solo le due coppie del login; ora anche il freno di `anagrafiche.fn_registra_iscrizione` (verificato su chiamanti e COMMENT), e il parametro di soglia/durata detto come argomento del chiamante.
* `fn_login_parametri` — solo forma; aggiunti «default nudo, niente override» (dal COMMENT e dal corpo) e il rimando alla gemella `fn_iscrizione_parametri`.
* `fn_iscrizione_parametri` — dettaglio interno (gemella di `fn_login_parametri`, un solo chiamante `anagrafiche.fn_registra_iscrizione`): basta il COMMENT, che è corretto. La nominano le pagine di `fn_login_parametri` e la nota `_iscrizione.md`.
* Aggiunta (DOC-STANTIA, non nel rapporto): pagina di `fn_imposta_deve_cambiare_password` e COMMENT («La chiamano invito operatore…») descrivono un chiamante che accende l'obbligo: oggi nessuno lo accende. Il COMMENT va corretto nel giro dei metadati. Da far guardare: se un'accensione dell'obbligo è prevista dal modello (invito operatore), oggi manca.
* Aggiunta: `fn_credenziale_ha_vesti` INVOKER sotto RLS non era detto nella pagina (il COMMENT lo dice).
* `fn_totp_registra_uso` — mancava `E_TOTP_DEVICE_ASSENTE`; aggiunto che rende monouso anche la sfida del login in due passi (dal COMMENT).
diversi). Nota per il giro dei metadati: i COMMENT di 9 su 11 portano ancora «Brief: …» e sigle D-T*, R-DB-A6 (A2-12).
**Senza pagina (dettagli interni, basta il COMMENT)**
* `fn_denominazione_della_credenziale` — letta dal backend (`auth_repository.py:337`); la terza variante di «quale veste» (A2-9) resta nel COMMENT.
* COMMENT stantio (per il giro dei metadati): `fn_guard_utente_stesso` elenca «disabilitare» fra i verbi che lo usano, ma `fn_totp_disabilita_device` non lo chiama (ha un controllo suo con super admin/migratore); la riga «Uso» del corpo legge la GUC a mano (A2-16, confermato).
* `fn_current_identita_context`: il COMMENT («§4.7 WIP», «se UNO è NULL le policy fn_scope_* falliscono») resta falso: per il giro metadati.
  UPDATE non toccano niente, contro ciò che dice il COMMENT); la sessione del migratore non può riattivare mentre
  Non nomina più `fn_get_operatore_detail` come lettore (falso, A2-5; il COMMENT resta da correggere nel giro dei
* COMMENT da correggere nel giro dei metadati: `fn_stato_veste` (lettore `fn_get_operatore_detail` falso),

### Area B

Tutti e 12 tranne `via_magazzino`: marca «⭐ rev 2026-10-18 (2026xxxx-NN, D-3b-2 …)» in testa; deleghe false
(commessa/fattura/listino → via_sr; evento_asset → via_asset; inventario/movimento/rettifica/trasferimento → via_magazzino);
la frase «via_efba: …» copiata nelle 6 di magazzino; `via_efba` cita `fn_check_ba_visible_for_emittenti` che non usa.
I corpi portano ancora nell'intestazione la marca «⭐ Rev 2026-10-18 (id, D-3b-2)».

Adattatori `via_*` (sopra); per le funzioni del perimetro:

* `fn_check_user_emittente_scope`: commento del corpo «la usano gli adapter RLS» e marche rev/brief.
* `fn_check_ba_visible_for_emittenti`: «Usata da fn_search_soggetti_universale, fn_get_search_detail e dalla policy
  via_efba» (falso), rev/brief/changeSet.
* `fn_scope_ef_whitelist`: «entry-point policy… Adapter SR/via_fattura in changeSet -06/-07».
* `fn_scope_ef_perimetro`, `fn_scope_fornitore_ownership`, `fn_get_emittenti_scope_pk_ids`: marche rev/changeSet nei
  corpi e nei COMMENT.
* Seed `config.scope_policy`, riga `EF_WHITELIST`: «whitelist vuota = accesso globale» è falso (si ritira col
  registro, Q-S-1).

* `fn_scope_identita_processo` — **falso**: «La usa la policy rls_email_outbox_ambito, in USING e in WITH CHECK».
  L'outbox passa `false` al posto della risposta; la usano la policy di `email_log`, quella di `coda_lavori` e
  `fn_scope_email_ambito`. Nel corpo resta un commento «Rev 2026-10-07».
* `fn_scope_note_ef_perimetro` — due «Rev …» con changeSet, brief e lotto in coda.
* `fn_scope_sr_perimetro`, `fn_scope_email_ambito_perimetro` — «Rev … (changeSet, brief)» in coda.
* `fn_scope_note_magazzino_ef_perimetro` — corpo: «Presidio: P-12 di …» (sigla).

In più: Elenchi nelle tre parti. In più dalla parte 4: `trgfn_guard_emittente_scope` (COMMENT «24+ tabelle», «rev 04-09»,
«Lotto 2», e intestazione del corpo con sei modi: B-17); seed `config.scope_policy` riga `EF_WHITELIST` («whitelist
vuota = accesso globale», falso).

### Area C1

dettagli interni (`fn_doc_indirizzi_sede`, con COMMENT falso C1-9 confermato; `fn_doc_lock_condizione_vale`).
* `fn_doc_indirizzi_sede` — mappa interna degli indirizzi. ⚠️ Il COMMENT è falso (C1-9 confermato): promette «l'ambito di config.tipi_indirizzi_allowed» (colonna ritirata, `RETURNS TABLE` ne ha tre) e codici vecchi (`DDT, ORDINE, … OFFERTA`). Da correggere nel giro dei COMMENT prima di un'eventuale pagina.
* `fn_doc_lock_condizione_vale` — dettaglio del blocco fuori bozza (le note da stampare); COMMENT corretto. La pagina di `fn_doc_lock_regola` ne linka la scheda.
* C1-5 confermato (PARALLEL SAFE). C1-8 confermato (COMMENT con codici vecchi e chiamanti inesistenti: resta da correggere nel COMMENT, non toccato).
* `vw_stati_doc_ddt_merce_partita` — cornice; tolta la tabella per codice di stato, il «come si usa» con SQL, id di changeSet e brief; lettori per categoria (c'è anche `script.fn_magazzino_documenti_aperti`, che il COMMENT non nomina); gemella detta come fatto.
* `vw_stati_doc_ddt_merce_partita`: oltre ai 3 lettori del COMMENT la legge anche `script.fn_magazzino_documenti_aperti` (prosrc, chiamata vera).
* `trgfn_doc_guard_listino_documento`: il COMMENT dice argomento «CONTRATTO | OFFERTA», il montaggio passa `OFFERTA_COMMERCIALE` (COMMENT stantio, si corregge col giro dei COMMENT).

### Area C2

Debito FE falso (contratto_sovrapposto, indirizzi_documento_cliente, registro_serie_ammessa, corpi di
fatture_con_rettifiche e plafond); codici di documento vecchi (indirizzi_documento_cliente, get_cliente_testata,
listino_cambiabile); C2-3/C2-5 nei COMMENT e nei corpi; registro_forma_modificabile «tre colonne»;
fatture_con_rettifiche «quattro figlie NO ACTION» (sono sette; quattro rettificano); serie_ammessa nomina la maschera
come consumatore; listino_documento non nomina `anagrafiche.trgfn_categorie_clienti_listini_guard_listino`;
storia_datata_chiusura nomina `trgfn_uom_guard_storia`, che non la chiama; brief nei COMMENT di
`trgfn_guard_date_validita`, `fn_resolve_indirizzo_documento`, `fn_check_versione_listino_clonabile`.

### Area D

* `trgfn_doc_righe_guard_data_consegna`, `trgfn_doc_testata_guard_data_consegna_righe`: «TG_ARGV[0] = documento
  (ORDINE, PREVENTIVO)» — il montaggio passa `ORDINE_VENDITA`; data «(2026-10-13, collaudo …)» nel COMMENT.
* `fn_scrivi_riga_da_jsonb`: date, «rev», id di changeSet `20260912-38` e nome di brief nel COMMENT (già in D-27).
* `fn_riga_sezione_documento`: l'elenco dei lettori tace `vendite.vw_resi_righe_dettaglio` (minore).
* `fn_check_ddt_riga_correggi_qta_evasa`: brief e changeSet nel commento del corpo (non nel COMMENT).

### Area EH

`fn_get_testata_id_di_riga` (codici corti, brief, id), `fn_get_conto_bancario_predefinito` («cascata 7 livelli»),
`fn_sorgente_chiave_uuid` (tabelle testuali), `fn_bersaglio_di_riga` (due chiamanti), `fn_conti_soggetto_ruolo_azienda`
(EH-22), `fn_check_contabile_validabile` (FE-6, D14, brief), `fn_check_annullo_movimento_titolo_iva` (storia del
rinomino, brief), `fn_check_accredito_annullabile`, `fn_check_scadenza_di_fattura`, `fn_check_utility_istanza_coerenza`,
`fn_fonte_porta_quantita`, `fn_segment_key_riga`, `fn_segment_key_sorgente`, `vw_lotto_documento_righe` (misura datata).

### Area F

* Con brief, rev o sigle:
  * `fn_cliente_dal_billing_account` (brief);
  * `fn_disdetta_cliente` (rev, brief, C-5; «I trigger aggiornano periodo, PDP», ma il PDP non lo aggiorna nessuno);
  * `fn_get_ba_id_da_coppia` (rev, id, brief);
  * `fn_get_indirizzi_by_soggetto` (rev con id);
  * `fn_indirizzi_obbligatori_mancanti` (solo storia, non dice che cosa fa);
  * `fn_snapshot_indirizzo` e `fn_snapshot_indirizzo_soggetto`;
  * `fn_search_soggetti_universale` (rev, brief, D-n).
* Con fatti sbagliati o mancanti:
  * `fn_search_stradario_generale` («PARALLEL SAFE»);
  * `fn_check_codice_fiscale_coerente` (il verbo dell'iscrizione);
  * `fn_norm_via` (vuoto);
  * `fn_valida_partita_iva` (minimo).
* Commenti nei corpi:
  * `fn_disdetta_cliente`: `trgfn_clienti_sync_stato_pdp` inesistente, brief;
  * `trgfn_default_emittente_fiscale`: brief, «giro 0.3»;
  * `fn_get_soggetto_dati_by_ruolo`: viste che non usa;
  * `fn_resolve_codice_postale`: «usato da Frontend»;
  * `fn_get_stradario`: id di changeSet;
  * `fn_get_indirizzo` e `_by_soggetto`: «rev 20260923-49»;
  * `fn_validate_cf_piva_it`: «S43-3», brief, «lunghezza verificata altrove» non riscontrato;
  * `fn_check_indirizzo_duplicato`;
  * `fn_subentro_cliente`: variabili commentate, «stato PDP».

### Area G

* Falsi:
  * `fn_raise_primo_motivo_se_presente`: «tace se non è un array» (fallisce con 22023);
  * `fn_canale_log_stringa`: l'eccezione `fn_audit_log_once` non c'è più;
  * `fn_get_parameter_di_sessione`: «primo lettore `fn_stato_proposto_id`»;
  * `fn_prima_chiave_estranea`: «la usano i verbi di creazione» (passano da `fn_guard_campi_ammessi`), più brief e sigle.
* Vuoti o generici: `fn_get_vie_discendenti`, `fn_norm_testo` (vuoti); `fn_generate_codice` (non dice il codice d'errore
  né la troncatura); `uuid_nil`; `fn_log`, `log` (non dicono che non hanno chiamanti).
* Con brief, id, date, fotografie: `fn_ambiente_dichiarato`, `fn_codice_normalizzato`, `fn_data_operativa`,
  `fn_fuso_operativo`, `fn_giorno_operativo`, `fn_inizio_giorno_operativo`, `fn_get_messaggio`, `fn_get_record_id_as_of`,
  `fn_log_and_raise_error`, `fn_pgtap_registro_fattura` («44 file pgTAP», id, due brief), `fn_pgtap_set_contesto_operatore`
  e `fn_pgtap_emittente_sr_operatore` (brief), `fn_raise_primo_motivo_se_presente`, `fn_sqlstate_di_ambiente`,
  `fn_valore_parametro_non_conforme`, `fn_intero_positivo_da_testo`, `fn_get_search_detail` (R-4, R-5, R-6, Q-2),
  `vw_audit_sources`, `fn_get_parameter_full`.
* Commenti nei corpi: `fn_pgtap_set_contesto_operatore` («misurata è peggio: 99 file rossi contro 88», «175 test»);
  `fn_get_snapshot_as_of`/`fn_get_record_id_as_of` (rev con id); `fn_fuso_operativo` (cascata con «sessione», id);
  `fn_get_search_detail` (R-n, Q-n); `fn_log_error_only` (brief); `trgfn_config_sistema_codici_sync_gen_codice` (i tre
  `DROP` cablati, che il COMMENT tace).

## Spostato dal documento vivo il 2026-12-22

Spostato da Tid il 2026-12-22, prima del giro delle check (C2-8, C2-9, C2-11), senza riscrivere il contenuto. I
titoli portano il numero del paragrafo del documento vivo da cui vengono: i changeSet, i pgTAP e le pagine che
citano «§4.2» o «§8.1» del brief trovano qui il testo. I rimandi dentro i pezzi sono al documento vivo.

### 0. Il piano a spunta com'era al 2026-12-22

* [x] **Fasi 1-3** — censimento, decisioni Q-S-1 … Q-S-5, Q-S-7 … Q-S-10, Q-S-12 ed EH-12, giro 0 della
  documentazione su tutte le aree, doc auto-generata rigenerata (2026-12-20, [storia](../work-done/2026/brief-db-revisione-script-storia.md))
* [x] **Analisi critica del piano** — i buchi fra censimento e giri, le decisioni nascoste nel giro 1, le ricadute BE
  mancanti, i censimenti per Q-S-15 e Q-S-18 (2026-12-20, §9, §4.6, §5.1)
* **Fase 2-bis — Le decisioni aperte** (§5)
  * [x] Q-S-6 e Q-S-11: accolte (Tid, 2026-12-20, notte)
  * [x] Q-S-13, Q-S-16, Q-S-17, Q-S-19, Q-S-20, nate dal giro 0: accolte (Tid, 2026-12-20, notte)
  * [x] Q-S-14, Q-S-15, Q-S-18, nate dal giro 0, e Q-S-21, Q-S-22, nate dall'analisi critica: accolte (Tid,
    2026-12-20, sera)
* **Fase 4 — Giro 1, i difetti verificati** (§4.2), in due lotti, un via per lotto
  * [x] 1a, senza decisione: [x] scritto, [x] provato sullo scratch (2026-12-20, D-3 escluso), [x] applicato da Tid,
    [x] pgTAP col runner, [x] doc rigenerata (2026-12-20, notte); D-3: [x] scritto, [x] provato sullo scratch
    (2026-12-21), [x] applicato da Tid, [x] pgTAP col runner, [x] doc rigenerata (2026-12-21)
  * [x] 1b, con la decisione già presa e gli orfani: [x] scritto, [x] provato sullo scratch, [x] pagine e guide,
    [x] applicato da Tid, [x] pgTAP col runner, [x] verifica critica, [x] doc rigenerata (2026-12-21)
* **Fase 5 — I giri con decisione** (§4.3, §4.4, §4.5), uno per tema, l'ordine di Tid
  * [x] Ritiro dei morti che non dipendono da niente (§4.3, primo elenco): [x] scritto, [x] provato sullo scratch,
    [x] pgTAP, pagine e guide (2026-12-21), [x] applicato da Tid, [x] pgTAP col runner, [x] doc rigenerata (2026-12-21)
  * [ ] Q-S-1: il BB del perimetro, i 13 adattatori vivi, il registro (dopo la richiesta al BE, §7)
  * [x] Il guard del prezzo in attesa sui componenti, D-21 con D-1 e D-7, e il guard di Q-S-14 sulla cancellazione del
    componente obbligatorio, che sta sulle stesse tabelle: [x] censito chi scrive, [x] scritto, [x] provato sullo
    scratch, [x] pagine e guide, [x] verifica critica, [x] applicato da Tid, [x] pgTAP col runner, [x] doc rigenerata
    (2026-12-21)
  * [ ] Le tre proposte del §8.1 accolte da Tid (2026-12-21), dalla più grave:
    * [x] Il numero del documento che finisce le cifre, e le cifre in aumento: [x] scritto, [x] provato sullo scratch,
      [x] pagine e guida, [x] verifica critica (2026-12-21), [x] applicato da Tid, [x] pgTAP col runner, [x] doc
      rigenerata (2026-12-22)
    * [x] Il super admin su un oggetto fuori catalogo: [x] censito chi chiama, [x] scritto, [x] provato sullo scratch,
      [x] pagine e guida (2026-12-22), [x] verifica critica, [x] applicato da Tid (2026-12-22; il corpo vivo è identico
      al file), [x] pgTAP col runner, [x] doc rigenerata (2026-12-22)
    * [x] L'errore di parametro nella madre dell'annullo del titolo IVA, poi esteso alla check (Tid, 2026-12-22):
      [x] censito chi chiama e chi legge, [x] scritto, [x] provato sullo scratch, [x] pagine e baseline B-7
      (2026-12-22), [x] verifica critica, [x] applicato da Tid, [x] pgTAP col runner, [x] doc rigenerata (2026-12-22)
  * [ ] Q-S-18: l'esecuzione delle trigger function DEFINER tolta all'app, nei nove schemi, dal loop dei grant
  * [ ] Le altre sedi uniche del §3.3
    * [ ] Le copie nelle check dei documenti, C2-8, C2-9, C2-11 (§4.4): [x] censito, [x] piano (2026-12-22),
      [ ] range da Tid, [ ] scritto, [ ] provato sullo scratch, [ ] pagine e guida, [ ] verifica critica,
      [ ] applicato da Tid, [ ] pgTAP col runner, [ ] doc rigenerata
    * [ ] C2-10, i motivi rietichettati, con un BB nuovo
  * [ ] La misura di Q-S-2 (il costo della veste di sessione nelle policy) e l'allineamento delle 7 funzioni
  * [ ] Q-S-11, le righe e i kit: D-6, D-2, D-4, D-5, ognuno col pgTAP che costruisce il caso; la guida
    `distinta-dei-kit` §5 resta com'è, è il codice che la raggiunge
  * [ ] Q-S-6, la catena unica dell'indirizzo, dopo la rilettura della storia; la guida `gestione-degli-indirizzi`
    nello stesso giro
  * [ ] Q-S-17, il registro degli errori conserva i valori
  * [x] Q-S-23, l'area spenta nega l'accesso a tutti, super admin compreso (§4.5): [x] scritto, [x] provato sullo scratch,
    [x] pagine e guida, [x] applicato da Tid, [x] pgTAP col runner, [x] doc rigenerata (2026-12-21)
  * [ ] Q-S-13, l'accensione del cambio password obbligato: richiesta al BE (§7)
* **Fase 6 — Il giro dei metadati** (§3.5), dopo i ritiri della fase 5
  * [ ] COMMENT al presente (l'elenco raccolto nel giro 0 è nella storia, §9), tolti gli oggetti che i giri 1 … 5
    hanno ricreato o ritirato
  * [ ] `script` nel presidio `dbops/test-comment-al-presente-v1`, per ultimo: prima sarebbe rosso
  * [ ] Le guide con nomi di brief o fotografie datate segnalate dal giro 0 (§8.2)
* **Fase 7 — Chiusura**
  * [ ] Suite pgTAP intera, archiviazione in `work-done/`
  * [ ] Il debito che resta va in un brief nuovo «aperto, non iniziato» (Q-S-4, le capability di vendita, è già uno),
    con un rimando breve nel registro

### «Chi riparte» com'era al 2026-12-22: il racconto dei giri chiusi

*Prima, 2026-12-22:* l'annullo del titolo IVA chiamato male ha il suo codice di invocazione: Tid ha rivisto Q-S-21,
perché `E_PARAMETRO_INVALIDO` contraddice la guida degli errori. `20261222-07` (la check) e `-08` (la madre) scritti,
provati sullo scratch (pgTAP rosso senza, verde con), verificati, applicati (dbdev e scratch), pgTAP verde col runner,
doc auto-generata rigenerata; pagine `manual/` e baseline B-7 aggiornate, committato (§8.1).
*Prima, 2026-12-22:* il super admin su un oggetto la cui area non è a catalogo ha BLOCCATO come tutti: `20261221-43`
scritto, provato sullo scratch, verificato, applicato (dbdev e scratch), pgTAP verde col runner, doc auto-generata
rigenerata; pagine e guida aggiornate, committato (§8.1).
*Prima, 2026-12-22:* il numero del documento che finisce le cifre si ferma, e le cifre di un registro che ha già
numerato si possono aumentare (riga 5-ter): `20261221-40` … `-42` verificati, applicati, pgTAP verdi col runner, doc
auto-generata rigenerata, committati.
*Prima, 2026-12-21:* Tid ha accolto le tre proposte del §8.1, nell'ordine dalla più grave. D-21 con D-1, D-7 e Q-S-14
(riga 5-bis) è chiuso: `20261221-35` … `-39` verificati da un'altra sessione, applicati, pgTAP verdi col runner, doc
auto-generata rigenerata, committati (`d97340618`). D-3 e il ritiro dei morti senza dipendenze (righe 2-bis e 4) sono chiusi: `20261221-28` … `-34`
applicati, pgTAP verdi col runner, doc auto-generata rigenerata, committati.
*Prima, 2026-12-21:* ripartiva la sessione DB con D-3. La metà BE/FE del giro 1b e le chiavi di D-3 sono committate (`07e77d46b`, riga 3-bis, §7) e sono nel branch DB. L'area spenta (Q-S-23, riga 3-ter) è applicata e committata (2026-12-21).
Il giro 1b è applicato (2026-12-21): 21 changeSet, `20261221-01` … `-21`, e due righe di catalogo per
`E_CODICE_CIFRE_ESAURITE`; pgTAP verdi col runner, `/verifica-db` fatta, doc auto-generata rigenerata, committato.
Le domande per Tid nate dal giro sono nel §8.1. L'esito voce per voce è nel
§4.2. Il test del backend che era rosso in CI è ritirato con la copia che presidiava (riga 3-bis, §7).
*Prima, 2026-12-20 notte:* ripartiva la sessione DB, col giro 1b al via di Tid. Il giro 1a è applicato, coi pgTAP verdi col runner, la doc
auto-generata rigenerata e committato (2026-12-20 notte, riga 2). *Prima, 2026-12-20:* ripartiva Tid, con l'apply del giro 1a. Il giro 1a era scritto e provato sullo scratch
(2026-12-20): 14 changeSet, `20261220-01` … `-14`, e due righe di catalogo per `E_JOB_RUN_NON_TROVATA`; l'esito voce per
voce è nel §4.2. D-3 resta fuori: aspetta il FE (§7). Le decisioni del §5 sono tutte prese (2026-12-20): non resta nessuna domanda
aperta, salvo la sede della veste di sessione (Q-S-2), che per decisione aspetta la misura del costo nelle policy
(fase 5). Il giro 0, la documentazione, è chiuso su tutte e nove le aree e committato, con la doc auto-generata
rigenerata (2026-12-20): il suo racconto, area per area, sta nell'archivio
[brief-db-revisione-script-storia](../work-done/2026/brief-db-revisione-script-storia.md). Il piano dei giri è stato
rivisto lo stesso giorno (§9): ogni scoperta verificata ha un giro (§4.6). Le correzioni al brief sono committate col giro 1a.

### «Chi riparte» com'era al 2026-12-22: le righe chiuse

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ Tid | Tutte le decisioni del §5, Q-S-1 … Q-S-22 (2026-12-20) | §5 | — |
| 2 | ✅ Tid | Giro 1a: applicato `20261220-01` … `-14`, pgTAP del §4.2 verdi col runner, doc auto-generata rigenerata, commit (2026-12-20 notte). Il rosso di `test-fn-get-uo-id-for-user` col runner app (caso 6, `UPDATE` diretto di `identita_digitali`, che l'app non ha) è corretto dalla `/verifica-db` del reseller: la veste si invecchia con `dbops.fn_pgtap_imposta_veste`, 7/7 | §4.2, fase 4 | — |
| 2-bis | ✅ Tid | D-3, i `reason_key` di due check: applicato `20261221-28` e `-29`, pgTAP verdi col runner, doc auto-generata rigenerata, commit (2026-12-21) | §4.2, §4.3, fase 4 | — |
| 3 | ✅ Tid | Giro 1b: applicato `20261221-01` … `-21`, pgTAP del §4.2 verdi col runner, `/verifica-db` fatta, doc auto-generata rigenerata, commit (2026-12-21) | §4.2, fase 4 | — |
| 3-bis | ✅ team BE/FE | La richiesta del giro 1b (`vuole_identita` chiesta al DB e la copia ritirata, le policy rigenerate, il ripiego di `E_CODICE_CIFRE_ESAURITE`, i due testi), le chiavi di D-3 e le due segnalazioni dell'area C2; in più, il ritiro della scorciatoia del super admin (`07e77d46b`, 2026-12-21) | §7 | — |
| 3-ter | ✅ Tid | Q-S-23, l'area spenta: applicato `20261221-22`, `-23`, `-24`, `script/test-permessi-tetto-area-v1.sql` verde col runner, doc auto-generata rigenerata, commit (2026-12-21) | §4.5, fase 5 | — |
| 4 | ✅ Tid | Il ritiro dei morti che non dipendono da niente: applicato `20261221-30` … `-34`, pgTAP verdi col runner, doc auto-generata rigenerata, commit (2026-12-21) | §4.3, fase 5 | — |
| 5-bis | ✅ Tid | D-21 con D-1, D-7 e Q-S-14: `20261221-35` … `-39` e tre righe di catalogo, scritti, verificati, applicati, pgTAP verdi col runner, doc rigenerata, commit `d97340618` (2026-12-21) | §4.4, fase 5 | — |
| 5-ter | ✅ Tid | Il numero del documento che finisce le cifre si ferma, e le cifre si aumentano: `20261221-40` … `-42`, due righe di catalogo nuove e un messaggio riscritto, scritti, verificati, applicati, pgTAP verdi col runner, doc rigenerata, commit (2026-12-22) | §8.1, fase 5 | — |
| 5-quinquies | ✅ Tid | Il super admin su un oggetto fuori catalogo: `20261221-43` applicato, `script/test-permessi-tetto-area-v1.sql` verde col runner, doc auto-generata rigenerata, commit (2026-12-22) | §8.1, fase 5 | — |
| 5-sexies | ✅ Tid | Il codice di invocazione dell'annullo: `20261222-07`, `-08` e le due righe di catalogo applicati, `anagrafiche/test-stiva-movimenti-annullo-v1.sql` verde col runner, doc auto-generata rigenerata, commit (2026-12-22) | §8.1, fase 5 | — |

### Testata: le guide verificate dei giri chiusi (giro 1a … codice di invocazione dell'annullo)

Giro 1a (2026-12-20): sui changeSet `20261220-01` … `-14` lo script dà 46 guide e 8 note di
> dominio, quasi tutte per i nomi che i corpi interi citano. Le guide che descrivono le funzioni cambiate:
> `analisi-tracciamento-processi-e-job` **indietro** su `fn_job_run_end` (l'id inesistente), aggiornata nello stesso
> giro; `contratto-guc-app` §7.2 (`fn_get_uo_id_for_user` riceve l'utente come parametro), `architettura-permessi`
> §7.2, `emittenti-fiscali`, `fatturazione`, `gestione-commesse`, `gestione-ddt`, `gestione-ordini` (i due guard
> d'azienda: ne citano la regola, non gli argomenti) e `configurazione-e-gestione-parametri` (il codice inesistente è un
> errore) **coerenti**; `gestione-mail` §«La mail di un documento stampato» (la bozza è personale se chi la crea non ha
> un reparto: lo è anche col rapporto chiuso) **coerente**, aggiunta dalla verifica del 2026-12-20. Nessuna
> contraddetta. `script.fn_like_letterale`, nuovo, ha la sua pagina `manual/`: è un
> dettaglio interno delle ricerche, non un concetto di dominio che chieda una guida.
> Giro 1b (2026-12-21): sui changeSet `20261221-01` … `-21` lo script dà 39 guide e 18 note, in gran parte per i nomi
> che i corpi interi citano. **Indietro**, aggiornate nello stesso giro: `architettura-permessi-e-autorizzazioni` (il
> super admin e il catalogo), `emittenti-fiscali` (il banner e la vista), `storicizzazione-tabelle` (`origine_schema`),
> `processi-automatici-classe-e-identita` (la regola unica del tesserino), `automazione-db` §7 e
> `numerazione-documenti-e-codici` §2.1 (le cifre, un generatore per tabella), la nota `_guard-di-ruolo` (i valori nella
> frase). **Coerenti**, rilette sui punti che nominano gli oggetti cambiati: `risorse-umane-e-accessi`,
> `soggetti-e-ruoli-anagrafici`, `contratto-guc-app`, `modello-documento-di-vendita`, `generazione-cliente`,
> `audit-e-tracciabilita`. Le altre citano solo tabelle o funzioni che i corpi leggono e che non cambiano. Nessuna
> contraddetta.
> D-3 e ritiri (2026-12-21): sugli oggetti toccati lo script dà 36 guide e 2 note, quasi tutte per le tabelle delle policy.
> **Indietro**, aggiornate nello stesso giro perché nominavano oggetti ritirati: `Messaggi-di-Errore-e-Generazione-Log`,
> `gestione-degli-indirizzi`, `gestione-magazzino`, `storicizzazione-tabelle`, e `linee-guida-sql` §5. **Coerenti**:
> `contratto-guc-app` e le linee guida §10.3 parlano degli adattatori come famiglia, e tredici restano;
> `riclassificazione-vie` descrive la fusione delle vie, non la risalita ritirata. Le altre nominano oggetti che non cambiano. Nessuna
> contraddetta.
> Il super admin su un oggetto fuori catalogo (2026-12-22): sugli oggetti della catena degli oggetti lo script dà una
> guida e una nota. `architettura-permessi-e-autorizzazioni` **coerente** in §3 (il super admin passa su ciò che il
> catalogo ha, e con l'area si chiudono i suoi oggetti: era il codice a non raggiungerla) e **indietro** in §6.1 e §7.3,
> dove il catalogo non precedeva il super admin: aggiornata nello stesso giro. La nota `anagrafiche/_identificativo-fiscale`
> **coerente**: nomina il resolver dei soggetti, che ha un'area a catalogo. Orfana
> `fn_get_user_object_permissions_map`: è un dettaglio interno della mappa di `/me/`, non un concetto di dominio.
> Nessuna contraddetta.
> D-21 (2026-12-21): sugli oggetti toccati lo script dà 7 guide e nessuna nota. **Indietro**, aggiornate nello stesso
> giro: `gestione-listini` §6.1 (il guard unico), `gestione-preventivi` (quando parla `E_DOC_COMPONENTE_OBBLIGATORIO`) e
> `distinta-dei-kit`, che lo script non trovava: non diceva che un obbligatorio non si toglie dal documento. **Coerenti**:
> `righe-del-documento` (una riga in attesa si sposta e non si modifica), `gestione-contratti`,
> `gestione-offerte-commerciali`, `gestione-ordini`, `gestione-ddt`. Nessuna contraddetta.
> Il codice di invocazione dell'annullo (2026-12-22): sulla madre e sulla check lo script dà una guida di dominio,
> `iva-risolutore-di-riga`, **coerente**: parla dell'annullo come contro-movimento e non nomina i codici. La guida che
> conta, `Messaggi-di-Errore-e-Generazione-Log`, lo script la dà per `fn_log_and_raise_error`, insieme alle altre che
> nominano i building block chiamati: letta, la decisione accolta il 2026-12-20 la **contraddiceva** (§«E nella seconda
> riga NON si riusa `E_PARAMETRO_INVALIDO`»), e Tid l'ha rivista. Dopo il giro è coerente. **Coerente**
> `pgtap-come-si-scrive-un-test`: i casi nuovi leggono il codice con `dbops.fn_pgtap_codice_errore`. **Coerente** anche
> la pagina `manual/` del registro (`soggetti_titoli_iva_movimenti`): `E_TITOLO_IVA_ANNULLO_INCOERENTE` resta il codice
> della riga incoerente. Le altre guide dello script nominano solo building block trasversali
> (`fn_log_and_raise_error`, `fn_data_operativa`, `user_emittenti_fiscali`), che il giro non tocca.
> Baseline B-7, le sole tre righe del giro, misurate sullo scratch: `E_PARAMETRO_INVALIDO` 271 → 276 (277 prima del
> giro: i +6 sono di giri già applicati, il giro ne toglie uno); `E_TITOLO_IVA_ANNULLO_INCOERENTE` esce dallo scatto
> (resta nel solo guard del registro, senza famiglia nota); `E_TITOLO_IVA_ANNULLO_NON_INVOCABILE` nasce con
> `PARAMETRO`, 3 punti.

### 3.3 Duplicati e candidati building block: le righe chiuse al 2026-12-22

| Id | La regola | Dove sta | Proposta |
| --- | --- | --- | --- |
| D-21 | il prezzo in attesa blocca il componente | `script.trgfn_componenti_guard_pending` (contratti, eccezioni d'offerta) e tre copie in `vendite` (preventivi, ordini, DDT) | una sede, sul modello a allowlist di `trgfn_righe_guard_pending` |
| A2-1 | gli operatori senza azienda | `fn_get_setup_status` e `dbops.vw_operatori_senza_emittente` | Q-S-3 |
| EH-12 | il preambolo della «parte del documento» | `fn_get_sorgente_emittente_sr_id` e le due funzioni nuove del giro della mail | chiuso nel giro della mail (storia §4.1) |
| G | il giorno operativo | `vendite.fn_sync_contabili_fondo_fattura` ricopia `fn_giorno_operativo` | il BB esistente (chiuso nel giro 1a) |

### 3.6 Le guide: la riga chiusa nel giro 1b

| Guida | Che cosa | Decisione |
| --- | --- | --- |
| `emittenti-fiscali` | il banner di setup; che cosa fa la riga di un super admin (B-3) | Q-S-3 |

### 3.1 Il codice contro la doc: i difetti più gravi

Tutti nell'allegato, con la citazione. Qui quelli che cambiano un comportamento visibile o una garanzia.

| Id | Oggetto | Il fatto | Stato |
| --- | --- | --- | --- |
| F-1 | `fn_search_stradario`, `fn_search_stradario_generale` | il termine si confronta grezzo con `indirizzo_normalizzato`: una via con apostrofo o accento non si trova | verificato ([storia §3.7](../work-done/2026/brief-db-revisione-script-storia.md)) |
| A1-1 | `fn_get_uo_id_for_user` | la veste si giudica da `attivo`, non da `fn_veste_utilizzabile`: una veste scaduta dà ancora il reparto, che entra nelle policy di `email_outbox` ed `email_log` | verificato ([storia §3.7](../work-done/2026/brief-db-revisione-script-storia.md)) |
| A1-2 | `fn_check_azione_processo` | per il super admin, `true` anche su un codename fuori catalogo; la doc dice «negata» | verificato dall'agente |
| A2-1 | `fn_get_setup_status` | conta i super admin globali fra gli operatori «non assegnati»; il presidio gemello li esclude | verificato dall'agente |
| A2-2 | `fn_riattiva_utente_tecnico` | non ricontrolla che il processo sia eleggibile; senza veste o legame risponde successo senza fare niente | verificato dall'agente |
| B-1 | `trgfn_guard_emittente_scope` | con una colonna sbagliata in `TG_ARGV[1]` lascia passare tutto in silenzio; il gemello rifiuta il montaggio | verificato ([storia §3.7](../work-done/2026/brief-db-revisione-script-storia.md)): i 36 montaggi di oggi sono giusti, è una **fragilità** |
| C1-1 | `trgfn_doc_guard_emittente_ba` | sulla bolla il messaggio dice «DDT_VENDITA 123», codice al posto dell'etichetta | verificato dall'agente |
| C2-1 | `fn_check_preventivo_annullabile` | motivi senza `valori`: il messaggio esce con `%s` letterale | verificato sui corpi |
| C2-2 | `fn_check_ddt_emittibile` | il punto 5 non filtra `dr.attivo`: un componente senza prezzo di una riga spenta blocca la bolla | verificato ([storia §3.7](../work-done/2026/brief-db-revisione-script-storia.md)) |
| D-1, D-21 | `script.trgfn_componenti_guard_pending` | a denylist; mancano `listino_versione_id`, `listino_riga_id`, `prezzo_resolver_context`: in attesa di prezzo la provenienza si cambia | verificato dall'agente; le copie in §3.3 |
| D-3 | `fn_check_riga_erogazione` | motivi senza `reason_key`, che `fn_check_articolo_riga` e `fn_check_righe_documento` promettono | verificato dall'agente |
| G-1 | `fn_get_snapshot_as_of`, `fn_get_record_id_as_of` | non filtrano `origine_schema`: sulle shadow condivise fra `acquisti` e `vendite` danno la versione dell'altra madre (oggi senza lettori di produzione) | verificato dall'agente |
| G-3, G-4 | `trgfn_config_sistema_codici_sync_gen_codice`, `fn_generate_codice` | `DROP TRIGGER` a mano su una tabella che non esiste più; due generatori sulla stessa tabella si sovrascrivono; `lpad` tronca oltre le cifre previste e i codici si ripetono | verificato dall'agente |
| G-5 | `fn_get_parameter_full` | i due valori di `E_ERRORE_PARAMETRI_TABELLA` in ordine invertito | verificato dall'agente |
| G-6 | `fn_job_run_end` | con un id inesistente non dà errore e non rilascia il lucchetto | verificato ([storia §3.7](../work-done/2026/brief-db-revisione-script-storia.md)) |
| EH-1 | `fn_check_annullo_movimento_titolo_iva` | `E_TITOLO_IVA_ANNULLO_INCOERENTE` usato come guard sui parametri: un codice, due cause | verificato dall'agente |

I sospetti (D-2 cambio d'articolo, D-4/D-5 componenti, F-5 subentro, C2-15…17, A2-4, gli altri) sono nell'allegato:
si verificano col pgTAP che li costruisce, nel giro che li tocca.

### 3.4 Gli oggetti morti: l'elenco ritirato il 2026-12-21

**Senza chiamanti, e si ritirano** (§4.3):

* 19 adattatori `fn_scope_ef_whitelist_via_*`: `asset`, `attivita_fatturabile`, `commessa_attivita`, `contratto_riga`,
  `ddt_riga`, `documento_generato`, `evento_asset`, `fattura_sdi`, `flusso`, `inventario`, `listino`, `movimento`,
  `offerta_eccezione`, `ordine_riga`, `pratica`, `preventivo_riga`, `reso_riga`, `rettifica`, `trasferimento`;
* `fn_log` (due overload), `fn_get_vie_discendenti`, `fn_get_stradario`, `fn_resolve_codice_postale`,
  `fn_get_indirizzi_by_soggetto`, `fn_get_override_scaduti`;
* `script.log`, aggiunta il 2026-12-21 (G-26, decisione di Tid);
* le viste `vw_ita_province_regioni` e `vw_stati_estesi`.

### 4.2 Giro 1: i difetti verificati

⚠️ Riscritto il 2026-12-20 dopo l'analisi critica (§9). L'elenco di prima (F-1, A1-1, C1-1, C2-1, C2-2, D-3, G-5,
G-6, EH-1, G-3/G-4, B-1) conteneva due scelte non dette (EH-1, C1-1: ora Q-S-21 e Q-S-22), dava per aperta Q-S-12,
che è accolta, e non portava le voci del §8.1 che dichiarano «stesso giro». Ognuno col pgTAP che costruisce il caso.
Il range dei changeSet si chiede a Tid al via, per lotto.

#### Giro 1a — senza decisione

| Id | Che cosa si fa | Note |
| --- | --- | --- |
| F-1 | il termine passa da `fn_norm_testo` nelle due ricerche dello stradario | con i jolly del §8.1: `fn_norm_testo` toglie `%` ma non `_` (è `\w`), quindi l'escape di `_` va scritto; in `fn_search_soggetti_universale` vanno scritti tutti e due |
| A1-1 | `fn_get_uo_id_for_user` giudica con `fn_veste_utilizzabile` | la funzione sta sotto due policy delle mail: si prova col ruolo dell'app |
| B-1 | il controllo del montaggio, come il gemello | — |
| C1-1 | il guard legge l'etichetta da `config.sorgenti` con `TG_RELID`; l'argomento resta solo dove la tabella non è una sorgente | Q-S-22 ✅ |
| C2-1 | `valori` nei due motivi del preventivo | — |
| C2-2 | `dr.attivo` nel punto 5 della check della bolla | — |
| D-3 | `reason_key` nei due motivi di `fn_check_riga_erogazione` | con `fn_check_listino_cambiabile` (§8.1); le chiavi i18n sono nuove: cambia per primo il FE (§7) |
| G-5 | i due valori di `E_ERRORE_PARAMETRI_TABELLA` nell'ordine giusto | — |
| G-6 | `fn_job_run_end` su un id inesistente dà un errore tecnico | codice nuovo nel catalogo; il BE cattura già l'errore della chiusura (`job_run.py`) |
| EH-1 | il guard di parametro solleva `E_PARAMETRO_INVALIDO` | Q-S-21 ✅; richiesta al BE (§7) |
| G-31 | `vendite.fn_sync_contabili_fondo_fattura` sul BB `fn_giorno_operativo` | Q-S-19 ✅ |

##### Esito del giro 1a (2026-12-20, scritto e provato sullo scratch, non applicato)

| Id | ChangeSet | Che cosa è diventato | pgTAP che costruisce il caso |
| --- | --- | --- | --- |
| F-1 | `-01` … `-04` | BB nuovo `script.fn_like_letterale` (escape di `\`, `%`, `_`); nello stradario il termine passa prima da `fn_norm_testo`, poi dal BB; `fn_search_soggetti_universale` usa il BB | `script/test-search-termine-letterale-v1.sql` (nuovo), `script/test-fn-search-stradario.sql` (9-12) |
| A1-1 | `-05` | `fn_get_uo_id_for_user` filtra `OPERATORE`, `fn_veste_utilizzabile`, risorsa umana attiva e nelle date; via `ORDER BY`/`LIMIT` | `script/test-fn-get-uo-id-for-user.sql` (5-7), costo in `script/test-policy-funzioni-cost-v1.sql`; la sede nuova nell'elenco di `script/test-fn-veste-utilizzabile-v1.sql` (26), aggiunta il 2026-12-21 |
| B-1 | `-06` | il controllo del montaggio (`E_TRIGGER_ARGOMENTI_INVALIDI`); i 36 montaggi di oggi lo passano | `script/test-guard-emittente-scope-montaggio-v1.sql` (nuovo) |
| C1-1 | `-07` | etichetta **e colonna identificativa** dalla riga di `config.sorgenti` per `TG_RELID`; due argomenti su una sorgente, quattro altrove; i 9 trigger rimontati nello stesso changeSet | `vendite/test-guard-emittente-ba-unico-v1.sql` (1, 10-14), `magazzino/test-assets-guard-emittente-ba-v1.sql` |
| C2-1 | `-08`, `-09` | `valori` (il numero) nei due motivi; **in più** il guard dell'annullo passa a `fn_raise_primo_motivo_se_presente`, perché il presidio del primo motivo lo chiedeva | `vendite/test-preventivo-stati-dal-vocabolario-v1.sql` (19), `script/test-rubinetto-primo-motivo-v1.sql` (5: 84 punti) |
| C2-2 | `-10` | **smentito**: solo il COMMENT. Un componente attivo sotto una riga spenta non può esistere (`trgfn_child_requires_active_parent` e `trgfn_prevent_deactivate_if_children`); il pgTAP non riesce a costruire il caso, e il filtro sarebbe codice morto | `script/test-fn-check-ddt-emittibile-v1.sql` (invariato) |
| D-3 | `20261221-28`, `-29` | scritto il 2026-12-21, dopo le chiavi del FE: la `reason_key` nei quattro motivi delle due check, e i due COMMENT riscritti al presente (nominavano `OFFERTA`, che le funzioni rifiutano) | `vendite/test-righe-erogazione-da-articolo-v1.sql` (10-bis, 10-ter), `vendite/test-testata-dopo-emissione-rdb-v1.sql` (29-bis) |
| G-5 | `-11` | i valori nell'ordine del catalogo | `config/test-fn-get-parameter-full-categoria-cliente-v1.sql` (10) |
| G-6 | `-12` + catalogo | `E_JOB_RUN_NON_TROVATA` (TECNICO, messaggio 1735); **scelta**: prima di sollevare rilascia il lucchetto della corsia, se la chiamata ne nomina uno, perché il rollback non lo rilascia | `maintenance/test-job-run-lucchetto-corsia-v1.sql` (11-12) |
| EH-1 | `-13` | `E_PARAMETRO_INVALIDO`, col valore che dice quale. ⚠️ Rivisto il 2026-12-22: `E_TITOLO_IVA_ANNULLO_NON_INVOCABILE`, `20261222-07` (§8.1) | `anagrafiche/test-stiva-movimenti-annullo-v1.sql` (12) |
| G-31 | `-14` | il giorno del riporto da `fn_giorno_operativo` | `dbops/test-oggi-dal-fuso-aziendale-v1.sql` (5) |

Ogni pgTAP nuovo o esteso è rosso senza il suo changeSet e verde con. Il lotto intero, estratto sullo scratch, lascia
identici firma, risultato, volatilità, `SECURITY`, `search_path`, ACL e proprietario delle 13 funzioni cambiate; i
presidi del catalogo errori e i cancelli dei changeSet sono verdi.

⚠️ **Da lanciare col runner** (dal proprietario sono rossi per costruzione, con e senza il giro):
`rls/test-rls-email-ambito-reparto-operatore.sql`, che vede `fn_get_uo_id_for_user` sotto le policy delle mail, e il
test 27 di `vendite/test-annullo-documento-con-legami`.

#### Giro 1b — la decisione c'è già, o non serve: erano senza giro

| Id | Che cosa si fa | Decisione | Note |
| --- | --- | --- | --- |
| A1-2 | il super admin non passa su un codename fuori catalogo | Q-S-7 ✅ | con `fn_resolve_livello_area` sull'area fuori catalogo e l'azione spenta in `fn_get_permessi_effettivi_azioni` (§8.1, da verificare col pgTAP) |
| A1-3 | i segnaposto di `E_COD_INT_RUOLO` e di `E_SOGGETTI_RUOLI`; `%TYPE`; via il `LIMIT 1` | — | §8.1 |
| A2-1 | una regola sola per «operatore da assegnare», letta dal banner e da `dbops.vw_operatori_senza_emittente` | Q-S-3 ✅ | il campo del banner cambia valore, non nome; la guida `emittenti-fiscali` nello stesso giro |
| A2-2 | `fn_riattiva_utente_tecnico`: l'eleggibilità dalla sede della creazione, e l'errore se la veste o il legame mancano | — | era in §3.1 e in nessun giro |
| A2-3 | `fn_porta_manutenzione_aperta` con `E_SCRIPT_CHIAMATA_NON_VALIDA` | — | — |
| F-2 | `fn_get_or_create_soggetto_ruolo` restituisce il tipo dell'id | — | cambio di firma: `DROP` e `CREATE`, i sei chiamanti censiti prima |
| F-3 | `fn_get_soggetto_dati_by_ruolo` solleva dal catalogo | — | il suo test fissa il testo grezzo (§8.3): si corregge insieme |
| G-1, G-2 | il filtro `origine_schema` nelle due `*_as_of` e nel `LAG` di `fn_audit_summary` | Q-S-9 ✅ | — |
| Q-S-15 | un trigger su `config.stati` propaga il cambio di `codice_iso2` alle due copie | Q-S-15 ✅ | i lettori delle copie sono nel §5.1 |
| G-3, G-4 | via i tre `DROP TRIGGER` cablati; `UNIQUE (schema_tabella, nome_tabella)`; errore quando le cifre non bastano | Q-S-12 ✅ | codice nuovo nel catalogo; le funzioni generate chiamano `fn_generate_codice`, la correzione sta in una sede |

##### Esito del giro 1b (2026-12-21, applicato, pgTAP verdi col runner)

Decisioni di Tid prese al via (2026-12-21): il range è `20261221-01` … `-22` (il `-22` non è servito); un'azione
**ritirata** (`config.azioni_processo.attivo = false`) è negata a tutti, super admin compreso, e il pannello continua a
vederla; la riattivazione di un utente tecnico **resta chiusa** alla sessione del migratore, perché toglie anche la
revoca.

| Id | ChangeSet | Che cosa è diventato | pgTAP che costruisce il caso |
| --- | --- | --- | --- |
| A1-2 | `-01`, `-02`, `-21` | l'azione fuori catalogo o ritirata e l'area fuori catalogo negate anche al super admin; `-21` è il solo COMMENT di `fn_check_azione_processo` | `script/test-permessi-tetto-area-v1.sql` (24-a … 24-d) |
| A1-3 | `-03` | il ruolo si risolve per primo; `E_SOGGETTI_RUOLI` coi suoi tre valori, `E_COD_INT_RUOLO` col codice; `%TYPE`, via il `LIMIT 1` | `script/test-soggetto-ruolo-guard-e-creazione-v1.sql` (nuovo, 1-5) |
| A2-1 | `-04`, `-05` | la regola sta in `dbops.vw_operatori_senza_emittente`, e il banner conta le sue persone | `script/test-fn-get-setup-status.sql` (riscritto, 9) |
| A2-2 | `-06` … `-10` | BB nuovo `script.fn_processo_ammette_utente_tecnico`: lo leggono la creazione, la riattivazione e le due viste; la riattivazione si ferma se mancano la veste o il legame | `script/test-fn-processo-ammette-utente-tecnico-v1.sql` (nuovo), `script/test-fn-riattiva-utente-tecnico.sql` (11-13), `dbops/test-processo-vivo-v1.sql` (17) |
| A2-3 | `-11` | `E_SCRIPT_CHIAMATA_NON_VALIDA` | `script/test-fn-processo-ammette-utente-tecnico-v1.sql` (7) |
| F-2 | `-12` | `DROP` e `CREATE`: restituisce il tipo di `soggetti_ruoli.id` (bigint) | `script/test-soggetto-ruolo-guard-e-creazione-v1.sql` (6-8) |
| F-3 | `-13` | `E_PARAMETRO_INVALIDO` dal catalogo | `script/test-fn-get-soggetto-dati-and-user-profile.sql` (8-9) |
| G-1, G-2 | `-14` … `-16` | la versione si cerca anche per `origine_schema`, nelle due `*_as_of` e nel diff | `storico/test-storico-origine-schema-v1.sql` (nuovo) |
| Q-S-15 | `-17` | `config.trgfn_stati_propaga_codice_iso2`, `AFTER UPDATE` su `config.stati` | `config/test-stati-propaga-codice-iso2-v1.sql` (nuovo) |
| G-3, G-4 | `-18` … `-20` + catalogo | via i tre `DROP TRIGGER` cablati; `uq_sistema_codici_schema_tabella_nome_tabella`; `E_CODICE_CIFRE_ESAURITE` (TECNICO, messaggio 1739) | `config/test-sistema-codici-cifre-e-tabella-v1.sql` (nuovo) |

**Scelte della sessione, da confermare o smentire:**

* il controllo degli operatori da assegnare chiede anche l'**account acceso**, oltre alla veste utilizzabile di Q-S-3: il
  banner lo chiedeva già, e la regola unica non poteva perderlo;
* togliere il codice ISO2 a uno stato che ha forme giuridiche o nature dei soggetti **si rifiuta**
  (`E_PARAMETRO_INVALIDO`): nelle copie il codice è obbligatorio, e senza il rifiuto uscirebbe un errore su un'altra
  tabella;
* `fn_resolve_livello_area` **non guarda** `config.aree_funzionali.attivo`: un'area a catalogo ma spenta si risolve come
  una accesa, per tutti. Era così anche prima; la decisione di oggi parla delle azioni. Se il ritiro di un'area deve
  negare, è una decisione nuova (§8.1). ✅ Decisa lo stesso giorno: nega a tutti (Q-S-23, §4.5).

**Che cosa era provato prima dell'apply.** Tutto sullo scratch, in `ROLLBACK`, dal **proprietario**. I nove pgTAP nuovi o estesi per il giro
sono rossi senza i changeSet e verdi con; `test-processo-vivo-v1` è verde col giro. Dei 151 test che toccano gli oggetti
cambiati, 12 sono rossi con e senza il giro, e uno solo cambiava esito: il caso 17 di `test-processo-vivo-v1`, che
cercava `fn_e_obsoleto` nel testo, ora corretto. I 143 presidi trasversali danno lo stesso esito con e senza. Firma, ACL,
`SECURITY`, volatilità e colonne delle viste sono identiche, salvo il tipo di ritorno di F-2. La baseline delle famiglie
d'errore non ha rossi; allineate le sole tre righe del giro.

**Verifica critica (2026-12-21, `/verifica-db`).** Corpi confrontati col catalogo vivo: nessuna regressione. Corretti:

* `-14`: `E_QUERY_FAILED_SCHEMA_TABLE` nominava la tabella della madre, che c'è; ora quella di storico, come la gemella
  `-15` (test 8 di `test-storico-origine-schema-v1`);
* il catalogo di `E_PROCESSO_NON_ELEGGIBILE_UTENTE_TECNICO` e di `E_UTENTE_TECNICO_NON_TROVATO` descriveva la regola di
  prima: note, causa e soluzione riscritte, e via gli apostrofi doppi che si leggevano nella frase del secondo;
* due comportamenti senza prova: l'utente tecnico senza azienda fuori dalla vista delle persone
  (`test-fn-riattiva-utente-tecnico`, 10-bis e 10-ter), e il residuo tolto da `-18`, che il test 7 di
  `test-sistema-codici-cifre-e-tabella-v1` non toccava: ora senza `-18` è rosso;
* il censimento dei lettori delle due viste lato BE: mancava un test che ne legge il testo (§7).

✅ **Col runner**, dopo l'apply (Tid, 2026-12-21): verdi. La RLS e i `GRANT`, che la prova dal proprietario non vedeva, li
ha coperti questo passaggio.

### 4.3 Ritiri: l'esito del primo elenco (2026-12-21)

**Esito del primo elenco** (applicato il 2026-12-21, pgTAP verdi col runner):

| ChangeSet | Che cosa |
| --- | --- |
| `20261221-30` | i 19 adattatori `fn_scope_ef_whitelist_via_*` senza chiamanti |
| `20261221-31` | `fn_log` (due overload), `fn_get_vie_discendenti`, `fn_get_stradario`, `fn_resolve_codice_postale`, `fn_get_indirizzi_by_soggetto`, `fn_get_override_scaduti` |
| `20261221-32` | `vw_ita_province_regioni`, `vw_stati_estesi`, senza `CASCADE` |
| `20261221-33` | il COMMENT di undici policy (nove di `vendite`, due di `pratiche`): dicevano di risalire con un adattatore ritirato, che non chiamavano già più. Ora dicono il modo e la chiave dell'espressione viva |
| `20261221-34` | `script.log`, facciata di `fn_log_error_only` (G-26, decisione di Tid del 2026-12-21) |

* **Censimento rifatto** il 2026-12-21 su scratch e dbdev: nessuna dipendenza in `pg_depend`, nessun corpo, nessuna
  espressione di policy; nel repo nessun file del backend, nessun seed, nessun changeSet delle fasi 70, 80, 85 e 90.
* **Garanzie ritirate**: nessuna. Nessun oggetto ritirato era un guard o un vincolo.
* **pgTAP**: gli otto `rls/test-rls-*-satelliti` che interrogavano un adattatore fanno la stessa domanda alla composizione
  (`fn_check_user_emittente_scope` sull'emittente di `fn_resolve_emittente_fiscale_id`), quindi la risalita resta provata.
  `anagrafiche/test-indirizzi-fallback` legge la vista del layer soggetto. Tolti i test che provavano solo un oggetto
  ritirato: il 32 di `dbops/test-fusioni-comune-stradario-v1` (la via soppressa la prova il 31, su `fn_search_stradario`)
  e i 20-21 di `script/test-permessi-funzioni-risoluzione`; i successivi sono rinumerati.
* **Guardrail**: `guardrail_forme_changeset.py`, regola `log-tx-id-della-riga`, prendeva la firma di un
  `DROP FUNCTION IF EXISTS script.fn_log(…)` per una chiamata; ora la riconosce come la regola gemella degli involucri.
* **Prova**: scratch, dal proprietario, in `ROLLBACK`. I tre casi nuovi di D-3 sono rossi senza i changeSet e verdi con. I 14
  pgTAP cambiati, 7 vicini e 113 presidi che leggono il catalogo danno lo stesso esito con e senza il lotto; 13 dei 113 hanno
  rossi che c'erano già. Firma, ACL, proprietario, volatilità e costo delle due check sono identici. `script` passa da
  480 a 453 funzioni e da 13 a 11 viste. La RLS e i `GRANT` li ha coperti il runner.
* **Resta**: altre undici policy hanno un COMMENT che nomina un adattatore ancora vivo. Vanno col giro di Q-S-1, che ritira
  quegli adattatori.

✅ **Col runner**, dopo l'apply (Tid, 2026-12-21): verdi. In prova, dal proprietario, non lo erano tutti:
`rls/test-rls-listini-ef-whitelist-write`, dove cambia solo un commento, dal proprietario ha 2 rossi con e senza il giro.

### 4.4 Building block e sedi uniche: D-21, il prezzo in attesa sui componenti (chiuso il 2026-12-21)

* **D-21, il prezzo in attesa sui componenti**, con D-1, D-7 e Q-S-14. ✅ Chiuso il 2026-12-21: verificato da un'altra
  sessione, applicato da Tid, pgTAP verdi col runner, doc rigenerata. Poggia su un pezzo comune già fatto (`trgfn_righe_guard_pending`), quindi il fermo dei temi trasversali lo
  ammette.

  | ChangeSet | Che cosa |
  | --- | --- |
  | `20261221-35` | `script.trgfn_righe_guard_pending` serve anche i componenti: il secondo argomento del montaggio, `RIGA` (se manca) o `COMPONENTE`, sceglie il codice; un altro valore è un errore di montaggio |
  | `20261221-36` | i cinque montaggi sui componenti passano a quel guard, e le quattro copie si ritirano. Si fermano in più `listino_versione_id`, `listino_riga_id`, `prezzo_resolver_context` |
  | `20261221-37` | `script.trgfn_componenti_guard_obbligatorio` anche in `DELETE`: la cascata passa perché la riga non c'è più (`fn_get_testata_id_di_riga`, fuori dalla RLS) |
  | `20261221-38` | i suoi cinque montaggi, `BEFORE DELETE OR UPDATE OF attivo`, col documento e la colonna |
  | `20261221-39` | D-7: 27 trigger di componenti ed eccezioni d'offerta rinominati col nome intero della tabella |

  Catalogo: il messaggio di `E_DOC_COMPONENTE_OBBLIGATORIO` dice «non si toglie», e due spiegazioni non nominano più le
  funzioni ritirate. In `automation_lock_columns.csv` la nota di `tipo_eccezione` segue i nomi nuovi dei trigger.
  * **Chi scrive sui componenti** (censito il 2026-12-21): nel DB una sola `UPDATE`, `trgfn_componenti_propaga_qta`, su
    `quantita`, che era già ferma. Nel BE `update_componente`, che scrive la provenienza insieme al prezzo, già fermo.
    Altri due scrivono solo `attivo`, che era già ferma: `delete_componente` (spegne) e l'accensione dopo la init in
    `preventivi_repository`. `purge_componenti_riga`, che cancella i componenti di una riga, non ha chiamanti.
  * **Garanzie ritirate**: nessuna. Le colonne ferme prima restano ferme.
  * **pgTAP**: nuovo `vendite/test-componenti-prezzo-in-attesa-e-obbligatorio-v1` (13 casi sulle cinque famiglie). Undici
    test adeguati ai nomi nuovi; `test-offerta-emissione-kit-con-componenti-v1` toglieva a mano i componenti
    obbligatori, che ora non si può: rifà la riga.
  * **Prova**: dal proprietario, in `ROLLBACK`: 87 pgTAP che toccano queste tabelle o i loro presidi, nessun rosso nuovo;
    dopo le correzioni della verifica rilanciati i 60 più vicini, stesso esito. La RLS la copre solo il runner.
  * **Chi parla per primo**: su un obbligatorio in attesa di prezzo ora risponde l'obbligo e non l'attesa, su tutte e
    cinque le famiglie; prima solo sulle offerte. L'obbligo vale sempre, l'attesa finisce (caso 8).
  * **`/verifica-db`** (2026-12-21, altra sessione): nessun difetto nei due guard. Corretti il `COMMENT` di un trigger
    delle offerte che nominava un gemello rinominato (`-39`), il nome storico del montaggio sulle offerte (`-36`), tre
    colonne che il test non provava, le tabelle dei trigger di ordini, DDT e contratti, le guide qui sopra in testata.
  * **Fuori dal giro**: un componente facoltativo in attesa di prezzo si può ancora cancellare in bozza, come la riga in
    attesa. Il guard di `listini_righe_componenti` (`trg_listrighe_comp_a10_…`) tiene il prefisso corto: gira comunque
    dopo gli altri `a10` e prima dell'audit.

### 4.5 Esito di Q-S-23 (2026-12-21)

**Esito di Q-S-23** (2026-12-21, applicato, pgTAP verde col runner):

| ChangeSet | Funzione | Che cosa cambia |
| --- | --- | --- |
| `20261221-22` | `fn_resolve_livello_area` | il catalogo si guarda prima del super admin, in un passo solo: area assente o spenta, BLOCCATO |
| `20261221-23` | `fn_get_permessi_effettivi_azioni` | l'azione di un'area spenta è negata come quella ritirata, anche se non ha un tetto d'area |
| `20261221-24` | `fn_get_permessi_effettivi_oggetti` | l'oggetto di un'area spenta è BLOCCATO prima del super admin; l'oggetto fuori catalogo non cambia (§8.1) |

`script/test-permessi-tetto-area-v1.sql` ha cinque casi nuovi (24-e … 24-i): 36 su 36 col lotto; senza, tre rossi; tolto uno
qualunque dei tre changeSet, un rosso. Gli otto test che leggono le tre funzioni danno lo stesso esito con e senza (uno,
`config/test-email-verbi-bozza-v1.sql`, ha sullo scratch un rosso che c'era già). Le prove girano dal proprietario, come il
runner di quel test. Guida `architettura-permessi-e-autorizzazioni` aggiornata (§3, §4.1, il bypass del super admin).
Nessuna richiesta al BE: firme e colonne sono le stesse. Il BE e il FE però facevano passare il super admin senza chiedere
al DB: la scorciatoia è ritirata nel giro BE/FE dello stesso giorno (§7).

### 4.5 La riga Q-S-14 della tabella, com'era

| Q-S-14 | il guard sulla cancellazione del componente obbligatorio, con la cascata che passa | col giro di D-21 (§4.4) |

### 4.5 La riga Q-S-23 della tabella, com'era

| Q-S-23 | l'area spenta nega a tutti, in **tre** funzioni: `fn_resolve_livello_area` (super admin, override e profilo); `fn_get_permessi_effettivi_azioni` e `fn_get_permessi_effettivi_oggetti`, dove il super admin precede il tetto d'area e passerebbe comunque. `fn_guard_livello_area` la eredita dalla prima. ⚠️ Cinque trigger `a10` su `config.aree_funzionali` rifiutano lo spegnimento finché l'area ha azioni attive, modelli, profili, override o widget: chi la spegne ha già tolto i permessi agli operatori, e chi oggi passa ancora è soprattutto il **super admin**. L'app ha il solo `SELECT` sulla tabella: si spegne e si riaccende dal proprietario. Un pgTAP spegne un'area e prova area, azione e oggetto, da operatore e da super admin; la guida `architettura-permessi-e-autorizzazioni` nello stesso giro | §8.1 |

### 4.6 La mappa: ogni scoperta verificata ha un giro (com'era al 2026-12-22)

Scritta il 2026-12-20 dall'analisi critica (§9). Vale per le voci «CODICE» verificate dei nove rapporti e, nella terza colonna, per le copie del §3.3; i sospetti
restano nell'allegato e si verificano col pgTAP nel giro che li tocca.

| Area | 1a | 1b | BB e sedi uniche (§4.4) | Aspetta una decisione (§4.5) |
| --- | --- | --- | --- | --- |
| A1 | A1-1 | A1-2, A1-3 | — | — |
| A2 | — | A2-1, A2-2, A2-3 | le 7 funzioni delle GUC (A2-4, A2-7) | — |
| B | B-1 | — | B-13 (Q-S-1) | B-2, B-3 |
| C1 | C1-1 | — | C1-2 (cantiere a sé, Q-S-4) | C1-3, C1-4 |
| C2 | C2-1, C2-2 | — | C2-8 … C2-11 | — |
| D | D-3 | — | D-1, D-7, D-21 | — |
| EH | EH-1 | — | EH-2 | — |
| F | F-1 | F-2, F-3 | F-13, F-14, F-19 | F-4 |
| G | G-5, G-6, G-31 | G-1, G-2, G-3, G-4 | — | — |

### 5. Le decisioni per Tid (com'erano al 2026-12-22)

Le domande di modello, raccolte dai nove rapporti. Quelle di dettaglio stanno nei rapporti e si decidono quando il giro
tocca il loro oggetto.

**Decise da Tid il 2026-12-20:** accolte le proposte di tutte, tranne Q-S-6 e Q-S-11, che restano aperte («le decido
dopo»). Per Q-S-2 la decisione è la proposta stessa: la sede della veste di sessione non si sceglie senza la misura del
costo nelle policy; le 7 funzioni che leggono le GUC con due significati opposti si allineano comunque. Le decisioni
non sono il via ai giri: lo dà Tid giro per giro.

| # | Domanda | Da | Proposta della sessione DB | Esito |
| --- | --- | --- | --- | --- |
| Q-S-1 | Adattatori `via_*`: composizione inline, un BB unico `fn_scope_ef_via(u, modo, id)` o i nomi parlanti? E il registro `config.scope_policy` / `identita_scope_bindings`, che nessuno legge: si ritira con le sue tre funzioni? | B-11, B-13 | un BB unico al posto dei 32 adattatori e dei 17 inline; il registro si ritira | ✅ accolta (2026-12-20). Revoca il §4.4 di `sviluppo-multi-face-auth` (2026-04-18); ricadute BE nel §7 |
| Q-S-2 | La veste di sessione ha una sede unica, come `fn_utente_di_sessione` per l'utente, o la lettura inline resta lecita nelle policy? | A2-7 | da analizzare col costo delle policy (il brief del test di ruolo mostra che la forma nelle policy conta): non si decide senza quella misura | ✅ accolta (2026-12-20): accolto il metodo, la sede resta da decidere dopo la misura (fase 5) |
| Q-S-3 | Banner di setup e presidio degli operatori senza azienda: una regola sola? Con o senza super admin e tecnici? | A2-1 | una regola, senza super admin e tecnici, con `fn_veste_utilizzabile` | ✅ accolta (2026-12-20) |
| Q-S-4 | Le 8 capability di vendita su un BB comune, con un contratto unico per `can_change_state`, `reason`/`reasons`, motivo «senza righe»? | C1-B1 | sì, come cantiere a sé con il team BE/FE; qui solo la doc che descrive le divergenze | ✅ accolta (2026-12-20) |
| Q-S-5 | La colonna dell'emittente si dichiara nel catalogo come quella della controparte? (Il preambolo comune è fatto: storia §4.1) | EH-12 | sì, un `emittente_selector` nel catalogo | ✅ accolta (2026-12-20) |
| Q-S-6 | Una catena di indirizzi o due: il fallback fra tipi vale anche per l'indirizzo congelato su fatture e DDT? Dal giro 0: le catene fra tipi sono tre (le due matrici di `fn_get_indirizzo` e il ripiego dello slot dei documenti, `tipi_indirizzi_allowed.ripiego_tipo_indirizzo_id`), e `fn_get_indirizzo` non dice da quale livello viene la riga (al livello del soggetto l'id è di `indirizzi_soggetti`; oggi latente) | F-7, F-12 | una catena sola per trovare l'indirizzo, usata da tutti i lettori. Sul documento il ripiego fra tipi resta quello dichiarato dallo slot del documento (`tipi_indirizzi_allowed.ripiego_tipo_indirizzo_id`): l'indirizzo congelato su fattura e DDT lo decide il documento, non le matrici del ruolo. La catena dice da quale livello viene la riga. ⚠️ Prima di costruire si rilegge la storia di `work-done/2026/brief-db-indirizzi-documento-seguono-il-cliente.md` | ✅ accolta (2026-12-20, notte) |
| Q-S-7 | Super admin e azione fuori catalogo: il bypass vale anche per un codename che non esiste? | A1-2 | no: un codename fuori catalogo è un errore anche per il super admin | ✅ accolta (2026-12-20) |
| Q-S-8 | `fn_get_testata_id_di_riga` legge righe e FK da `config.sorgenti` o resta un elenco a mano? | EH-13 | dal catalogo | ✅ accolta (2026-12-20) |
| Q-S-9 | I verbi senza consumatore (`fn_subentro_cliente`, `fn_get_conto_bancario_predefinito`) e le due `*_as_of`: restano in attesa del loro cantiere, o si ritirano con le guide che li prescrivono? | EH-11, G-1 | `*_as_of`: si correggono (filtro `origine_schema`), la guida dello storico le raccomanda; gli altri due restano, e la guida dice che aspettano il consumatore | ✅ accolta (2026-12-20) |
| Q-S-10 | Il BB «proposto da parametro», guidato da `config.parameter_fk_surrogate`? | F-14 | sì, coi nomi parlanti come involucri | ✅ accolta (2026-12-20) |
| Q-S-11 | Componente di documento e distinta: si giudica solo quando il legame nasce o cambia (come dice la guida dei kit) o a ogni modifica? E le altre domande delle righe (cambio d'articolo, componenti sotto ADESIONE/ESCLUSIONE, kit a quantità a valle, resi senza guard d'ammissione) | D-2, D-4, D-5, D-6 | quattro risposte: (D-6) il componente si giudica contro la distinta solo quando il legame nasce o cambia, come dice la guida; (D-2) al cambio d'articolo la riga rilegge unità e fattore dall'articolo nuovo; (D-4) «niente componenti sotto ADESIONE ed ESCLUSIONE» diventa una regola di tabella, con un codice suo; (D-5) il kit su una riga a quantità a valle è ammesso, e i componenti restano senza quantità finché il padre non ce l'ha. I resi senza guard d'ammissione restano una domanda di dettaglio (§4.5) | ✅ accolta (2026-12-20, notte) |
| Q-S-12 | `config.sistema_codici`: un generatore per tabella o la colonna nei nomi generati? E quando le cifre non bastano: errore o allargamento? | G-3, G-4 | un generatore per tabella (UNIQUE); errore quando le cifre non bastano | ✅ accolta (2026-12-20) |

**Decise da Tid il 2026-12-20, sera:** accolte le proposte di Q-S-14 (nella forma corretta: la cascata dalla riga
padre passa), Q-S-15, Q-S-18, Q-S-21 e Q-S-22. Confermate anche le tre scelte dell'analisi critica: Q-S-1 è una revoca
del §4.4 di `sviluppo-multi-face-auth`, il giro dei metadati aspetta i ritiri, il presidio dei COMMENT si estende a
`script` per ultimo.

**Decise da Tid il 2026-12-20, notte:** accolte le proposte di Q-S-6, Q-S-11 (le quattro parti), Q-S-13, Q-S-16,
Q-S-17, Q-S-19 e Q-S-20, spiegate una per una in chiaro. **Non resta nessuna domanda aperta del §5.** Restano le
domande di dettaglio dei rapporti (§4.5), che si decidono quando il giro tocca il loro oggetto.

**Nate dal giro 0** (2026-12-20; il fatto, verificato sul catalogo, è nella [storia, §8](../work-done/2026/brief-db-revisione-script-storia.md)):

| # | Domanda | Da | Proposta della sessione DB | Esito |
| --- | --- | --- | --- | --- |
| Q-S-13 | Il cambio password obbligato non lo accende nessuno: il BE lo mette solo a falso, `anagrafiche.fn_conferma_reset_password` lo spegne. Il modello lo vuole acceso all'invito, o a una password data dall'amministratore? | A2 | si accende quando la password la imposta qualcun altro (un amministratore per l'utente), non all'invito, dove la sceglie la persona. L'accensione parte dal backend: richiesta al BE (§7) | ✅ accolta (2026-12-20, notte) |
| Q-S-14 | Un componente obbligatorio non si spegne ma, in bozza, si cancella: `trgfn_componenti_guard_obbligatorio` è montato solo per `UPDATE`. Ammesso dal modello o buco? | D | il guard anche sulla cancellazione diretta del componente. ⚠️ Non «in nessun modo»: la FK dalla riga al componente nasce `ON DELETE CASCADE` su tutte e cinque le tabelle, quindi un guard in `DELETE` scatta anche quando si cancella la riga padre in bozza, e la bloccherebbe. Il guard deve lasciar passare la cascata (la riga padre non c'è più) | ✅ accolta (2026-12-20, sera) |
| Q-S-15 | `trgfn_sync_stato_iso2`: la copia di `stato_iso2` in `forme_giuridiche` e `tipi_soggetto_dettaglio` non segue un cambio di `config.stati.codice_iso2`. Si propaga, o la copia si ritira? | F | censimento fatto (§5.1): la copia ha lettori, quindi non si ritira a costo zero. Proposta: si propaga, con un trigger su `config.stati` al cambio di `codice_iso2` | ✅ accolta (2026-12-20, sera) |
| Q-S-16 | Q-S-9 vale anche per `fn_disdetta_cliente`, verbo del modello senza chiamante? | F | sì, come il subentro: resta e aspetta il consumatore (le pagine oggi dicono così) | ✅ accolta (2026-12-20, notte) |
| Q-S-17 | `fn_log_error_only` compone la frase coi valori e la scarta: nel registro restano codice e contesto. Il registro deve conservare la frase o i valori? | G | il registro conserva i **valori**, non la frase: la frase si ricompone alla lettura, nella lingua di chi legge e col testo di catalogo del momento | ✅ accolta (2026-12-20, notte) |
| Q-S-18 | L'esecuzione delle trigger function DEFINER concessa all'app (`trgfn_seed_primo_impianto`, G-8, e gli altri, non censiti; `trgfn_padri_esistenti` è INVOKER ma eseguibile dall'app): si toglie, col controllo del proprietario come nello storico? E `fn_log_error_only`, DEFINER di `postgres` eseguibile da PUBLIC (che è la regola dello schema)? | G | censimento fatto (§5.1): il tema non è di `script`, sono nove schemi. Proposta: si toglie l'esecuzione all'app su tutte, dal loop dei grant (linee guida SQL §11.8) e non con un `REVOKE` a mano, in un giro suo; `fn_log_error_only` passa a `zeroerp_owner` e perde `PUBLIC` | ✅ accolta (2026-12-20, sera) |
| Q-S-19 | G-31: la copia del giorno operativo in `vendite.fn_sync_contabili_fondo_fattura` si allinea nel giro 1, o aspetta un presidio che cerchi le copie? | G | nel giro 1a, sul BB `fn_giorno_operativo`. Non è una scelta di modello: è la regola del 2 applicata, basta il via | ✅ accolta (2026-12-20, notte) |
| Q-S-20 | G-10: `fn_get_vie_discendenti` non resiste a un ciclo nelle trasformazioni, ed è morta: si ritira invece di correggerla? | G | sì, coi ritiri del §4.3. La funzione è già nel primo elenco del §3.4: la domanda coincide col via a quel giro | ✅ accolta (2026-12-20, notte) |

**Nate dall'analisi critica del piano** (2026-12-20, §9): due scelte che il giro 1 conteneva senza dirlo.

| # | Domanda | Da | Proposta della sessione DB | Esito |
| --- | --- | --- | --- | --- |
| Q-S-21 | Il guard di parametro di `fn_check_annullo_movimento_titolo_iva` oggi solleva `E_TITOLO_IVA_ANNULLO_INCOERENTE`, che è la regola di coerenza dell'annullo. Con quale codice si separa? | EH-1 | `E_PARAMETRO_INVALIDO`, che esiste e che usano le sorelle `fn_check_*`: nessun codice nuovo | ✅ accolta (2026-12-20, sera). ⚠️ **Rivista da Tid il 2026-12-22** (§8.1): contraddiceva la guida degli errori, e il guard solleva `E_TITOLO_IVA_ANNULLO_NON_INVOCABILE` (`TECNICO`), come quelli della madre |
| Q-S-22 | L'etichetta del documento in `trgfn_doc_guard_emittente_ba`: si rimonta la bolla con `DDT`, o il guard la legge da `config.sorgenti` e l'argomento si toglie? Il seriale di magazzino non è una sorgente | C1-1 | la legge da `config.sorgenti` con `TG_RELID`, come `trgfn_doc_stato_iniziale`: l'etichetta nel montaggio è la seconda copia di un dato del catalogo. L'argomento resta solo dove la tabella non è una sorgente | ✅ accolta (2026-12-20, sera) |

**Nata dal giro 1b** (2026-12-21, §8.1):

| # | Domanda | Da | Proposta della sessione DB | Esito |
| --- | --- | --- | --- | --- |
| Q-S-23 | Un'area **spenta** (`config.aree_funzionali.attivo = false`) nega l'accesso? | giro 1b | sì, a tutti: è la stessa regola dell'azione ritirata, e la mappa dei permessi l'area la toglie già | ✅ accolta (Tid, 2026-12-21): spegnere un'area nega l'accesso a **tutti**, super admin compreso |

### 5.1 Il censimento per Q-S-15 (costruita nel giro 1b)

**Q-S-15, chi legge la copia di `stato_iso2`.**

* `config.forme_giuridiche`: la colonna è `NOT NULL` ed entra nella chiave `uq_forme_giuridiche_statoiso2_codice`
  `(stato_iso2, codice)`. Ritirarla vuol dire cambiare la chiave.
* `config.tipi_soggetto_dettaglio`: la colonna è `NOT NULL`, senza altri vincoli. La leggono cinque funzioni di
  `anagrafiche` (`fn_crea_soggetto_pf`, `fn_crea_soggetto_pg`, `fn_crea_soggetto_da_iscrizione`,
  `fn_registra_iscrizione`, `fn_provisiona_dati_di_sviluppo`) e i due helper pgTAP che creano i soggetti.
* Nessuna vista dipende dalle due colonne. Nessuna FK le lega a `config.stati`: l'allineamento lo tiene solo il
  trigger, alla scrittura della riga figlia.
* `config.stati.codice_iso2` è nullable e non ha vincoli di chiave: il modello ammette che cambi.

### 7. Ricadute su BE e FE: D-3 (fatta il 2026-12-21)

* D-3: i motivi di `fn_check_riga_erogazione` e di `fn_check_listino_cambiabile` con `reason_key`. Le chiavi i18n sono
  nuove (C2 ha verificato che le 104 `reason_key` emesse oggi ci sono tutte, e queste non sono fra quelle). **Cambia per
  primo il FE**: una chiave che il DB non emette ancora non rompe niente, mentre un motivo emesso senza chiave fa
  rosso il presidio i18n. **Richiesta al FE (giro 1a, 2026-12-20).** Elenco chiuso dei file:
  `frontend/src/locales/it.json` e `frontend/src/locales/en.json`. Le chiavi da aggiungere, accanto alle sorelle che
  esistono già sotto gli stessi nodi:
  * `vendite.righe.articolo_reason.tipologia_fuori_utility` — motivo `E_RIGA_TIPOLOGIA_FUORI_UTILITY`: l'articolo
    appartiene a una tipologia che la utility del documento non prevede;
  * `vendite.righe.articolo_reason.erogazione_fuori_perimetro` — motivo `E_RIGA_EROGAZIONE_FUORI_PERIMETRO`: l'articolo
    non si eroga così, l'erogazione o la fonte della quantità non sono fra quelle che l'articolo ammette;
  * `vendite.documenti.listino_reason.con_righe` — motivo `E_DOC_LISTINO_CAMBIO_CON_RIGHE`: il listino non si cambia,
    ci sono righe caricate con quello attuale;
  * `vendite.documenti.listino_reason.rimozione_con_eccezioni` — motivo `E_DOC_LISTINO_RIMOZIONE_CON_ECCEZIONI`: il
    listino non si toglie, eccezioni di prezzo o di esclusione dipendono da quello.

  Le frasi a catalogo dei quattro codici, in `config.messaggi_errore`, sono il testo di partenza dell'etichetta.

  Il nodo `vendite.documenti.listino_reason` nasce con queste due chiavi. ✅ **Le quattro chiavi sono scritte** in
  `it.json` e `en.json` (`07e77d46b`, 2026-12-21), e il DB ha scritto D-3 lo stesso giorno (`20261221-28`, `-29`);

### 7. Ricadute su BE e FE: EH-1 com'era prima della revisione di Q-S-21

* ⚠️ Superata dalla voce che segue (2026-12-22). EH-1 (aggiunta il 2026-12-20, mancava): il ramo del parametro cambia codice (Q-S-21). **Censito dal DB il
  2026-12-20, in lettura: nessuna azione BE.** `E_TITOLO_IVA_ANNULLO_INCOERENTE` resta nel catalogo per la sua causa
  vera, e nel backend compare solo in `error_policies_generated.py` e `error_messages_fallback.py`, che non cambiano;
  `E_PARAMETRO_INVALIDO` c'è già in tutti e due;

### 7. Ricadute su BE e FE: G-6 (fatta il 2026-12-20)

* G-6 (giro 1a, 2026-12-20): **richiesta al BE, cambia per primo il DB.** Il codice nuovo `E_JOB_RUN_NON_TROVATA`
  (TECNICO) esce da `script.fn_job_run_end` quando l'id della corsa non esiste. Elenco chiuso dei file:
  `backend/apps/core/services/error_policies_generated.py` (si rigenera con `manage.py genera_error_policies`, dopo
  l'apply), `backend/apps/core/services/error_messages_fallback.py` (una riga a mano, senza segnaposto: «La corsa non
  esiste: non si può chiudere.»). ✅ Tutti e due fatti il 2026-12-20 notte dal giro BE/FE del reseller, che ha
  rigenerato il modulo ([brief-db-reseller](../work-done/2026/brief-db-reseller.md) §6.6.9; `39a9ac8cf`). L'unico chiamante, `backend/apps/core/services/job_run.py`, cattura già l'errore
  della chiusura; i test di `backend/apps/core/tests/db/` chiudono corse vere e non cambiano;

### 7. Ricadute su BE e FE: il giro 1b e la scorciatoia del super admin (fatte il 2026-12-21)

* **Giro 1b (2026-12-21): richiesta al BE, il DB è già cambiato** (applicato il 2026-12-21). ✅ **Fatta lo stesso
  giorno**, test del blocco verdi, committata (`07e77d46b`). Due esiti da sapere:
  * il processo **ritirato** risponde «non ne vuole», come i verbi: si passa `p.obsoleto_dal` e non `NULL`. La frase del
    drawer dei processi («lo avvia una persona, oppure non tocca i dati di nessuna azienda») sarebbe stata falsa per un
    ritirato: ne ha una sua, `amministrazione.processi.identita_ritirato`, scelta su `vivo`;
  * il test 3 di `test_coda_lavori_tipi_handler_guardrail.py` è ritirato con la copia: la regola la prova
    `script/test-fn-processo-ammette-utente-tecnico-v1.sql`. La guida `processi-automatici-classe-e-identita` è
    coerente; aggiornata `api_amm_software.md` (`vuole_identita`).

  **Verifica critica (2026-12-21, `/verifica`).** Aggiunti i due test che mancavano sul processo ritirato: lista e
  dettaglio (`test_processi_vuole_identita.py`, test 3) e la frase del drawer (`ProcessoDrawer.spec.js`, nuovo).
  ✅ **La scorciatoia del super admin è ritirata (ok Tid, 2026-12-21).** `architettura-permessi-e-autorizzazioni` (§3,
  §4.1) dice che un'area spenta o fuori catalogo e un'azione ritirata sono negate anche al super admin. Il DB lo faceva, ma
  l'applicazione non glielo chiedeva: `ZeroERPPermission.valuta` (`backend/apps/core/api/permissions.py`) lo faceva passare
  prima di guardare area e azione, e così `puo_gestire_tutte_le_code` (`coda_lavori/gestione_service.py`),
  `_require_any_action` (`apps/ui/api/views_admin.py`) e, nel frontend, `getLivelloArea` e `isActionAllowed`
  (`stores/auth.js`). Ora risponde il DB in tutti e cinque i punti; restano su `is_super_admin` le sole porte
  riservate a lui (`IsAdminZeroERP`, le voci `adminOnly`). Prova: `test_permessi_super_admin_db.py` (nuovo). Quattro file
  di test configuravano male il resolver ed erano verdi per la scorciatoia: corretti. Guide aggiornate:
  `configurazione-liste`, `risorse-umane-e-accessi`; `architettura-permessi-e-autorizzazioni` ora è coerente.
  **Doc API riletta contro il codice (2026-12-21, dopo il commit).** Aggiornate `zeroerp_permission.md` (il flusso),
  `api_user_profile.md` (aree spente e azioni ritirate nelle mappe di `/me/`), `api_resi.md` (il rifiuto della riapertura
  dopo l'accredito) e `api_gestione_code.md`. Tolto da altre 14 pagine il superuser Django, che non concede niente dal
  2026-11-24; due di queste (`api_preventivi.md`, `api_contratti.md`) davano per esente dalla soglia di sconto chi non lo è.
  Un'area spenta la riaccende solo il CSV col migrate, non il super admin dall'applicazione (guida, §4.1): è il modello
  di prima, invariato;

  Elenco chiuso dei file:
  * `backend/apps/core/services/error_policies_generated.py` — si rigenera con `manage.py genera_error_policies`: entra
    `E_CODICE_CIFRE_ESAURITE` (TECNICO), da `script.fn_generate_codice` quando il numero non sta più nelle cifre
    configurate. Cambiano anche le note di `E_PROCESSO_NON_ELEGGIBILE_UTENTE_TECNICO` e `E_UTENTE_TECNICO_NON_TROVATO`;
  * `backend/apps/core/services/error_messages_fallback.py` — una riga a mano per lo stesso codice, senza segnaposto:
    «Il generatore di codici ha finito le cifre disponibili.»;
  * ⚠️ `backend/apps/core/tests/db/test_coda_lavori_tipi_handler_guardrail.py`,
    `test_il_mirror_dei_canali_con_identita_segue_il_database` — cerca i nomi dei canali nel testo di
    `dbops.vw_processi_dominio_senza_identita`. Con `-10` la vista chiama
    `script.fn_processo_ammette_utente_tecnico` e i canali non li scrive più: **dopo l'apply il test è rosso**, e gira
    in CI (`ZEROERP_TEST_DB_E2E`). Si adegua insieme alla voce seguente;
  * `backend/apps/core/db/processi_repository.py` — `_CLASSE_CON_IDENTITA`, `_CANALI_CON_IDENTITA`,
    `_SQL_VUOLE_IDENTITA` e `_params_vuole_identita` sono la copia dichiarata della regola che ora ha una sede unica.
    L'espressione diventa `script.fn_processo_ammette_utente_tecnico(p.classe, p.canale, p.obsoleto_dal)`, senza
    parametri, nelle due letture (lista e dettaglio), e la copia si ritira col test che la presidiava. Un effetto da
    sapere: un processo **ritirato** passa a «non ne vuole», come già rispondono i verbi e i due controlli; per tenere
    la risposta di oggi si passa `NULL::date` al posto della data. Va riletto
    `backend/apps/core/tests/db/test_processi_vuole_identita.py`;
  * `backend/apps/core/tests/db/test_azioni_processo_dichiarate_e_lette.py` — il commento di testata (righe 22-24) e il
    messaggio dell'assert (riga 464) dicono che `check_azione` risponde no «a tutti tranne il SUPER_ADMIN» per
    un'azione fuori catalogo o spenta: ora a tutti. Il controllo resta giusto;
  * `backend/apps/core/tests/db/test_aree_dichiarate_a_catalogo.py` — il commento di testata (righe 9-11) e il messaggio
    dell'assert (righe 95-96) dicono che un'area fuori catalogo è bloccata «per tutti tranne il SUPER_ADMIN»: ora lo è
    per tutti. Il controllo resta giusto.

  Censito in lettura, **nessuna azione**: `soggetti_repository.py` chiama `fn_get_or_create_soggetto_ruolo` e riceve un
  intero Python qualunque sia il tipo SQL; il campo del banner `operatori_non_assegnati` tiene il nome e cambia valore;

### 7. Ricadute su BE e FE: le due segnalazioni dell'area C2 (fatte il 2026-12-21)

* ✅ dal giro 0, area C2 (fatte il 2026-12-21, `07e77d46b`): la frase di `righe_rettificate` era rovesciata, in
  `it.json` e in `en.json` (su righe del lotto è già registrato un accredito: la frase non nomina un altro documento, perché il check scatta all'accredito, prima che la nota di credito esista); il commento stantio di
  `resi_service.riapri_riconsegna` dava per dormiente il divieto dopo l'accredito.

### 8.1 Difetti nuovi, trovati scrivendo

* ✅ Chiuse dal giro 1b (2026-12-21, §4.2): il super admin su un'area fuori catalogo, l'azione spenta, i segnaposto di
  `fn_guard_soggetto_ruolo`.
* ✅ **Chiusa** (Q-S-23, applicata il 2026-12-21): `fn_resolve_livello_area` non guardava
  `config.aree_funzionali.attivo`, e un'area spenta valeva come una accesa, mentre la mappa dei permessi e il riepilogo la
  toglievano. L'esito è nel §4.5.
* `fn_get_permessi_effettivi_oggetti` (verifica del 2026-12-21): il super admin riceve `TUTTO` anche su un oggetto che
  il catalogo non ha, mentre ogni altro operatore è `BLOCCATO`. È lo stesso tema di Q-S-7, che nomina azioni e aree.
  **Domanda per Tid**: la regola vale anche per gli oggetti? ✅ Accolta la proposta (Tid, 2026-12-21). *Proposta della sessione DB:* sì, fuori catalogo è
  `BLOCCATO` per tutti, perché un nome sbagliato si vede subito e non solo quando prova un operatore normale.
  ✅ **Chiusa:** `20261221-43`, scritto, provato sullo scratch, applicato, pgTAP verde col runner, doc rigenerata e
  committato il 2026-12-22. «Fuori catalogo» è l'oggetto la cui
  area, quella di `fn_area_di_oggetto`, `config.aree_funzionali` non ha (anche NULL, se manca l'`app_label`); un
  oggetto fuori da `area_model_overrides` con l'`app_label` di un'area accesa vale la sua area e non cambia. Nella CTE
  dei livelli l'area è **chiusa** quando il catalogo non la ha accesa (`NOT EXISTS` di un'area attiva, la condizione
  del passo 2 di `fn_resolve_livello_area`), e i due `CASE` la guardano prima del super admin: un passo solo per
  l'area assente e per quella spenta. Firma, ritorno, `SECURITY`, volatilità e ACL identici.
  *Chi chiama, censito prima di scrivere:* le 24 chiamate dei verbi a `fn_guard_livello` con l'oggetto scritto nel corpo, i cinque verbi dei
  documenti interni di magazzino e lo scambio delle righe di vendita (app `magazzino` e `vendite`) nominano oggetti
  di aree accese; `config.fn_pannello_scrivi` passa l'oggetto di `config.tabelle_gestibili`, dove l'unica riga con
  un'area fuori catalogo, `ui.lista_definizione`, ha `pannello = false` ed è rifiutata prima del guard. Nel backend
  (in sola lettura) gli oggetti di `model_permission` sono tutti di `anagrafiche`, `catalogo`, `pagamenti`,
  `pratiche` e `vendite`, nessuna view ha un `queryset` ORM, la CRUD di config dà l'oggetto solo alle tabelle del
  pannello; nei test Django nessuna coppia ha un `app_label` che non sia un'area. Le mappe, il riepilogo e il
  pannello leggono il catalogo, la cui area è una FK: non cambiano. Nessuna richiesta al BE.
  *Prova:* `script/test-permessi-tetto-area-v1.sql`, caso nuovo 24-j (37): senza il changeSet rosso, `TUTTO` al super
  admin nel resolver e nella catena, `TUTTO` con l'`app_label` NULL e il guard dei verbi che lo lascia passare; con,
  verde. I sei pgTAP che leggono la catena (`test-area-model-relations-v1`, `test-fn-guard-azione-v1`,
  `test-fn-guard-livello-v1`, `test-fn-resolve-regression-operatore`, `test-permessi-funzioni-risoluzione`,
  `test-permessi-riepilogo-aree-v1`) danno lo stesso esito con e senza, tutti verdi. Pagine `manual/` di
  `fn_get_permessi_effettivi_oggetti` (tolta la riga da «Che cosa oggi non copre») e di `fn_guard_livello`; guida
  `architettura-permessi-e-autorizzazioni` (§3, §6.1, §7.3).
* `vendite.fn_componi_numero_documento` (verifica del 2026-12-21): ha lo stesso difetto di G-4, sul numero dei
  documenti. Il progressivo si completa con `lpad`, che taglia le cifre oltre `lunghezza_numero` del registro. La
  chiama solo `vendite.fn_assegna_numero_documento`. **Domanda per Tid**: si ferma come il generatore dei codici, e in
  quale giro? *Proposta della sessione DB:* si ferma con un errore, come i codici, ed è il primo giro della ripresa:
  un numero doppio su un documento fiscale è il danno più serio dei tre. ✅ Accolta (Tid, 2026-12-21), scritta in
  `20261221-40`, applicata il 2026-12-22: `vendite.fn_assegna_numero_documento`, l'unica che compone, si ferma prima di comporre
  con `E_NUMERO_DOCUMENTO_CIFRE_ESAURITE` (TECNICO, messaggio 1740), come `script.fn_generate_codice`. La composizione
  resta pura. Il COMMENT si riscrive: diceva `SECURITY DEFINER`, la funzione è INVOKER. pgTAP nuovo
  `vendite/test-numero-documento-cifre-esaurite-v1` (5 casi, tre rossi senza il changeSet); 70 pgTAP vicini identici
  con e senza, dal proprietario; `test-commesse-emittente-invariante-v1` e `test-documenti-numerazione-trasloco-v1`
  non aprono con `BEGIN` e li vede solo il runner. La fattura non passa di qui: tiene il progressivo nudo.
* ✅ **Accolta da Tid** (2026-12-21), nata dal giro qui sopra: un registro che ha finito le cifre **non aveva via
  d'uscita**. La forma di un registro che ha già numerato non si cambia (`E_REGISTRO_FORMA_NUMERO_IMMUTABILE`), e per
  DDT, ordini, resi, commesse e distinte il registro è uno solo per azienda e utility. Una serie nuova riparte da 1 ma
  la serie non entra nella stringa, quindi ripete i numeri. *Proposta della sessione DB:* ammettere sul registro usato
  **solo l'aumento** di `lunghezza_numero`. I numeri nuovi hanno una cifra in più e non possono uguagliare i vecchi, se
  prefisso, suffisso e anno restano. Scritta in `20261221-41` e `-42`, applicata il 2026-12-22: la regola sta nella check
  `script.fn_check_registro_forma_modificabile`, che riceve in coda le cifre nuove (`DEFAULT NULL`, `DROP` + `CREATE`,
  privilegi e attributi identici, provato); il guard gliele passa solo quando sono l'unica cosa della forma che cambia.
  Il messaggio di `E_REGISTRO_FORMA_NUMERO_IMMUTABILE` dice che le cifre si aumentano. Verificato prima: il controllo
  della commessa (`test-commessa-chiave-numerazione-v1`, test 3) guardava solo i codici a nove cifre, e un registro
  allungato ne avrebbe escluso i codici nuovi in silenzio: ora guarda nove cifre o più. I tre controlli della forma in
  `test-documenti-numerazione-trasloco-v1` guardano il documento che creano, con le cifre di adesso, e restano validi.
  `test-registro-forma-numero-immutabile-v1` ha cinque casi in più (13). Undici pgTAP vicini identici con e senza.
* Nato dalla verifica critica del giro qui sopra (2026-12-21): la tabella dei contatori si lascia abbassare e
  cancellare, e il motore da solo non lo fa mai. Va in un brief suo,
  [brief-db-contatori-non-arretrano](../work-done/2026/brief-db-contatori-non-arretrano.md), chiuso il 2026-12-22.
* ✅ `fn_check_listino_cambiabile`: motivi senza `reason_key`, come D-3; scritto nello stesso giro (`20261221-29`).
* La ricerca (`fn_search_soggetti_universale`, `fn_search_stradario`): `%` e `_` del termine fanno da jolly; va con F-1.
* D-21, più largo del censimento: **nessuna** delle quattro copie del guard del prezzo in attesa blocca
  `listino_versione_id`, `listino_riga_id` e `prezzo_resolver_context`. ✅ Chiuso con `20261221-35` e `-36`, applicati il
  2026-12-21 (§4.4).
* EH-1 ha una gemella fuori da `script` (verifica del 2026-12-20): la madre `anagrafiche.fn_annulla_movimento_titolo_iva`
  solleva ancora `E_TITOLO_IVA_ANNULLO_INCOERENTE` nei suoi due guard di parametro (id assente o non positivo, motivo
  vuoto), prima di chiamare la check. Q-S-21 nomina solo la check: estendere la decisione alla madre lo dice Tid. ✅ Accolta la proposta (Tid, 2026-12-21). *Proposta della sessione DB:* sì, la
  madre usa l'errore di parametro come la check; il rifiuto resta, cambia il codice, e la ricaduta sul BE va nel §7. Il
  catalogo è allineato a ciò che il codice fa oggi.
  ⚠️ **Superata il 2026-12-22, prima di scrivere** (Tid). La proposta, e prima ancora Q-S-21, contraddicono la guida
  [Messaggi di Errore](../../guide/Messaggi-di-Errore-e-Generazione-Log.md) §«⛔ E nella seconda riga NON si riusa
  `E_PARAMETRO_INVALIDO`» (D11): un guard che scatta solo per un chiamante rotto vuole un codice proprio, `TECNICO`
  (500), e `E_PARAMETRO_INVALIDO` è un debito `DATO_ERRATO` (400) che non si riusa. Q-S-21 non l'aveva confrontata:
  `scripts/guide_coinvolte.py` sugli oggetti dà solo `iva-risolutore-di-riga`, perché la guida degli errori nomina la
  regola e non le funzioni. Tutti e due i guard scattano solo per un chiamante rotto: il BE chiede il motivo e verifica
  che il movimento sia del titolo prima di chiamare la madre (`titoli_iva_service.annulla_movimento`, letto il
  2026-12-22). ✅ **Decisione di Tid (2026-12-22):** nasce `E_TITOLO_IVA_ANNULLO_NON_INVOCABILE`, `TECNICO`, il
  codice di invocazione dell'annullo, come ogni madre del plafond ha il suo (`E_TITOLO_IVA_CONSUMO_NON_INVOCABILE`,
  `E_TITOLO_IVA_RESTITUZIONE_NON_INVOCABILE`). Lo sollevano i due guard della madre **e** quello della check, che
  esce da `E_PARAMETRO_INVALIDO` con un changeSet nuovo: Q-S-21 è rivista. `E_TITOLO_IVA_ANNULLO_INCOERENTE` resta
  alla sola coerenza della riga di annullo. Ricaduta sul BE nel §7.

### 8.3 Presidi deboli: F-3 (chiuso nel giro 1b)

* ✅ Il test di F-3 fissava il testo grezzo del RAISE: ora chiede il codice (giro 1b, 2026-12-21).

### 9-bis. L'analisi critica del piano (2026-12-20)

Chiesta da Tid il 2026-12-20, dopo la chiusura del giro 0. Ha riletto brief, allegato e storia e ha verificato alcuni
punti sulla doc auto-generata, sul catalogo di dbdev e nel repo. Il censimento ha retto; il piano dei giri aveva
cinque difetti, corretti lo stesso giorno:

1. **Scoperte verificate senza un giro.** A2-2 stava in §3.1 e in nessun giro. Le decisioni già accolte (Q-S-3, Q-S-5,
   Q-S-7, Q-S-8, Q-S-9, Q-S-10, Q-S-12) non avevano una fase. A1-3, A2-3, C1-2, C1-4, D-7, EH-2, F-2, F-3, F-4 e G-2,
   verificati nell'allegato, non comparivano nel brief. Corretto con la mappa del §4.6 e col giro 1b (§4.2).
2. **Il giro 1 «senza decisioni» ne conteneva.** EH-1 e C1-1 avevano due strade ciascuno (ora Q-S-21 e Q-S-22);
   G-3/G-4 rimandavano a Q-S-12 come se fosse aperta; D-3 non diceva chi cambia per primo; le quattro voci del §8.1
   con «stesso giro» non erano nell'elenco.
3. **L'elenco dei morti contraddiceva Q-S-9.** Le due `*_as_of`, il subentro e il conto predefinito stavano ancora fra
   gli oggetti da ritirare. Corretto nel §3.4, diviso in «si ritirano» e «restano».
4. **Ricadute BE mancanti.** Q-S-1 ed EH-1 hanno lettori nel backend che il §7 non nominava; il ritiro del registro
   non citava la decisione che lo aveva creato.
5. **Domande non ancora decidibili.** Q-S-15 e Q-S-18 chiedevano a Tid ciò che un censimento in sola lettura poteva
   dire. Fatti (§5.1). Q-S-14 aveva una proposta che urta la cascata della FK.

Ciò che l'analisi **non** ha fatto: non ha rieseguito le verifiche «dell'agente» dei rapporti, non ha lanciato pgTAP,
non ha censito chi scrive sui componenti col prezzo in attesa (è il primo passo del giro di D-21, §4.4).
