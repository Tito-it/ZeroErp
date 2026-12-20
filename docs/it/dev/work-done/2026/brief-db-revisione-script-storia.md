# Brief DB — Revisione dello schema `script`: archivio dei giri chiusi

> **Ultima revisione: 2026-12-20.** Archivio dei giri chiusi del brief di revisione dello schema `script`, aperto il
> 2026-12-20. Il documento vivo, con chi riparte, il piano a spunta, il censimento dei difetti (§1, §3), i lavori
> proposti (§4), le decisioni (§5) e ciò che il giro 0 ha lasciato aperto (§8), è
> [brief-db-revisione-script.md](../../work-in-progress/brief-db-revisione-script.md); i rapporti delle nove aree sono
> nel suo allegato [brief-db-revisione-script-censimento.md](../../work-in-progress/brief-db-revisione-script-censimento.md).
> Qui, con la **numerazione originale**, perché le pagine e gli altri documenti citano i paragrafi: la forma della
> documentazione com'era al censimento (§2), la doc falsa da correggere (§3.2), le guide non coerenti (§3.6), le
> verifiche della sessione che coordina (§3.7), EH-12 (§4.1), come si è fatto il giro 0 (§6) e il giro 0 area per area
> (§8), più i COMMENT rimasti indietro raccolti dai resoconti delle aree, per il giro dei metadati (§9).
> Spostato dal documento vivo il 2026-12-20 (Tid), senza riscrivere il contenuto: i numeri dentro sono fatti datati, e i
> rimandi a §0, §1, §3.1, §3.3-§3.5, §4.2-§4.5, §5 e §7 sono al documento vivo.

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
| 2 | ✅ Tid | EH-12: il preambolo comune va in un BB nel giro della mail, prima dell'apply; nota scritta in testa a [brief-db-email-documenti-stampati](../../work-in-progress/brief-db-email-documenti-stampati.md) (2026-12-20) | §4.1 | — |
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
(`20_code/script/20261219-28`, `-29`, giro di [brief-db-email-documenti-stampati](../../work-in-progress/brief-db-email-documenti-stampati.md)).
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
[brief-db-email-documenti-stampati](../../work-in-progress/brief-db-email-documenti-stampati.md). La scelta della colonna dell'emittente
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
