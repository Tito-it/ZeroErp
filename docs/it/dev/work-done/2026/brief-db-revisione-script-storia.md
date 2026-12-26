# Brief DB — Revisione dello schema `script`: archivio dei giri chiusi

> **Ultima revisione: 2026-12-26.** Archivio dei giri chiusi del brief di revisione dello schema `script`, aperto il
> 2026-12-20. Il documento vivo, con chi riparte, il piano a spunta, i lavori ancora da fare e le decisioni da
> costruire, è [brief-db-revisione-script.md](../../work-in-progress/brief-db-revisione-script.md); i rapporti delle nove
> aree sono nel suo allegato [brief-db-revisione-script-censimento.md](../../work-in-progress/brief-db-revisione-script-censimento.md).
> Quattro spostamenti, tutti di Tid e senza riscrivere il contenuto: i numeri dentro sono fatti datati.
> * **Il 2026-12-20**, in testa: la forma della documentazione com'era al censimento (§2), la doc falsa da correggere
>   (§3.2), le guide non coerenti (§3.6), le verifiche della sessione che coordina (§3.7), EH-12 (§4.1), come si è
>   fatto il giro 0 (§6) e il giro 0 area per area (§8), più i COMMENT rimasti indietro, per il giro dei metadati (§9).
> * **Il 2026-12-22**, in fondo, in «Spostato dal documento vivo il 2026-12-22»: il piano com'era (§0), il racconto e
>   le righe chiuse di «Chi riparte», le guide verificate dei giri chiusi, i difetti più gravi (§3.1), i ritirati
>   (§3.4), i giri 1a e 1b (§4.2), l'esito dei ritiri (§4.3), D-21 (§4.4), Q-S-23 (§4.5), la mappa (§4.6), le decisioni
>   (§5), il censimento di Q-S-15 (§5.1), le richieste al BE fatte (§7), i difetti nuovi (§8.1) e l'analisi critica
>   del piano (§9-bis, perché il §9 qui è già dei COMMENT).
> * **Il 2026-12-24**, in fondo, in «Spostato dal documento vivo il 2026-12-24»: il racconto e le righe chiuse
>   di «Chi riparte», le spunte chiuse della fase 5 (§0), le righe chiuse del §3.3, i quattro giri delle sedi
>   uniche (§4.4), le righe chiuse del §4.5, del §4.6 e del §5, Q-S-18 (§5.1, §5.2), il passo 1 di Q-S-1 (§5.3)
>   e le richieste al BE/FE con l'esito del loro giro (§7).
> * **Il 2026-12-26**, in fondo, in «Spostato dal documento vivo il 2026-12-26»: il racconto e le righe di «Chi
>   riparte», le spunte (§0), le righe chiuse del §3.3, i §3.6, §4.3 … §4.6 e §5 com'erano, i giri chiusi di Q-S-1
>   passo 3 con B-12 (§5.4), Q-S-2 (§5.5), Q-S-11 (§5.6) e Q-S-6 (§5.7), e le richieste al BE/FE con Q-S-13 (§7).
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

## Spostato dal documento vivo il 2026-12-24

Su richiesta di Tid, alla ripresa del passo 3 di Q-S-1: i giri chiusi fra il 2026-12-22 e il 2026-12-24 escono
dal documento vivo. I pezzi sono quelli del documento vivo, non riscritti: «non committato» e «riparte Tid»
dicono lo stato del giorno in cui sono stati scritti. Tutto ciò che qui è dato per fatto è committato.

### «Chi riparte» com'era al 2026-12-24: il racconto dei giri chiusi

**Il team BE/FE
ha fatto le richieste aperte del §7** (sessione `dev/backend-tid`, 2026-12-23; dettaglio al §7 «Esito del giro
BE/FE»): il passo 2 di Q-S-1, il nome nuovo del confronto fra livelli, la sede della catena d'area, le policy
d'errore rigenerate coi ripieghi, D-21 col ritiro di `purge_componenti_riga`, le cifre in aumento nel drawer del
registro. **Il 2026-12-24** il BE ha chiuso la sua metà di B-12 (il filtro resta, sulla funzione del perimetro: §7
«Esito», non committato) e ha censito i numeri di lunghezze diverse, che hanno un brief loro
([brief-db-progressivo-numerico-sui-documenti](brief-db-progressivo-numerico-sui-documenti.md)). Torna a Tid
Q-S-13 (il censimento non trova chi accende l'interruttore). **Alla sessione DB resta il ritiro di
`script.fn_check_ba_visible_for_emittenti`** (riga 5-nonies). Il racconto qui sotto è quello del lato DB, fino
all'apply del passo 1.

**Il giro delle check, C2-8, C2-9, C2-11, è chiuso e committato (`20261222-09` … `-27`, `5c285271d`, PR #537). Il giro
dopo, C2-10 (i motivi delegati, con due BB nuovi) coi due residui del giro delle check, è scritto e provato sullo
scratch (`20261222-28` … `-36`, §4.4, 2026-12-22; D-C10-1 … 3 accolte da Tid), verificato (`/verifica-db`,
2026-12-23: un test in più; poi, su decisione di Tid, il seriale fuori posto esce dal BB nel `-33`), applicato da Tid
su dbdev, pgTAP verdi col runner, doc rigenerata e committato (2026-12-23, `cc3c514b6`). Il giro dopo, le sedi
uniche del catalogo delle sorgenti e delle anagrafiche (Q-S-5, Q-S-8, EH-2, Q-S-10, F-13, F-19), ha il via di Tid ed
è censito e analizzato sul catalogo di dbdev (2026-12-23, §4.4); Tid ha accolto D-SU-1 … D-SU-6 come proposte e dato
il range `20261223-01` … `-30` (2026-12-23). Il giro è scritto e provato sullo scratch, rollback compresa
(`20261223-01` … `-19`, il CSV e il caricatore delle sorgenti, sette pgTAP nuovi o estesi, pagine e guide; §4.4,
2026-12-23), verificato (2026-12-23, §4.4 «Esito della verifica critica»: prova e rollback confermate; V-1 decisa da
Tid, strada b, e scritta nel `-05`), **applicato da Tid su dbdev, pgTAP verdi col runner e doc rigenerata
(2026-12-23)** e committato lo stesso giorno, su richiesta di Tid; gli scheletri `-20` … `-30` sono tolti e i numeri
tornano liberi. Quel giro è chiuso. **Il giro dopo, le righe del §3.3 senza giro (A1-11, A1-12, A2-9, C1-B4 con D-25,
G-30), ha il via di Tid ed è censito e analizzato in sola lettura (2026-12-23, §4.4); Tid ha accolto D-SP-1 … D-SP-4
come proposte e dato il range `20261223-41` … `-60` (2026-12-23). Il giro è scritto e provato sullo scratch, rollback
compresa (`20261223-41` … `-57`, tre pgTAP nuovi e quattro ritoccati, pagine e guida dei permessi; §4.4 «Esito»,
2026-12-23). G-30 resta fuori, dentro Q-S-17. Verificato (`/verifica-db`, 2026-12-23, §4.4 «Esito della verifica
critica»): prova confermata, due COMMENT che nominavano ancora il nome ritirato corretti con `20261223-58` e `-59`.
Le tre cose da guardare (§4.4 «Esito»: il ripiego di D-25 è un BB a sé, la misura del lettore generico, il limite
del test di A2-9) Tid le ha viste, ok (2026-12-23), e il caso di A2-9 ora è costruito (`20261223-60`). **Applicato
da Tid su dbdev (`20261223-41` … `-60`), pgTAP verdi col runner, doc rigenerata e committato (2026-12-23), su
richiesta di Tid. Quel giro è chiuso. Il BE ha la richiesta del nome nuovo (§7): finché non la fa, il pannello del
profilo di reparto è rotto.**

**Da dove si riparte.** Il resto della riga 5, prima tutto il DB e poi il BE (Tid, 2026-12-21), nell'ordine del §0.
La prima voce che non aspetta nessuno è **Q-S-18** (l'esecuzione delle trigger function DEFINER tolta
all'applicazione, nei nove schemi, dal loop dei grant: il censimento è al §5.1): parte la sessione DB, col via di
Tid, da censimento e analisi. **Ripresa il 2026-12-23: censita di nuovo sul catalogo di dbdev e analizzata in sola
lettura (§5.2). Tid ha accolto D-TF-1 e D-TF-2 come proposte e dato il range `20261223-76` … `-81` (2026-12-23). Il
giro è scritto e provato sullo scratch, rollback e mutazioni comprese (`20261223-76`, il loop, il provisioning, un
pgTAP nuovo, linee guida e due pagine; §5.2 «Esito»). Verifica critica fatta il 2026-12-23 (`/verifica-db`,
§5.2 «Esito della verifica critica»: una correzione alle linee guida dei trigger; il range da `-77` in poi è
libero, Tid 2026-12-23). Applicato da Tid, pgTAP verdi col runner, doc rigenerata (Tid, 2026-12-23; §5.2 «Dopo
l'apply») e committato su richiesta di Tid (2026-12-23), coi soli file di questo giro. Quel giro è chiuso.
Riparte la sessione DB, col via di Tid, dalla voce successiva del §0: Q-S-1, il cui primo passo è del DB (il BB
nasce accanto agli adattatori, poi il BE passa al BB, poi il DB ritira: §7), oppure, se Tid la rimanda, la misura
di Q-S-2. Ripresa il 2026-12-23: Q-S-1 è censita di nuovo sul catalogo di dbdev e analizzata in sola lettura
(§5.3). Tid ha accolto D-PE-1, D-PE-2, D-PE-3 e D-PE-5; D-PE-4 è rivista, dentro il giro; il via e il range
(da `20261223-77`) li ha dati Tid (2026-12-23). Il passo 1 è scritto e provato sullo scratch: `20261223-77` …
`-86`, non applicato né committato (§5.3 «Esito del passo 1»). Verifica critica fatta il 2026-12-23 (`/verifica-db`,
sessione nuova, §5.3 «Verifica critica del passo 1»): riprovato, nessun difetto nei changeSet, il test 16 del BB
ora vede anche le `BEGIN ATOMIC`. Applicato da Tid, pgTAP verdi col runner, doc rigenerata e committato su
richiesta di Tid, coi soli file di questo giro (2026-12-23, §5.3 «Dopo l'apply»). Il passo 1 è chiuso. Ora tocca
al team BE: la richiesta del passo 2 è al §7, voce Q-S-1, con l'elenco chiuso. Il passo 3 (DB) riparte quando il
BE ha fatto, col via di Tid.** Delle righe del §3.3
restano tre, e nessuna è un giro da aprire adesso: A1-1 la decide Tid, C1-1 aspetta il modello di `target_table`,
G-30 si fa dentro Q-S-17. Il
team FE ha la richiesta delle cifre in aumento (§7), il team BE la rigenerazione delle policy d'errore per
`E_NUMERO_DOCUMENTO_CIFRE_ESAURITE`, per `E_TITOLO_IVA_ANNULLO_NON_INVOCABILE` e per i due testi di D-21, con le righe
di fallback (§7).** Le righe chiuse della tabella e il racconto dei giri chiusi sono nell'archivio
([storia](../work-done/2026/brief-db-revisione-script-storia.md), §«Spostato dal documento vivo il 2026-12-22»).

### «Chi riparte» com'era al 2026-12-24: le righe chiuse

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 5 | sessione DB, poi Tid | Building block e sedi uniche, nell'ordine della sessione DB, prima tutto il DB e poi il BE (Tid, 2026-12-21). Il giro delle check, C2-8, C2-9, C2-11, è chiuso e committato (2026-12-22); C2-10 coi due residui è chiuso (`20261222-28` … `-36`, applicato, verde, doc rigenerata e committato il 2026-12-23). Il giro delle sedi uniche di sorgenti e anagrafiche è scritto, verificato, applicato, verde col runner, con la doc rigenerata e committato (`20261223-01` … `-19`, 2026-12-23). Il giro delle righe del §3.3 (A1-11, A1-12, A2-9, C1-B4 con D-25) è scritto, verificato, applicato, verde col runner, con la doc rigenerata e committato (`20261223-41` … `-60`, 2026-12-23); G-30 va dentro Q-S-17. Q-S-18 è scritta, verificata, applicata, verde col runner e con la doc rigenerata (`20261223-76`, 2026-12-23, §5.2), e committata (2026-12-23): giro chiuso; Q-S-1 è la voce successiva, primo passo del DB: censita e analizzata il 2026-12-23 (§5.3), passo 1 scritto, verificato, applicato, verde col runner, con la doc rigenerata e committato (`20261223-77` … `-86`, 2026-12-23): chiuso | §4.4, §5.2, §5.3, fase 5 | ~~Team BE: il passo 2 di Q-S-1 (§7)~~ fatto il 2026-12-23, committato (`387e179b6`). Passo 3 censito e analizzato il 2026-12-24 (§5.4). Tid: D-P3-1 … D-P3-4, il via e il range |
| 5-quater | team BE/FE | Le cifre in aumento nel drawer del registro, la chiave i18n del blocco, le policy d'errore rigenerate. ✅ Fatto il 2026-12-23 (§7 «Esito del giro BE/FE»), committato (`387e179b6`) | §7 | niente |
| 5-septies | team BE | `E_TITOLO_IVA_ANNULLO_NON_INVOCABILE`: policy rigenerate e una riga di fallback. ✅ Fatto il 2026-12-23, committato (`387e179b6`) | §7 | niente |
| 5-octies | team BE | D-21: le policy rigenerate, i due testi di ripiego (`E_DOC_COMPONENTE_OBBLIGATORIO`, `E_COMPONENTE_PREZZO_PENDENTE`), il ritiro di `purge_componenti_riga`. Mancava nella tabella: al 2026-12-22 nel backend non è fatta. ✅ Fatto il 2026-12-23, committato (`387e179b6`) | §7 | niente |
| 5-nonies | sessione DB | B-12: il ritiro di `script.fn_check_ba_visible_for_emittenti`, che nel backend non ha più chiamanti (presidio `test_scope_ba_delega_alla_fn`, test 3), col suo pgTAP e la pagina `manual/`. Censito il 2026-12-24 insieme al passo 3 di Q-S-1 (D-P3-1: un giro solo) | §5.4; §7 «Esito», B-12 | ~~il commit del giro BE del 2026-12-24~~ fatto (`387e179b6`). Tid: il via e il range |

### 0. Il piano a spunta: le voci della fase 5 chiuse al 2026-12-24

Il passo 3 di Q-S-1, aperto, resta nel documento vivo.

  * [ ] Le altre sedi uniche del §3.3
    * [x] Le copie nelle check dei documenti, C2-8, C2-9, C2-11 (§4.4): censito, piano, range, scritto, provato,
      pagine e guida, verifica critica, applicato da Tid, pgTAP verdi col runner, doc rigenerata (2026-12-22)
    * [x] C2-10, i motivi delegati, coi due residui del giro delle check (i lettori del listino che chiamano il BB a
      un argomento dentro un filtro; il COMMENT di `script.fn_raise_primo_motivo_se_presente`, che dice che tace su un
      non-array mentre il corpo solleva 22023), in un giro solo (§4.4)
      * [x] Censito e analizzato sul catalogo di dbdev, in sola lettura; piano e scelte per Tid (2026-12-22)
      * [x] Il via, il range `20261222-28` … `-36` e D-C10-1 … 3 accolte da Tid (2026-12-22)
      * [x] Scritto, provato sullo scratch, pagine e guide (2026-12-22)
      * [x] Verifica critica (2026-12-23)
      * [x] Applicato da Tid, pgTAP verdi col runner, doc rigenerata, committato (2026-12-23)
    * [x] Le sedi uniche del catalogo delle sorgenti e delle anagrafiche: Q-S-5, Q-S-8, EH-2 (lotto A), Q-S-10, F-13,
      F-19 (lotto B), in un giro solo (§4.4)
      * [x] Il via di Tid al giro, dal censimento (2026-12-23)
      * [x] Censito e analizzato sul catalogo di dbdev, in sola lettura; piano e scelte per Tid (2026-12-23)
      * [x] Il range `20261223-01` … `-30` e D-SU-1 … D-SU-6 accolte da Tid come proposte; range occupato con
        trenta scheletri senza changeSet (2026-12-23)
      * [x] Lotto A scritto, provato sullo scratch, pagine e guide (2026-12-23)
        * [x] Q-S-5 e Q-S-8: `20261223-01` … `-05`, il CSV e il caricatore delle sorgenti, i pgTAP; provati sullo
          scratch (2026-12-23)
        * [x] EH-2: `20261223-06` (il costruttore con l'articolo, i sette dipendenti rimpiazzati sul posto) e `-07`
          (chi passa l'articolo); provati sullo scratch, rollback compresa (2026-12-23)
        * [x] Pagine `manual/` (sei) e le guide `sorgente-polimorfa`, `modello-documento-di-vendita`,
          `gestione-commesse` (2026-12-23)
      * [x] Lotto B scritto, provato sullo scratch, pagine e guide (2026-12-23)
        * [x] Q-S-10 (`20261223-08` … `-13`), F-13 (`-14`, `-15`), F-19 (`-16` … `-19`) coi loro pgTAP; provati
          sullo scratch, rollback compresa (2026-12-23)
        * [x] Pagine `manual/` (undici, più tre nuove), la nota di dominio del contatto predefinito e la guida
          `configurazione-e-gestione-parametri` (2026-12-23)
      * [x] Verifica critica (2026-12-23): prova e rollback confermate; aperta V-1 per Tid (§4.4)
      * [x] V-1 decisa da Tid, strada (b), e il `-05` allineato: la funzione giudica la FK a ogni chiamata;
        caso 18 in `config/test-sorgenti-livelli-v1`, riprovato sullo scratch (2026-12-23)
      * [x] Applicato da Tid su dbdev (`databasechangelog`: `20261223-01` … `-19` `EXECUTED`), pgTAP verdi col
        runner, doc rigenerata (2026-12-23)
      * [x] Tolti gli undici scheletri `20261223-20` … `-30`: i numeri tornano liberi (2026-12-23)
      * [x] Committato, su richiesta di Tid, da un indice privato: solo i file del giro (2026-12-23)
    * [ ] Le righe del §3.3 che non hanno ancora un giro: A1 (la catena d'area; «il livello arriva al minimo»), A2-9,
      C1 (`fn_get_stato_testata_documento`), G (il messaggio nella lingua di sessione), A1-1 (lo decide Tid), C1-1
      (quando si decide il modello di `target_table`)
      * [x] Il via di Tid alla ripresa (2026-12-23)
      * [x] Censito e analizzato sul catalogo di dbdev, in sola lettura; piano e scelte D-SP-1 … D-SP-4 per Tid
        (§4.4, 2026-12-23)
      * [x] Le scelte di Tid e il range: D-SP-1 … D-SP-4 accolte, `20261223-41` … `-60` (2026-12-23)
      * [x] Scritto, provato sullo scratch (rollback e mutazione comprese), pagine e guida dei permessi
        (`20261223-41` … `-57`, 2026-12-23; G-30 fuori, dentro Q-S-17)
      * [x] Verifica critica (2026-12-23): `20261223-58` e `-59`, i due COMMENT rimasti sul nome ritirato; riprovato
        sullo scratch
      * [x] Applicato da Tid su dbdev (`20261223-41` … `-60`), pgTAP verdi col runner, doc rigenerata; committato su
        richiesta di Tid (2026-12-23). Gli scheletri non ci sono più: `-58` … `-60` sono changeSet della verifica
      * [ ] Restano fuori dal giro: A1-1 (la decide Tid), C1-1 (aspetta il modello di `target_table`), G-30 (dentro
        Q-S-17)
  * [ ] Q-S-1: il BB del perimetro, i 13 adattatori vivi, il registro (dopo la richiesta al BE, §7)
    * [x] Censita di nuovo e analizzata sul catalogo di dbdev, in sola lettura; piano in tre passi e scelte
      D-PE-1 … D-PE-5 per Tid (§5.3, 2026-12-23)
    * [x] Le scelte di Tid: D-PE-1, D-PE-2, D-PE-3, D-PE-5 accolte; D-PE-4 rivista, gli involucri `COALESCE`
      escono dentro il giro (2026-12-23)
    * [x] Il via e il range, da `20261223-77` (Tid, 2026-12-23)
    * [x] Passo 1 (DB): il BB, i due presidi estesi, i chiamanti del DB sul BB, il ritiro degli adattatori che il
      BE non chiama (2026-12-23)
      * [x] Scritto e provato sullo scratch: `20261223-77` … `-86`, il pgTAP del BB, i due presidi con la prova
        in rosso, pagine e guide (2026-12-23, §5.3 «Esito del passo 1»)
      * [x] Verifica critica (`/verifica-db`, sessione nuova, 2026-12-23, §5.3 «Verifica critica del passo 1»)
      * [x] Apply, suite col runner, doc autogenerata (Tid, 2026-12-23)
      * [x] Commit, su richiesta di Tid (2026-12-23)
    * [x] Passo 2 (BE): `via_sr` nel repository dei pagamenti e i due modelli del registro (§7; fatto il
      2026-12-23, committato in `387e179b6`)
  * [x] Q-S-18: l'esecuzione delle trigger function DEFINER tolta all'app, nei nove schemi, dal loop dei grant
    * [x] Il via di Tid alla ripresa, senza YAML (2026-12-23)
    * [x] Censito di nuovo e analizzato sul catalogo di dbdev, in sola lettura; piano e scelte D-TF-1, D-TF-2 per
      Tid (§5.2, 2026-12-23)
    * [x] Le scelte di Tid e il range: D-TF-1 e D-TF-2 accolte, `20261223-76` … `-81`, occupato coi segnaposto
      (2026-12-23)
    * [x] Scritto e provato sullo scratch, rollback e mutazioni comprese: il forward `20261223-76`, il loop, il
      provisioning, il pgTAP di postura, linee guida SQL §11.8 e dei trigger, due pagine `manual/` (2026-12-23)
    * [x] Verifica critica (2026-12-23, §5.2 «Esito della verifica critica»)
    * [x] Applicato da Tid, pgTAP verdi col runner, doc rigenerata (Tid, 2026-12-23)
    * [x] Committato su richiesta di Tid, coi soli file del giro (2026-12-23)

### 3.3 Duplicati e candidati building block: le righe chiuse fra il 2026-12-22 e il 2026-12-23

| Id | La regola | Dove sta | Proposta |
| --- | --- | --- | --- |
| A1 | la catena d'area | `fn_resolve_livello_area` e ricopiata in `fn_get_user_permissions_map` | un BB `fn_get_permessi_effettivi_aree`, gemello di azioni e oggetti. **Scritto** (`20261223-41` … `-44`, 2026-12-23) |
| A1 | «il livello arriva al minimo» | `fn_area_consente_azione` e inline nei due guard di livello | una sede. **Scritto** (`20261223-45` … `-51`, 2026-12-23): `fn_livello_arriva_al_minimo`, il nome vecchio ritirato |
| A2-9 | quale veste si guarda | tre ordinamenti diversi (`fn_veste_di_riferimento`, `fn_get_auth_user_id_for_risorsa_umana`, `fn_denominazione_della_credenziale`) | una regola **Scritto** per `fn_get_auth_user_id_for_risorsa_umana` (`20261223-52`, 2026-12-23); `fn_denominazione_della_credenziale` ha un ordine suo dichiarato e non è una copia |
| C1 | lo stato della testata | `fn_get_stato_testata_documento` ricopia la mappa di `fn_doc_stato_modello` per 7 testate | leggerla dal modello |
| C2-8 | i motivi del lotto | `fn_check_lotto_annullabile` e `_riportabile_a_draft`: quattro motivi su cinque copiati | in `fn_check_lotto_fatture_pre_fiscali` |
| C2-9 | sollevare il primo motivo | a mano in 5 consumatori, accanto a `fn_raise_primo_motivo_se_presente` | il BB esistente |
| C2-10 | rietichettare i motivi di una check primitiva | 10 copie | un BB |
| C2-11 | «validità finita» | inline in 4 corpi, accanto a `fn_validita_finita` | il BB esistente |
| EH-13 | righe e FK delle sorgenti | `fn_get_testata_id_di_riga` scrive a mano ciò che `config.sorgenti` dichiara | Q-S-8 |
| F-13 | lo snapshot dell'indirizzo | due gemelle `fn_snapshot_indirizzo*` | una sede |
| F-14 | il «proposto da parametro» | tre copie fra `script` e `anagrafiche` | Q-S-10 |
| F-19 | il contatto predefinito | la stessa query in tre punti | una sede |

### 4.4 Building block e sedi uniche: i quattro giri chiusi fra il 2026-12-22 e il 2026-12-23

* ✅ **Le copie nelle check dei documenti: C2-8, C2-9, C2-11** (analisi del 2026-12-22, in sola lettura sul catalogo di
  dbdev; scritto, provato, verificato, applicato da Tid, pgTAP verdi col runner e doc rigenerata lo stesso giorno). Il primo giro delle sedi uniche che scelgo: è
  tutto DB, non cambia nessun contratto letto dal BE, e i BB ci sono già quasi tutti. C2-10 (i motivi rietichettati di
  bolla, reso e documenti interni, BB nuovo) va nel giro dopo: tocca altre check e un'altra famiglia di codici.

  **Che cosa esiste già**:

  | Oggetto | Che cosa garantisce | Chi lo prova |
  | --- | --- | --- |
  | `script.fn_raise_primo_motivo_se_presente` | solleva il primo motivo coi suoi `valori`, e l'elenco intero nel contesto | `script/test-rubinetto-primo-motivo-v1.sql` |
  | `dbops.vw_punti_primo_motivo` | i siti che sollevano il primo motivo a mano; quelli la cui check non emette `valori` sono il debito | stesso test, caso 4: soglia 6, «può solo calare» |
  | `script.fn_validita_finita` | la fine c'è ed è passata alla data operativa | i pgTAP del listino; il COMMENT la limita alle versioni di listino |
  | `script.fn_check_fatture_con_rettifiche`, `_con_plafond_consumato` | i motivi delegati delle tre porte di reset | i pgTAP dei reset |

  **Il fatto** (catalogo di dbdev, 2026-12-22). Il debito della vista sono quattro verbi, tutti su check senza `valori`:
  `vendite.fn_annulla_lotto_da_draft`, `fn_riporta_lotto_a_draft`, `fn_elimina_fattura_da_lotto`,
  `fn_riporta_attivita_da_emettere`. Compongono la frase dal `dettaglio` del primo motivo. Il quinto sito di C2-9, il
  guard dell'annullo del preventivo, è passato all'helper nel giro 1a (`20261220-09`). Un sesto fa lo stesso gesto con
  il codice scritto a mano: `vendite.fn_cleanup_fatture_by_ids`, sui motivi di rettifiche e plafond. Le due check del
  lotto ripetono i motivi 3-5 (numerate, rettifiche, plafond) e differiscono solo nel motivo 1; la sede che si dichiara
  «i motivi sul versante fatture», `fn_check_lotto_fatture_pre_fiscali`, ne ha uno solo. Il «validità finita» è
  scritto a mano in `fn_check_preventivo_accettabile`, `fn_check_preventivo_emettibile`,
  `vendite.fn_chiudi_preventivi_scaduti` e `vendite.fn_cessa_contratti_scaduti`.

  **Che cosa si fa**:

  1. **C2-9.** Le check emettono `valori` (il `dettaglio` come testo, che è ciò che la frase riceve oggi):
     `fn_check_lotto_annullabile`, `fn_check_lotto_riportabile_a_draft`, la sede del punto 2,
     `fn_check_fattura_eliminabile_da_lotto`, `fn_check_attivita_riportabile_da_emettere`,
     `fn_check_fatture_con_rettifiche` e `fn_check_fatture_con_plafond_consumato` (le due delegate: senza i loro
     `valori` il motivo delegato uscirebbe col `%s`). I quattro verbi passano a `fn_raise_primo_motivo_se_presente`;
     il bersaglio di `fn_riporta_attivita_da_emettere` passa in `p_context_extra`. Il caso 4 del presidio scende da
     «≤ 6» a «= 0», e la guida degli errori non parla più di sei siti in debito.
  2. **C2-8.** Nasce `script.fn_check_lotto_fatture_demolibili(p_lotto_id)`: i motivi 2-5 di oggi, nello stesso
     ordine. Le due check del lotto tengono il loro motivo 1 e chiamano la sede. `fn_check_lotto_fatture_pre_fiscali`
     non ha altri chiamanti e si ritira nello stesso giro.
  3. **C2-11.** Le quattro sedi chiamano `fn_validita_finita`; il COMMENT del BB perde «per le versioni di listino».
     Nei due job si guarda il piano prima e dopo: il BB è SQL `BEGIN ATOMIC` STABLE, e il filtro deve restare quello
     di oggi.

  **Scelte della sessione** (entrate con l'apply di Tid, 2026-12-22):

  * `fn_cleanup_fatture_by_ids` passa anche lei all'helper. La guida dice che il codice letterale vuole
    `fn_log_and_raise_error`, ma qui il letterale è la copia del codice che il motivo porta già: è lo stesso gesto del
    primo motivo. Il contesto (`detail`, `fatture_ids`) resta uguale;
  * il nome nuovo al posto di `fn_check_lotto_fatture_pre_fiscali`: dopo il giro la sede guarda anche numerate,
    rettifiche e plafond, e il nome di oggi direbbe il falso.

  **Comportamento**: stessi codici, stesse frasi, stesso ordine dei motivi. Nel contesto i motivi hanno una chiave in
  più, `valori`. **Garanzie ritirate**: nessuna. **Nessuna richiesta al BE**: i motivi del lotto li legge
  `fn_available_actions_lotto`, la chiave in più non cambia `reason`, `reason_key` e `dettaglio`. Da censire prima di
  scrivere: un lettore applicativo che confronti l'oggetto del motivo per intero.

  **Guide verificate** (`scripts/guide_coinvolte.py` sui 16 oggetti): `fatturazione` (le porte del reset, coi loro
  codici) **coerente**; `gestione-preventivi` (la scadenza è l'ultimo giorno valido, senza data non scade) **coerente**;
  `processi-pgagent-funzionali` (i due job sotto la porta) **coerente**; `Messaggi-di-Errore-e-Generazione-Log`
  §«Due funzioni per sollevare» **indietro** dopo il giro (i sei siti in debito): si aggiorna nello stesso giro.
  Orfani: le check del lotto e delle attività, `fn_validita_finita`, `fn_riporta_attivita_da_emettere`. Sono dettagli
  interni delle porte che la guida della fatturazione descrive; nessuna guida da scrivere.

  **ChangeSet stimati**: 18. Il range lo dà Tid.

  **Scritto** (2026-12-22): `20261222-09` … `-27`, diciannove changeSet. Il diciannovesimo è la forma a due
  argomenti del BB, qui sotto. Il segnaposto vuoto `20261222-28` è tolto a giro chiuso: il numero torna libero.

  | ChangeSet | Che cosa |
  | --- | --- |
  | `-09`, `-10` | nasce `script.fn_validita_finita(date, date)`; la forma a un argomento la chiama con la data operativa, e il COMMENT perde «per le versioni di listino» |
  | `-11` | nasce `script.fn_check_lotto_fatture_demolibili`: non pre-fiscali, numerate, rettifiche, plafond, con `valori` |
  | `-12`, `-13` | le due delegate, rettifiche e plafond, portano `valori` |
  | `-14`, `-15` | le due check del lotto tengono il motivo 1, con `valori`, e chiamano la sede |
  | `-16` | si ritira `script.fn_check_lotto_fatture_pre_fiscali` |
  | `-17`, `-18` | `fn_check_fattura_eliminabile_da_lotto` e `fn_check_attivita_riportabile_da_emettere` portano `valori` |
  | `-19` … `-22` | i quattro verbi sollevano con l'helper; il bersaglio delle attività va in `p_context_extra` |
  | `-23` | `vendite.fn_cleanup_fatture_by_ids` solleva con l'helper, con `detail` e `fatture_ids` nel contesto |
  | `-24`, `-25` | le check d'accettazione e d'emissione del preventivo chiamano il BB |
  | `-26`, `-27` | i due job chiamano la forma a due argomenti con `(SELECT script.fn_data_operativa())` |

  **Una scelta in più, nata scrivendo** (entrata con l'apply di Tid, 2026-12-22): la forma a due argomenti. Il BB a un argomento
  chiama `fn_data_operativa`, che è plpgsql STABLE; incorporato nel filtro di un job, la chiamata passerebbe a ogni
  riga, dove oggi la sottoselezione la calcola una volta (InitPlan, §13.2 delle linee guida). Il piano di dbdev
  (2026-12-22, `fn_chiudi_preventivi_scaduti`) lo conferma: costo stimato da 78 a 490 col BB a un argomento. La forma
  a due riceve il giorno; la regola resta in un punto solo, perché la forma a uno chiama l'altra. Il piano dei due
  job, dopo l'estratto, è quello di oggi.

  **Censimento dei lettori** (2026-12-22, in lettura): nel DB, i chiamanti di ogni check toccata da `pg_depend` e dai
  corpi; nel backend, `vendite_repository.py` legge il primo motivo con `sql_lateral_primo_motivo` (`reason`,
  `reason_key`) e la lista delle attività riportabili passa `motivi` come lista di dizionari; il frontend legge
  `reason`. Nessuno confronta il motivo per intero: **nessuna richiesta al BE**. Nessuna menzione di
  `fn_check_lotto_fatture_pre_fiscali` nei CSV né nel backend.

  **Provato** (scratch, `prova_changeset.py` coi 51 pgTAP dei nomi toccati, 2026-12-22): l'estratto passa per intero.
  Verdi tutti, salvo i rossi che c'erano già e restano identici con e senza l'estratto:
  `test-soglia-congelamento-sede-unica` (2), `test-capability-annulla-aspetto-e-stato-leggibile` (4),
  `test-fn-raise-primo-motivo-se-presente` (1), `test-annullamento-chiude-la-vita` (1), `test-contratto-al-modello` (1),
  `test-note-riga-fattura-dalla-generazione` (1), `test-porta-reset-lotto-e-fondo` (3),
  `test-reset-fattura-plafond-consumato` (1). Sono rossi dello scratch, da rileggere col runner. Dopo l'estratto: una
  firma per nome, due per `fn_validita_finita`, la sede nuova con l'ACL delle sorelle, `SECURITY`, `search_path`, `ROWS`
  e ACL dei corpi ricreati identici al vivo.

  **pgTAP**: nuovo `script/test-check-lotto-motivi-valori-v1.sql` (15: i motivi del lotto e della fattura coi
  `valori` accanto al `dettaglio`, la frase resa dal verbo dell'annullo senza `%s`, la tavola della forma a due
  argomenti, la forma dei due job). `script/test-rubinetto-primo-motivo-v1.sql`: il caso 4 a zero, il 5 da 84 a 89, il
  6 su un testimone costruito in `pg_temp`, perché `fn_cleanup_fatture_by_ids` non è più l'esempio del codice
  letterale. `vendite/test-stato-fiscale-dal-vocabolario-v1.sql` e `vendite/test-available-actions-lotto-v1.sql`
  prendono il nome nuovo.

  **Pagine e guide** (2026-12-22): le pagine `manual/` delle undici check e BB e delle sette funzioni di `vendite`;
  la pagina della sede è rinominata (`fn_check_lotto_fatture_demolibili.md`); la pagina autogen di
  `fn_check_lotto_fatture_pre_fiscali` cade alla rigenerazione. `Messaggi-di-Errore-e-Generazione-Log` §«Due funzioni
  per sollevare» e `linee-guida-sql` §5: **indietro**, allineate (niente più siti in debito: l'helper presuppone i
  `valori`, e la check che non li emette li impara). `fatturazione`, `gestione-preventivi`,
  `processi-pgagent-funzionali`, `pgtap-come-si-scrive-un-test`: **coerenti**.

  **Verifica critica** (`/verifica-db`, sessione nuova, 2026-12-22). Nessun changeSet del giro è applicato (né dbdev
  né scratch). I diciannove corpi confrontati col vivo di dbdev (`pg_get_functiondef`): cambiano solo `valori`, la
  chiamata alla sede, l'helper e il BB; testate, `SECURITY`, `search_path` e il contesto dell'errore restano quelli di
  oggi (`lotto_id`, `fattura_id`, `attivita_fatturabili_ids`, `bersaglio`, `detail`, `fatture_ids`, poi `motivi`).
  Ogni codice sollevato ha un solo `%s` nel catalogo e ogni motivo un solo valore. Nessun difetto nei changeSet.
  Un pgTAP mancante, aggiunto: nessun test leggeva la frase e il bersaglio del rifiuto di
  `fn_riporta_attivita_da_emettere`, e il bersaglio ora passa da `p_context_extra`.
  `vendite/test-riporta-attivita-da-emettere-v1.sql` ha il test 16 (frase riempita, nessun `%s`, canale `DATATYPE`
  `COMMESSA:<id>,FATTURA:<id>`): verde con e senza l'estratto, cioè il comportamento è quello di oggi. Prova: estratto
  `-09` … `-27` per intero con questo test, con `script/test-check-lotto-motivi-valori-v1` (15/15) e con
  `script/test-rubinetto-primo-motivo-v1` (7/7). Resta senza un caso costruito il valore dei motivi numerate,
  rettifiche e plafond nella frase: lo garantisce il corpo, e i test del plafond leggono solo un frammento della frase.
  Fuori dal giro, da guardare in un giro suo: due lettori del listino chiamano il BB a un argomento dentro un filtro
  (`vendite.fn_versioni_listino_da_chiudere`, `catalogo.fn_articolo_righe_vive_non_ammesse`), su poche righe; il
  COMMENT di `script.fn_raise_primo_motivo_se_presente` dice che tace su un non-array, mentre il corpo lo lascia
  sollevare 22023. Sono una voce del piano (§0).

  **Chiuso** (2026-12-22): Tid applica `-09` … `-27`, i pgTAP sono verdi col runner, la doc auto-generata è
  rigenerata (la pagina di `fn_check_lotto_fatture_pre_fiscali` è caduta). Committato in `5c285271d` (PR #537).

* **C2-10, i motivi delegati, coi due residui del giro delle check** (analisi del 2026-12-22, in sola lettura sul
  catalogo di dbdev). Tutto DB, nessun contratto letto dal BE cambia. Via, range `20261222-28` … `-36` e sì a
  D-C10-1 … 3: Tid, 2026-12-22.

  **Il fatto** (catalogo di dbdev, 2026-12-22). Quattro check di magazzino prendono il primo motivo di una check
  primitiva (`fn_check_riga_magazzino`, `fn_check_registro_chiuso`, `fn_check_disponibilita_uscita`) e lo vestono da
  motivo del documento: il `codice` e i `valori` restano della primitiva, così la frase dell'errore è quella di
  sempre; `reason` e `reason_key` diventano del documento, perché il pulsante parla del documento; il `dettaglio` della
  primitiva si fonde con le chiavi del documento. È la stessa regola (la pagina `manual/` di
  `fn_check_documento_interno_registrabile` la scrive: «cambia solo il vestito che serve al pulsante»), scritta a mano
  in dieci punti:

  | Check | Primitiva → motivo del documento | `riga_reason` nel dettaglio |
  | --- | --- | --- |
  | `fn_check_ddt_merce` | riga di magazzino → `MERCE_NON_PRELEVABILE`; registro → `REGISTRO_CHIUSO`; disponibilità → `MERCE_NON_DISPONIBILE` | sì, no, sì |
  | `fn_check_reso_merce` | riga di magazzino → `MERCE_NON_RICOLLOCABILE`; registro → `REGISTRO_CHIUSO` | sì, no |
  | `fn_check_reso_annullabile` | disponibilità → `RESO_MERCE_USCITA`, col **codice suo** (`E_RESO_ANNULLO_MERCE_USCITA`) e il codice della primitiva in `causa` | no |
  | `fn_check_documento_interno_registrabile` | riga di magazzino → `RIGHE_NON_POSTABILI`; registro → `REGISTRO_CHIUSO`; inventario → `MERCE_GIA_USCITA`; movimento → `MERCE_NON_DISPONIBILE` o `SERIALE_FUORI_POSTO` | sì, no, sì, no |

  Le copie hanno già divergito su `riga_reason` e `riga_reason_key`: cinque le scrivono, cinque no, senza una regola
  che lo decida. Nel movimento del documento interno la `reason` della primitiva è sovrascritta con
  `MERCE_NON_DISPONIBILE` prima di vestirla, e quella vera (`GIACENZA_INSUFFICIENTE`, `MERCE_BLOCCATA_PER_ALTRI`) si
  perde. Il «primo articolo col giorno chiuso» è scritto identico in `fn_check_ddt_merce` (4-bis) e in
  `fn_check_reso_merce` (3-bis), e in forma diversa nel motivo 4 del documento interno (riga per riga, due magazzini
  nel trasferimento); tutti e tre chiamano `fn_check_registro_chiuso` due volte, nel filtro e nella colonna. Il costo è
  una chiamata in più per articolo chiuso, non per articolo: è forma, non prestazione.

  **Che cosa non è una copia** (censito e scartato): la forma ridotta di `fn_check_fattura_eliminabile_da_lotto` e di
  `fn_check_riga_contabile_modificabile`, che sostituisce la sola `reason_key` e lascia `codice`, `reason` e
  `dettaglio` del motivo: è un'altra regola («lo stesso motivo, detto per questo gesto»), e la seconda compone la
  chiave dalla `reason`; le `*_reason_valori` delle capability di bolla, ordine, offerta e documento interno, che
  appiattiscono il primo motivo nel contratto della capability (Q-S-4).

  **Che cosa si fa**:

  1. **Il BB del motivo delegato.** Nasce `script.fn_motivo_delegato(p_motivo jsonb, p_etichetta jsonb, p_dettaglio
     jsonb DEFAULT '{}')`, SQL `BEGIN ATOMIC` IMMUTABLE: `codice` dall'etichetta se c'è, se no della primitiva;
     `reason` e `reason_key` dall'etichetta; `dettaglio` = quello della primitiva, poi `p_dettaglio`, poi
     `riga_reason` e `riga_reason_key` della primitiva; `valori` della primitiva. Un motivo NULL torna NULL: il
     chiamante tiene il suo `IF v_primo IS NOT NULL`. L'etichetta è un `jsonb_build_object('reason', …, 'reason_key',
     …)` scritto dal chiamante: così la chiave resta letterale accanto a `'reason_key'`, ed è la forma che
     `scripts/check_i18n_keys.py` (controllo 4) vede. Un parametro `p_reason_key => '…'` non lo vedrebbe.
  2. **I dieci punti lo chiamano.** Nel movimento del documento interno si toglie la sovrascrittura della `reason`:
     l'etichetta dice `MERCE_NON_DISPONIBILE` (o `SERIALE_FUORI_POSTO` per il ramo del seriale: ⚠️ dal 2026-12-23 il seriale non passa dal BB, vedi «Il seriale non passa dal BB»; il motivo lo
     costruisce da sé), e `riga_reason` porta quella della primitiva. `causa` dell'annullo del reso resta nel
     `p_dettaglio`, com'è oggi.
  3. **Il BB del primo registro chiuso.** Nasce `script.fn_primo_registro_chiuso(p_magazzini bigint[], p_articoli
     uuid[], p_giorno date)`, che torna il primo motivo di `fn_check_registro_chiuso`, articolo per articolo e
     magazzino per magazzino nell'ordine degli array, chiamandola una volta per coppia. Lo chiamano la bolla e il reso
     (un magazzino, gli articoli nell'ordine della prima riga) e il documento interno (uno o due magazzini, gli
     articoli nell'ordine delle righe; la riga del motivo è la prima riga con quell'articolo, ed è la stessa che
     trova oggi l'`ORDER BY r.id, m.ordine`).
  4. **I due residui.** `vendite.fn_versioni_listino_da_chiudere` e `catalogo.fn_articolo_righe_vive_non_ammesse`
     chiamano la forma a due argomenti con `(SELECT script.fn_data_operativa())`, come i due job. Gli altri sei
     lettori della forma a uno la chiamano su una variabile, una volta: restano. Il COMMENT di
     `fn_raise_primo_motivo_se_presente` si riscrive al presente: tace su NULL e sull'array vuoto, e un non-array
     fallisce. È il corpo ad avere ragione: la pagina `manual/` e il commento nel corpo dicono lo stesso, e il
     COMMENT è il solo a dire il contrario.

  **Le scelte per Tid**:

  | # | Domanda | Proposta |
  | --- | --- | --- |
  | D-C10-1 | `riga_reason` e `riga_reason_key` nel `dettaglio` di ogni motivo delegato, anche dove oggi mancano (i tre registri, l'annullo del reso, il movimento del documento interno)? | sì: è la traccia del motivo di partenza, e la divergenza di oggi non ha una regola sotto. Il `dettaglio` guadagna due chiavi, nessuna ne perde |
  | D-C10-2 | il «primo registro chiuso» in un BB anche per il documento interno, che lo chiede riga per riga e su due magazzini? | sì: il significato è lo stesso («il primo articolo del documento col giorno chiuso»), e la forma del BB a due array lo copre |
  | D-C10-3 | la forma ridotta (fattura eliminabile, riga contabile modificabile) fuori dal giro? | sì: è un'altra regola, e un BB con la chiave come parametro la toglierebbe al presidio delle chiavi i18n |

  **Comportamento**: stessi codici, stesse frasi, stessi `reason` e `reason_key`, stesso ordine dei motivi. Con
  D-C10-1 il `dettaglio` dei cinque punti senza `riga_reason` guadagna due chiavi. **Garanzie ritirate**: nessuna.
  **Censimento dei lettori** (2026-12-22, in lettura): nel backend e nel frontend nessuno legge `riga_reason`,
  `riga_reason_key` né `causa` di un motivo (le occorrenze di `causa` sono dei presidi, un'altra cosa); le capability
  leggono `reason`, `reason_key` e `valori`. Nessun pgTAP nomina `riga_reason`; dei tredici che provano le quattro
  check, nessuno confronta il `dettaglio` per intero (da riconfermare con la prova). **Nessuna richiesta al BE**.

  **Guide verificate** (`scripts/guide_coinvolte.py` sui nove oggetti): `gestione-magazzino`, `gestione-ddt`, le note
  `magazzino/_documenti-interni` e `_dominio-magazzino` (le check, chi le solleva e chi le legge) **coerenti**: non
  descrivono la forma del `dettaglio`; `gestione-listini` (il lettore delle versioni da chiudere) **coerente**;
  `Messaggi-di-Errore-e-Generazione-Log` **coerente** (non dice niente del non-array). Indietro, nello stesso giro,
  le pagine `manual/` delle quattro check, dei due lettori del listino e di `fn_raise_primo_motivo_se_presente`.
  Orfani: `fn_check_reso_merce`, `fn_validita_finita`, `fn_articolo_righe_vive_non_ammesse`, dettagli interni di
  porte che le guide descrivono; nessuna guida da scrivere.

  **ChangeSet stimati**: 9. I due BB; le quattro check; il COMMENT dell'helper; i due lettori del listino. Il pgTAP
  nuovo `script/test-motivo-delegato-v1.sql` prova i due BB (la tavola del motivo delegato col codice proprio e senza,
  il NULL, l'ordine delle fusioni; il primo registro chiuso con due magazzini e due articoli costruiti) e, per ogni
  check, un motivo delegato con `riga_reason` accanto a `codice` e `valori` della primitiva.

  **Scritto** (2026-12-22): `20261222-28` … `-36`, nove changeSet, come stimato.

  | ChangeSet | Che cosa |
  | --- | --- |
  | `-28` | nasce `script.fn_motivo_delegato(jsonb, jsonb, jsonb)`, SQL `BEGIN ATOMIC` IMMUTABLE |
  | `-29` | nasce `script.fn_primo_registro_chiuso(bigint[], uuid[], date)`, plpgsql STABLE INVOKER, esce alla prima coppia |
  | `-30`, `-31` | bolla e reso: i motivi delegati dal BB, il giorno chiuso dal BB |
  | `-32` | l'annullo del reso: il motivo della merce dal BB, col codice suo nell'etichetta |
  | `-33` | il documento interno: i quattro motivi delegati, il giorno chiuso dal BB; la `reason` della merce non si sovrascrive più |
  | `-34` | il COMMENT di `fn_raise_primo_motivo_se_presente`, al presente: un non-array fallisce |
  | `-35`, `-36` | i due lettori del listino chiamano la forma a due argomenti di `fn_validita_finita` |

  **Scelte nate scrivendo**:

  * ⚠️ superata dalla correzione del 2026-12-23 (sotto, «Il seriale non passa dal BB»): nel movimento del documento
    interno l'etichetta era una per ramo (`SERIALE_FUORI_POSTO` o `MERCE_NON_DISPONIBILE`), ognuna con la chiave in
    chiaro: prima la chiave usciva da un `CASE` dentro `'reason_key'`, che il controllo 4 di `check_i18n_keys.py` non
    vede. Le due chiavi restano in chiaro anche dopo la correzione;
  * la riga del motivo del giorno chiuso, nel documento interno, si ricava dagli stessi due array (articoli e prima
    riga di ognuno) con cui si chiede il BB: nessuna seconda query;
  * ⚠️ `%TYPE[]` non è sintassi in firma: i due array del BB sono `bigint[]` e `uuid[]`, col motivo scritto accanto;
    `p_giorno` e le variabili restano ancorati. Nel `DECLARE` `%TYPE[]` vale, e le variabili nuove lo usano.

  **Provato** (scratch, `prova_changeset.py`, 2026-12-22): l'estratto passa per intero, catalogo identico dopo il
  `ROLLBACK`. Coi pgTAP che nominano gli oggetti toccati o i loro verbi (70, ne girano 69): verdi tutti, salvo i rossi che c'erano già e
  restano identici con e senza l'estratto (`test-blocco-manuale-e-porta-lotto3` 1, `test-porta-ledger` 4,
  `test-capability-annulla-aspetto-e-stato-leggibile` 4, `test-doc-verbo-comune-e-porta` 2,
  `test-fn-available-actions-ddt-reason-catch-all` 1, `test-fn-raise-primo-motivo-se-presente` 1,
  `test-ddt-righe-evase-dall-ordine` 2, `test-esecutivi-ba-coppia` 1: rossi dello scratch, da rileggere col runner).
  I quattro test toccati sono rossi senza l'estratto e verdi con (la prova di mutazione). Non girato nella prova:
  `vendite/test-documenti-numerazione-trasloco-v1`, che non apre con `BEGIN;`: lo vede il runner. Attributi delle sette
  funzioni ricreate identici al vivo (`provolatile`, `prosecdef`, `proconfig`, `procost`, `prorows`, `proacl`);
  i due BB hanno l'ACL della primitiva. `plpgsql_check` sui corpi: gli stessi quattro avvisi del vivo (i `PERFORM`
  di sollevamento), nessuno nuovo. Cancelli statici verdi (COMMENT al presente, letterali, forme, preambolo e testo
  di catalogo dei pgTAP).

  **pgTAP**: nuovo `script/test-motivo-delegato-v1.sql` (7: la tavola del BB e il presidio «nessuno fonde più a mano
  il dettaglio di un motivo d'altri», col gemello «le quattro check chiamano il BB»).
  `magazzino/test-inventario-alla-data-v1.sql` da 31 a 37: il giorno chiuso su trasferimento, bolla e reso col
  vestito e i valori della primitiva, l'ordine e i vuoti di `fn_primo_registro_chiuso`, e (dalla verifica critica) la
  riga del motivo su un documento interno con più righe.
  `magazzino/test-documenti-interni-merce-e-identita-v1.sql` (1) e `vendite/test-check-reso-annullabile-v1.sql` (6)
  leggono anche `riga_reason`: sotto `MERCE_NON_DISPONIBILE` c'è `GIACENZA_INSUFFICIENTE`. ⚠️ Il test 9 dello stesso
  file, che nella prima stesura voleva `riga_reason` anche sul seriale, dal 2026-12-23 ne vuole l'assenza, e nasce il
  26 (sotto, «Il seriale non passa dal BB»).

  **Pagine e guide** (2026-12-22): nascono le pagine `manual/` dei due BB; aggiornate quelle delle quattro check, di
  `fn_check_registro_chiuso`, di `fn_validita_finita` e dei due lettori del listino. La pagina di
  `fn_raise_primo_motivo_se_presente` diceva già il giusto. `scripts/guide_coinvolte.py` sui nove file dà 35 guide,
  perché conta le tabelle lette dai corpi anche nelle parti che non cambiano; quelle che descrivono le parti cambiate
  (`gestione-magazzino` §6.3 e §6.4, `gestione-ddt`, `gestione-listini`, `Messaggi-di-Errore-e-Generazione-Log`) sono
  **coerenti**.

  **Verifica critica** (`/verifica-db`, sessione nuova, 2026-12-23). I sette corpi riscritti confrontati con la doc
  auto-generata: cambiano solo i punti dichiarati; i changeSet non sono applicati né su dbdev né sullo scratch. Un
  difetto, corretto: la riga del motivo del giorno chiuso su un documento interno (`v_righe[array_position(…)]`) era
  provata solo con documenti di una riga, dove la posizione è sempre la prima; nasce il test 37 di
  `test-inventario-alla-data-v1`, una rettifica con tre righe (W aperto, poi Y e X chiusi) che vuole la riga di Y.
  Il presidio 7 di `test-motivo-delegato-v1` letto sul catalogo di dbdev: oggi le sole quattro check hanno la forma
  a mano, dopo l'apply il conteggio va a zero. Riprovato sullo scratch con il `search_path` del runner: estratto
  intero, i quattro pgTAP toccati verdi con l'estratto (7, 37, 25, 16), catalogo identico dopo il `ROLLBACK`.

  **Il seriale non passa dal BB** (Tid, 2026-12-23, dopo la verifica). Il seriale fuori posto non viene da una
  `fn_check_*`: il motivo lo compone la check del documento interno. Passando dal BB usciva con `riga_reason` uguale
  alla sua `reason` e `riga_reason_key` nullo, e l'etichetta si sceglieva rileggendo la `reason` appena scritta. Nel
  `-33`, non applicato, il motivo del seriale nasce ora completo dove si decide (codice, `reason`, `reason_key`,
  dettaglio col documento, valori) e torna subito; il BB resta per la sola merce, con l'etichetta fissa
  `MERCE_NON_DISPONIBILE`. La regola: `riga_reason` c'è se e solo se il motivo viene da una primitiva. Rispetto al
  vivo il motivo del seriale è identico (stesse chiavi del dettaglio; `gia_spostato` vale 0, come prima, perché il
  seriale si giudica prima del fisico). Il test 9 di `test-documenti-interni-merce-e-identita-v1` vuole l'assenza di
  `riga_reason` e le chiavi del documento; nasce il 26 (plan da 25 a 26) per il ramo del seriale in uscita, che non
  aveva un caso costruito: lo stesso seriale scaricato due volte, la seconda riga lo trova assente. COMMENT e pagine
  `manual/` allineati. Riprovato sullo scratch col `search_path` del runner: estratto intero, i quattro pgTAP verdi
  con l'estratto (7, 37, 26, 16); il 9 e il 26 sono verdi anche senza, cioè il motivo del seriale è quello del vivo.

  **Chiuso** (2026-12-23): Tid applica `-28` … `-36` su dbdev, col `-33` corretto dopo la verifica: il documento
  interno chiama `fn_motivo_delegato` nei quattro motivi che vengono da una primitiva (la riga, il giorno chiuso, la
  merce già uscita, la merce del movimento), e il seriale fuori posto nasce completo nella check, senza passare dal BB.
  Il vivo di dbdev lo conferma (quattro chiamate al BB, una a `fn_primo_registro_chiuso`). I pgTAP sono tutti verdi
  col runner, la doc auto-generata è rigenerata (nascono le pagine di `fn_motivo_delegato` e
  `fn_primo_registro_chiuso`). Committato (`cc3c514b6`).

* **Le sedi uniche del catalogo delle sorgenti e delle anagrafiche: Q-S-5, Q-S-8, EH-2, Q-S-10, F-13, F-19** (via di
  Tid e analisi del 2026-12-23, in sola lettura sul catalogo di dbdev; scritto e provato lo stesso giorno, vedi «Scritto» più sotto). Due lotti in un giro: **A**,
  le sorgenti (Q-S-5, Q-S-8, EH-2); **B**, le anagrafiche (Q-S-10, F-13, F-19). Nessuna firma letta dal backend cambia
  (censito in lettura, sotto).

  **Che cosa esiste già**:

  | Oggetto | Che cosa garantisce | Chi lo prova |
  | --- | --- | --- |
  | `config.sorgenti.controparte_selector`, `altre_parti_selector` | la colonna di una parte si **dichiara**; i CHECK ne giudicano la forma e che ci sia la `target_table` | `config/test-grammatica-catalogo-sorgenti-entita-v1` (la colonna esiste e ha la FK giusta) |
  | `script.fn_sorgente_colonna_parte` | che cosa porta una colonna di parte, dalla sua FK: `RUOLO` (anche attraverso una specializzazione) o `CONTO` | `script/test-sorgente-controparte-v1` |
  | `script.fn_sorgente_documento_richiesto` | tipo, chiave e documento, un codice solo per parte | i pgTAP della sorgente |
  | `config.sorgenti.righe_table`, `righe_fk_column`, `config.fn_sorgente_livelli` | dove stanno le righe di un tipo e con quale colonna puntano alla testata | `config/test-sorgenti-livelli-v1`, `test-grammatica-catalogo-sorgenti-entita-v1` |
  | `config.parameter_fk_surrogate`, `script.fn_parameter_fk_surrogate_regola`, `fn_check_parameter_fk_surrogate` | parametro → tabella → colonna, e il lookup dinamico; rifiuta **alla scrittura** del parametro | `config/test-parameter-fk-surrogate-dispatch-v1`, `-vuoto-v1`, `dbops/test-vw-parameter-fk-surrogate-dangling-v1` |
  | `script.fn_parametro_obbligatorio_di_sessione` | il parametro c'è e non è vuoto (`E_CONFIG_MANCANTE`) | `script/test-fn-parametro-obbligatorio-di-sessione-v1` |
  | `uq_contatti_predefinito_contesto` (`NULLS NOT DISTINCT`) | al più un predefinito per contesto: la lettura dà al più una riga | i pgTAP dei contatti |

  **Il fatto** (catalogo di dbdev, 2026-12-23; letture di struttura):

  * **Q-S-5.** `fn_get_sorgente_emittente_sr_id` sceglie la colonna per **presenza**, in ordine fisso
    (`emittente_soggetto_ruolo_id`, `emittente_fiscale_id`, `billing_account_id`). Le FK dicono già che cosa portano:
    `emittente_fiscale_id` punta a `emittenti_fiscali.id`; `emittente_soggetto_ruolo_id` punta a
    `emittenti_fiscali.soggetto_ruolo_id`, che è a sua volta FK di `soggetti_ruoli.id` (per il BB esistente è già
    `RUOLO`); `billing_account_id` è un `CONTO`. Dei 18 tipi, 12 hanno una delle tre colonne; i tipi d'acquisto e di
    magazzino e l'evento d'asset non ne hanno nessuna e oggi ricevono `E_SORG_CONF`.
  * **Q-S-8.** I sei rami di `fn_get_testata_id_di_riga` coincidono con `righe_table` e `righe_fk_column` del
    catalogo. Il catalogo dichiara le righe di 14 tipi: su tutti la colonna è `NOT NULL` e ha la FK alla testata.
    La funzione è `SECURITY DEFINER` ed eseguibile da `zeroerp_app`. La chiamano tre trigger function
    (`trgfn_doc_righe_lock_fuori_bozza`, `trgfn_componenti_guard_obbligatorio`, `trgfn_ddt_riga_legame_guard`).
  * **EH-2.** Un solo chiamante compone un segmento a mano: `vendite.fn_contratto_canone_pezzi` scrive `:A:<articolo>`
    dentro l'argomento `p_uid`, **solo quando la riga manca**. Riga e articolo sono quindi alternativi, e la chiave è
    `…:A:<articolo>:D:<giorno>` oppure `…:R:<riga>:D:<giorno>`. `fn_segment_key` ha sette dipendenti registrati
    (quattro viste, tre funzioni `BEGIN ATOMIC`): cambiarne la firma vuol dire ricrearli (linee guida SQL §5f).
  * **Q-S-10.** Le copie non sono tre ma **sette**: alle tre del censimento si aggiungono le quattro dentro
    `anagrafiche.fn_iscrizione_cliente_proposto` (categoria, valuta, modalità e termine di pagamento), che leggono il
    parametro con l'emittente esplicito e non dalla sessione, e per tre di essi il vuoto è ammesso. La parte comune è
    quindi il **giudizio** («il valore nomina una riga della tabella che il registro dichiara, altrimenti
    `E_DEFAULT_ERRATO` con tabella, parametro, valore»), non la lettura. `fn_fuso_operativo` non è una copia: giudica
    il fuso con un'altra regola e un altro codice. I tre corpi dicono che la rete deve reggere «col registro spento»,
    mentre `fn_parameter_fk_surrogate_regola` legge le sole regole abilitate.
  * **F-13.** Le due gemelle hanno identici il calcolo di `via` e il `jsonb_build_object` a sette chiavi; cambiano la
    vista letta, la chiave d'ingresso e che cosa vuol dire «non trovato». Le chiama solo
    `fn_resolve_indirizzo_documento` (e il backend, per firma). Il BB sta sotto la catena di Q-S-6 e non la tocca.
  * **F-19.** La stessa sottoquery sta in `anagrafiche.vw_soggetti_ruoli_dettaglio`, `vw_risorse_umane_dettaglio` e
    `script.fn_get_soggetto_dati_by_ruolo`. `fn_get_contatto_default` risponde a un'altra domanda (il predefinito più
    specifico fra i contesti). Le due viste non hanno viste dipendenti.

  **Il piano**:

  | Lotto | Che cosa | Oggetti |
  | --- | --- | --- |
  | A | Q-S-5: la colonna `config.sorgenti.emittente_selector`, con CHECK di forma e sotto `chk_sorgenti_parti_sotto_documento`; i valori nel CSV, uguali a ciò che oggi sceglie la presenza; `fn_sorgente_colonna_parte` impara il verdetto `EMITTENTE` (FK a `emittenti_fiscali.id`); `fn_get_sorgente_emittente_sr_id` legge la colonna dichiarata; controparte e altre parti accettano in modo esplicito le sole loro porte | 1 colonna, 3-4 funzioni, CSV |
  | A | Q-S-8: `fn_get_testata_id_di_riga` legge tabella e colonna da `config.fn_sorgente_livelli`; senza righe dichiarate o tipo ignoto resta `E_DOC_TIPO_NON_GESTITO`; non filtra `attivo` (un lucchetto vale anche su un tipo spento, come oggi) | 1 funzione |
  | A | EH-2: il segmento dell'articolo entra nel costruttore (D-SU-3) | 1 funzione, i dipendenti, 1 chiamante, 1 COMMENT |
  | B | Q-S-10: un BB del giudizio, guidato dal registro; le sette copie lo chiamano; i nomi parlanti restano | 1 BB, 4 funzioni |
  | B | F-13: un BB che compone lo snapshot dai componenti; le due gemelle lo chiamano, firme invariate | 1 BB, 2 funzioni |
  | B | F-19: una sede del «predefinito del contesto del soggetto» (D-SU-6); i tre lettori la leggono | 1 oggetto, 2 viste, 1 funzione |

  Ogni voce ha il pgTAP che **costruisce** il caso, e un presidio di struttura dove la regola è «dichiarato, non
  indovinato»: ogni tipo la cui `target_table` ha una FK a `emittenti_fiscali` dichiara l'`emittente_selector`; ogni
  parametro che un lettore passa al BB ha la sua regola nel registro. I COMMENT degli oggetti ricreati tornano al
  presente (quello di `fn_get_testata_id_di_riga` porta date, brief e «rev»).

  **Le scelte**, tutte accolte da Tid come proposte (2026-12-23):

  | # | La domanda | La proposta accolta |
  | --- | --- | --- |
  | D-SU-1 | Un tipo senza `emittente_selector` (acquisti, magazzino, evento d'asset): la funzione solleva o risponde NULL? | **Solleva** `E_SORG_CONF`, come oggi: i due guard della commessa contano su «mai un NULL». Per la controparte NULL è una risposta, per l'emittente no. Che un ordine d'acquisto non abbia una colonna dell'emittente è un fatto del cantiere acquisti, non di questo giro |
  | D-SU-2 | Consumi e ricevuta trovano l'emittente dal conto: si dichiara `billing_account_id` come `emittente_selector`, la stessa colonna della controparte? | **Sì**: la FK dice `CONTO`, e il conto dice l'emittente. Il CHECK non lo vieta |
  | D-SU-3 | EH-2, la forma: (a) `p_articolo` in coda a `fn_segment_key`, con `DROP` + `CREATE` e i sette dipendenti ricreati identici; (b) un costruttore fratello `fn_segment_key_articolo` scritto sopra `fn_segment_key`, senza toccare i dipendenti | **(a)**: un costruttore solo è la regola che il COMMENT dichiara; (b) lascia la grammatica in due funzioni. Il costo di (a) sono sette oggetti ricreati dal catalogo, tutti nel lotto A |
  | D-SU-4 | EH-2, la grammatica: riga e articolo insieme sono ammessi? | **No per costruzione del chiamante, sì per il costruttore**: l'ordine è `[:R:][:A:][:D:]`, quello che `fn_segment_key_uid` già documenta; le chiavi scritte finora restano identiche perché i due non compaiono mai insieme |
  | D-SU-5 | Q-S-10: il BB giudica anche col registro **spento**? E un parametro senza regola? | **Sì**, legge la regola anche se `enabled` è falso: l'interruttore spegne il rifiuto alla scrittura, non la rete di chi legge. Un parametro senza nessuna regola è un errore di montaggio, e solleva. Il perimetro sono le sette copie, comprese le quattro dell'iscrizione |
  | D-SU-6 | F-19, la forma della sede: una vista `anagrafiche.vw_contatti_predefiniti_soggetto` (soggetto, contatto) messa in join dai tre lettori, o una funzione chiamata per riga? | **La vista**: una funzione che legge una tabella non si espande in linea, e nelle due viste di dettaglio diventerebbe una chiamata per riga (§13.2) |

  **Garanzie ritirate**:

  * `fn_get_sorgente_emittente_sr_id`: «una tabella che ha la colonna è interrogabile da sola». Dopo, la colonna va
    dichiarata. Lettori lato DB: `vendite.fn_check_commessa_sorgente_emittente_omogeneo` e
    `fn_guard_commessa_sorgente_emittente`; non ne dipendono, perché i tipi che interrogano restano dichiarati con la
    stessa colonna. Il presidio di struttura ferma il tipo nuovo che se la dimentica.
  * `fn_get_testata_id_di_riga`: «risponde solo per sei tipi scritti nel corpo». Dopo, per ogni tipo che dichiara le
    righe (oggi 14): l'elenco chiuso passa dal corpo al catalogo. ⚠️ «Che scrive solo il proprietario», com'era scritto qui, è
    falso: vedi V-1 nell'esito della verifica critica. Lettori: i tre
    trigger; nessuno conta sul rifiuto degli altri tipi (`trgfn_doc_righe_lock_fuori_bozza` chiede poi lo stato a
    `fn_get_stato_testata_documento`, che ha il suo elenco).

  **Fuori dal giro**: `fn_get_stato_testata_documento` (C1), gemello di `fn_get_testata_id_di_riga`. Il suo elenco
  non è dichiarato nel catalogo nella stessa forma (tabella di stato ed etichetta cambiano per tipo): ha la sua voce
  nel piano (§0).

  **Backend e frontend** (censito in lettura, 2026-12-23): chiamano `fn_stato_proposto_id`
  (`anagrafiche/db/geo_repository.py`), `fn_garanzia_tipo_proposto` (`anagrafiche/db/clienti_repository.py`), le due
  `fn_snapshot_indirizzo*` e leggono `default_contatto_id` dalle viste (`anagrafiche/db/soggetti_repository.py`).
  Firme e colonne restano: nessuna richiesta. `fn_segment_key` è solo nominata in un commento.

  **Guide verificate** (`scripts/guide_coinvolte.py` sui 13 oggetti: 13 guide, 2 note di dominio):
  `sorgente-polimorfa` §«Aggiungere un tipo di documento al catalogo» è **indietro** (nomina controparte e altre
  parti, non l'emittente) e `modello-documento-di-vendita` dice «elenco chiuso; un tipo nuovo entra col primo blocco»:
  **indietro**, si aggiornano nel giro. `_contatto-predefinito` è **coerente** e guadagna il nome della sede.
  `gestione-commesse`, `gestione-dei-contatti`, `gestione-degli-indirizzi`, `generazione-cliente`,
  `configurazione-e-gestione-parametri`, `_indirizzo-libero-o-dettaglio`: **coerenti** nei passi che nominano gli
  oggetti. `gestione-contratti`, `automazione-db`, `fatturazione`, `gestione-mail`, `gestione-pratiche`,
  `pgtap-come-si-scrive-un-test` nominano `config.sorgenti` o la chiave per altre parti: si rileggono alla scrittura.
  Orfani: `fn_segment_key_uid` e le due `fn_snapshot_indirizzo*` sono dettagli interni.

  **Guide, alla scrittura** (2026-12-23, `guide_coinvolte.py` rilanciato sui diciannove changeSet e sul CSV):
  aggiornate `sorgente-polimorfa` (l'`emittente_selector` e le righe fra ciò che un tipo dichiara),
  `modello-documento-di-vendita` (i tipi della risalita vengono dal catalogo), `gestione-commesse` (l'articolo
  nella chiave), `configurazione-e-gestione-parametri` (il registro serve anche a chi legge, pure da spento) e la
  nota `_contatto-predefinito` (la vista come sede). `gestione-contratti`, `automazione-db`, `fatturazione`,
  `gestione-mail`, `gestione-pratiche`, `pgtap-come-si-scrive-un-test` e le altre note d'anagrafica che lo
  strumento elenca: **coerenti**, nessuna frase dice ciò che il giro cambia. Oggetti nuovi, ognuno con la sua
  pagina `manual/`: `script.fn_parametro_riga_proposta_id`, `script.fn_snapshot_indirizzo_componi`,
  `anagrafiche.vw_contatti_predefiniti_soggetto`. Le pagine generate (`funzioni/`, `views/`, `tabelle/`) le
  rigenera Tid dopo l'apply.

  **Da guardare nella verifica critica.** (1) Le due firme cambiate col «cambia nome, crea, rimpiazza, togli»
  (`-06`, `-08`) al posto del `DROP` + `CREATE` di §5f: stesso esito, nessun oggetto tolto; se piace, è una frase da
  portare nelle linee guida. (2) I `- sql:` con `BEGIN ATOMIC` del `-06` sono i testi di `20261218-21`, uno per
  change, ma non sono passati dal jar di pgJDBC in questa sessione. (3) I presidi sulla forma del corpo (chi scrive
  un pezzo della chiave, chi compone lo snapshot, il codice letterale passato al BB) leggono `prosrc` con una
  regex: dichiarati come tali nei test.

  **Scritto finora, lotto A** (2026-12-23; niente è applicato):

  | File | Che cosa |
  | --- | --- |
  | `00_schema/config/20261223-01` | la colonna `emittente_selector`, con due CHECK suoi (forma, e «sotto il documento»: non si è toccato `chk_sorgenti_parti_sotto_documento`) |
  | `20_code/script/20261223-02` | `fn_sorgente_colonna_parte`: il verdetto `EMITTENTE` (FK a `emittenti_fiscali.id`) |
  | `-03` | `fn_get_sorgente_controparte_sr_id` nomina le sue porte (`RUOLO`, `CONTO`): rifiutava il solo NULL, e col verdetto nuovo avrebbe letto un emittente come un ruolo |
  | `-04` | `fn_get_sorgente_emittente_sr_id` legge la colonna dichiarata; un ruolo vale solo se è quello di un emittente (`E_SORG_EMITTENTE_NON_RISOLTO` altrimenti) |
  | `-05` | `fn_get_testata_id_di_riga` dal catalogo, COMMENT al presente |
  | `80_data/sql/config/sorgenti.csv` e il caricatore `20251002-21` | la colonna in più, coi valori che sceglieva la presenza; il caricatore esteso in place |

  | `20_code/script/20261223-06` | `fn_segment_key`: `p_articolo` in coda con `DEFAULT NULL`, il pezzo `:A:` fra la riga e il giorno |
  | `20_code/vendite/20261223-07` | `fn_contratto_canone_pezzi` passa l'articolo al costruttore, solo per la quota del listino: chiavi identiche |

  **EH-2, come cambia la firma senza togliere chi legge.** D-SU-3 metteva in conto sette oggetti ricreati, e il
  precedente (`20261218-16` e `-21`) ne aveva tolti venticinque, perché sopra i sette stanno altre viste. Qui il
  costruttore di prima **cambia nome**, nasce quello nuovo, i sette (tre funzioni `BEGIN ATOMIC`, quattro viste)
  si rimpiazzano con `CREATE OR REPLACE` e lo **stesso testo** di `20261218-21`, che ora si lega al nuovo, e solo
  allora quello di prima si toglie: se un dipendente fosse rimasto indietro la `DROP` si fermerebbe. Colonne,
  `COMMENT`, `GRANT`, `security_invoker` e chi li legge non si toccano: nessuna garanzia ritirata. Il verso
  «due firme insieme» non si poteva: una chiamata a quattro argomenti preferisce la firma che non usa default, e i
  dipendenti sarebbero rimasti sul vecchio.

  Provato sullo scratch (2026-12-23): l'impronta dei sette (definizione, privilegi, commento, numero di chi li
  legge) è identica senza e con l'estratto; i sette dipendono dal costruttore nuovo e quello di prima non c'è più;
  della funzione dei canoni cambia solo il corpo. La rollback, simulata in avanti dopo i due changeSet, riporta
  ogni impronta a prima. pgTAP: nasce `script/test-fn-segment-key-grammatica-v1` (12: una firma sola, ogni forma
  della chiave, le tre lettrici, e il presidio «nessun'altra funzione né vista scrive un pezzo della chiave a
  mano», sulla forma del corpo); verdi e invariati `vendite/test-push-contratto-canoni-v1` (23) e
  `test-listino-kit-e-periodicita-v1` (21), che asseriscono `…:A:<articolo>:D:<giorno>` sul caso costruito.
  ⚠️ Il costruttore scrive ogni pezzo che riceve: «l'articolo solo senza riga» resta di chi chiama.

  **Scritto, lotto B** (2026-12-23; niente è applicato):

  | File | Che cosa |
  | --- | --- |
  | `20_code/script/20261223-08` | `fn_parameter_fk_surrogate_regola`: `p_anche_spente` in coda (`DEFAULT false`). Stesso giro di EH-2: il risolutore di prima cambia nome, la vista `dbops.vw_parameter_fk_surrogate_dangling` (il solo dipendente registrato) si rimpiazza con lo stesso testo, poi si toglie |
  | `-09` | nasce il BB `script.fn_parametro_riga_proposta_id(p_code, p_valore, p_sede, p_dettaglio)`: l'id della riga che il valore nomina, dove il registro dichiara; nessuna riga `E_DEFAULT_ERRATO`; nessuna regola, o più righe, `E_SCRIPT_CHIAMATA_NON_VALIDA` |
  | `-10`, `-11` | `script.fn_tipo_contatto_proposto_id`, `script.fn_stato_proposto_id` sul BB (lo stato scioglie prima l'ambiguità con `fn_stato_id_da_iso2`: `codice_iso2` non è unico) |
  | `20_code/anagrafiche/-12`, `-13` | `fn_garanzia_tipo_proposto` (rende il codice: del BB usa il solo giudizio) e `fn_iscrizione_cliente_proposto` (quattro chiamate, col codice scritto come letterale) |
  | `20_code/script/-14`, `-15` | nasce il BB `script.fn_snapshot_indirizzo_componi` (dieci pezzi in testo, `LANGUAGE sql`); le due gemelle lo chiamano, firme invariate |
  | `20_code/anagrafiche/-16` | nasce `anagrafiche.vw_contatti_predefiniti_soggetto` (`soggetto_id`, `contatto_id`), `security_invoker`, all'applicazione il solo `SELECT` (i privilegi di default le darebbero la scrittura: `REVOKE` e `GRANT` nel changeSet, come `20261219-59`) |
  | `-17`, `-18`, `20_code/script/-19` | i tre lettori la mettono in `LEFT JOIN` al posto della sottoquery; colonne e firme invariate |

  **Scelte di scrittura, dentro le D-SU accolte.** (1) Il BB di Q-S-10 **rende l'id** e cerca dove il registro
  dichiara: le copie non ripetono più né la tabella né la colonna. (2) Chi lo chiama passa il codice del parametro
  come **letterale**, perché il presidio lo possa leggere dal corpo. (3) Un valore che nomina più righe è un
  errore di montaggio, non una riga a caso. (4) Assente e vuoto restano di chi chiama: è lui a sapere se il
  parametro è obbligatorio (le tre facoltative dell'iscrizione).

  pgTAP nuovi: `script/test-fn-parametro-riga-proposta-id-v1` (14: tabella e regola di prova; la regola spenta
  che chi scrive non vede e chi legge sì; il lettore vero col registro spento; i presidi «codice letterale»,
  «ogni parametro passato ha la sua regola `EXACT` su una tabella con `id`», «i lettori sono i quattro»),
  `script/test-fn-snapshot-indirizzo-componi-v1` (7), `anagrafiche/test-vw-contatti-predefiniti-soggetto-v1`
  (10: il cliente costruito, i predefiniti di ruolo e d'istanza che non contano, il predefinito che passa a un
  altro contatto e i lettori che lo seguono, le dipendenze registrate delle due viste).

  **Prova sullo scratch** (2026-12-23): l'estratto intero dei diciannove changeSet con la simulazione del CSV;
  verdi i sette test nuovi o estesi e, invariati, `vendite/test-push-contratto-canoni-v1` (23),
  `test-listino-kit-e-periodicita-v1` (21), `test-indirizzi-documenti-simmetria-v1` (14),
  `anagrafiche/test-iscrizione-v1` (56), `test-tipo-contatto-proposto-v1` (12), `test-contatti-soggetto-cliente`
  (12), `test-contatto-predefinito-per-contesto-v1` (20), `test-spegnimento-soggetto-v1` (19),
  `test-emittente-denominazione-da-soggetto-v1` (14), `test-funzioni-interne-riservate-v1` (13),
  `test-ruolo-natura-richiesta-v1` (11), `test-indirizzo-libero-due-forme-v1` (28),
  `config/test-parameter-fk-surrogate-dispatch-v1` (14), `-vuoto-v1` (9),
  `dbops/test-vw-parameter-fk-surrogate-dangling-v1` (6), `test-character-n-v1` (8),
  `script/test-fn-crea-utente-tecnico` (14), `test-fn-parametro-obbligatorio-di-sessione-v1` (8),
  `test-fuso-operativo-v1` (22), `test-fn-get-soggetto-dati-and-user-profile` (30). La **rollback** di `-19` … `-06`,
  simulata in avanti dopo l'estratto, riporta definizione e COMMENT di ogni oggetto a prima (cambia solo
  l'ordine delle voci nei privilegi delle due funzioni ricreate). Guardrail delle forme, dei COMMENT e dei
  pgTAP (preambolo, testo di catalogo) verdi.
  Rossi che c'erano già e non sono del giro, uguali senza e con l'estratto, da proprietario sullo scratch:
  `anagrafiche/test-clienti-garanzia-tipo-catalogo-v1` si interrompe dopo 27 asserzioni (cancella una riga di
  seed), `dbops/test-viste-app-solo-select-v1` ha 2 rossi.
  Limiti: gira da proprietario, senza RLS; la conferma col runner su dbdev è di Tid dopo l'apply.
  Gli scheletri `20261223-20` … `-30` sono tolti a giro applicato (2026-12-23).

  `fn_get_sorgente_altre_parti` non cambia: chiedeva già `RUOLO` per nome, e il suo numero resta libero.

  pgTAP: nasce `script/test-sorgente-emittente-dal-catalogo-v1` (10 casi costruiti: le tre porte, «dichiarata, non
  presente», i rifiuti); `config/test-grammatica-catalogo-sorgenti-entita-v1` passa da 17 a 22 (la FK della colonna
  dichiarata, il seed tipo per tipo, il presidio «ogni tabella con una FK ad `emittenti_fiscali` dichiara
  l'emittente», i due CHECK); `config/test-sorgenti-livelli-v1` da 13 a 17 (la colonna della testata `NOT NULL` e
  l'`id` su ogni tabella di righe dichiarata, la commessa, «decide il catalogo» anche da spento, i tipi non gestiti).

  **Prova sullo scratch** (`prova_changeset.py`, 2026-12-23): estratto intero dei cinque changeSet più la
  simulazione del mirror del CSV; verdi con l'estratto i tre pgTAP sopra (22, 10, 17) e, senza differenze,
  `script/test-sorgente-controparte-v1` (22), `vendite/test-commessa-sorgente-emittente-omogeneo-v1` (7),
  `test-righe-e-componenti-le-altre-famiglie-v1` (26), `test-righe-gemelle-secondo-giro-v1` (31); catalogo identico
  dopo il `ROLLBACK`. Limiti: gira da proprietario, e il caricatore del CSV è simulato con degli `UPDATE` (il token
  `NULL` e i tipi li prova l'apply). ⚠️ Da zero, fra `20_code` e `80_data` ogni tipo ha `emittente_selector` a NULL
  e la funzione solleva: nessun changeSet di quella finestra la chiama.

  **Range**: `20261223-01` … `-30` (Tid, 2026-12-23), occupato subito con trenta scheletri
  `20261223-NN-riservato-revisione-script-sedi-uniche-mctit.yaml` in `20_code/script/`, senza changeSet: ognuno si
  sostituisce col file vero, e quelli che avanzano si tolgono a giro chiuso. Lotto A da `-01` a `-07`, lotto B da `-08` a `-19`.
  Gli undici avanzati, `-20` … `-30`, sono tolti il 2026-12-23, dopo l'apply: i numeri tornano liberi.

  **Esito della verifica critica** (2026-12-23, `/verifica` sul solo giro; niente applicato né committato).

  Confermato, rifacendo la prova sullo scratch (da proprietario, in `ROLLBACK`):

  * i diciannove changeSet si applicano per intero; il catalogo dopo differisce dal vivo di dbdev solo nelle
    righe che il giro dichiara (confronto di `pg_get_functiondef`, `pg_get_viewdef`, COMMENT, ACL e opzioni di
    ogni oggetto toccato, prima e dopo): nessuna revisione intermedia regredita;
  * i sette dipendenti di `fn_segment_key` e la vista del presidio dei parametri escono identici (definizione,
    ACL, COMMENT, colonne, numero di lettori), e resta una firma sola per nome;
  * le **rollback** di tutti e diciannove, simulate in avanti in ordine inverso, riportano ogni oggetto a prima
    (cambia solo l'ordine delle voci in due ACL), colonna e CHECK compresi;
  * i valori del CSV sono quelli che sceglieva la presenza, tipo per tipo, sui 18 tipi (letto dal catalogo di
    dbdev); le sette regole del registro nominano tabella e colonna che le copie avevano scritte nel corpo, e
    sei colonne su sette sono uniche (`config.stati.codice_iso2` no, e lo scioglie `fn_stato_id_da_iso2`);
  * ogni `CREATE … BEGIN ATOMIC` del `-06` sta solo nel suo change, in avanti e in rollback, e fuori dai blocchi
    `$…$` non c'è un `?` (pgJDBC);
  * verdi i sette pgTAP del giro e, senza differenze, quattordici vicini (le famiglie di documento, la commessa e
    il suo emittente, le testate, le righe gemelle, la controparte, documento e chiave, lo scope delle sorgenti);
    verdi i guardrail delle forme, dei COMMENT, dei letterali, del fuso, di `runOnChange`, delle preCondition sul
    seed e i due dei pgTAP.

  Corretto: la guida `configurazione-e-gestione-parametri` non aveva `fn_parametro_riga_proposta_id` nell'header
  «Vedi anche»; in questo brief la riga 5, «niente è scritto» e i numeri dei due lotti.

  **V-1, per Tid: il catalogo che la DEFINER del `-05` legge non lo scrive solo il proprietario.** Il corpo e il
  COMMENT di `fn_get_testata_id_di_riga` dicono «il catalogo lo scrive solo il proprietario», ed è l'argomento
  con cui l'SQL dinamico entra in una `SECURITY DEFINER`. Sul catalogo di dbdev (struttura, 2026-12-23):
  `zeroerp_app` ha `INSERT`, `UPDATE`, `DELETE` su `config.sorgenti`; la tabella è nel pannello di configurazione
  (`config.tabelle_gestibili`: `pannello`, `ammette_righe_nuove`, non `solo_super_admin`), e
  `config.fn_pannello_colonne_scrivibili` rende scrivibili `target_table`, `righe_table`, `righe_fk_column` e i
  selettori (ci entrerà anche `emittente_selector`); nessun trigger li blocca. Che la colonna dichiarata sia la FK
  verso la testata lo asserisce un pgTAP sul seed, non la funzione. Dopo il `-05`, chi ha il livello TUTTO su
  `config.sorgenti` sposta la tabella da cui tre guard risalgono alla testata: con le righe a NULL i guard
  sollevano (chiuso), con la tabella di un altro tipo leggono la testata di un altro documento. Prima l'elenco
  nel corpo non dipendeva dal catalogo. Le gemelle della controparte e dell'emittente leggono già così una
  colonna dichiarata, ma verificano la sua FK a ogni chiamata. Tre strade:
  (a) si accetta, e la frase del `-05` diventa vera («lo scrive chi amministra il catalogo dal pannello»);
  (b) la funzione verifica a ogni chiamata che `righe_fk_column` abbia la FK verso la `target_table` del tipo,
  come fanno le gemelle con `fn_sorgente_colonna_parte`;
  (c) le colonne di struttura del catalogo escono dalla scrittura dell'applicazione (postura o `LOCK_COLUMNS`):
  è l'unica che rende vera la frase com'è, e tocca il pannello.

  **V-1 decisa: (b)** (Tid, 2026-12-23). Il `-05`, non ancora applicato, è corretto sul posto: prima di leggere,
  `fn_get_testata_id_di_riga` vuole che `righe_fk_column` sia la FK, a una colonna sola, dalla tabella delle righe
  verso l'`id` della tabella del documento dello stesso tipo (sul catalogo di dbdev le quattordici FK dichiarate
  puntano tutte a `id`); altrimenti `E_SORG_CONF`, il codice delle gemelle per il catalogo incoerente. Corpo,
  COMMENT, testata del file e pagina `manual/` non dicono più «lo scrive solo il proprietario». pgTAP:
  `config/test-sorgenti-livelli-v1` passa da 17 a 18 (una FK verso un'altra tabella, e le righe di un altro tipo
  con la loro FK vera: `E_SORG_CONF`); col controllo tolto dal corpo il caso 18 è rosso, provato. Riprovati verdi
  sullo scratch, con l'estratto intero: i due test del catalogo (18, 22), `test-righe-gemelle-secondo-giro-v1`
  (31), `test-righe-e-componenti-le-altre-famiglie-v1` (26), `test-testata-dopo-emissione-rdb-v1` (38),
  `test-delete-righe-documento-bozza-v1` (10). La rollback del `-05` non cambia.
  ⚠️ Resta fuori, dichiarato: chi sposta **insieme** `target_table` e `righe_table`, in modo coerente, passa il
  controllo. È la strada (c), che tocca il pannello e vale per tutte le funzioni della sorgente: non è di questo giro.

  **Un fatto misurato, non una richiesta** (scratch, 2026-12-23, 20.000 chiamate su righe che non esistono):
  `fn_get_testata_id_di_riga` passa da circa 3 µs a circa 105 µs a chiamata (circa 128 µs col giudizio sulla FK
  di V-1), e gira per riga nei tre guard dei nipoti. Letta direttamente da `config.sorgenti`, senza `config.fn_sorgente_livelli`, sarebbero circa 38 µs: il
  grosso è l'`EXECUTE`.

  **Sui tre punti lasciati alla verifica.** (1) «Cambia nome, crea, rimpiazza, togli» regge: i dipendenti escono
  identici e la `DROP` senza `CASCADE` è la prova che nessuno è rimasto sul vecchio. È fuori dalla lettera di §5f
  delle linee guida (`DROP` + `CREATE`): portarcelo è una decisione di Tid. (2) I `BEGIN ATOMIC` del `-06`
  restano non passati dal jar di pgJDBC: li prova l'apply. (3) I presidi sul corpo con la regex sono dichiarati
  tali nei test.

  **Chiusura del giro** (2026-12-23). Tid ha applicato su dbdev: in `databasechangelog` i diciannove changeSet
  `20261223-01` … `-19` sono `EXECUTED`, quindi i `BEGIN ATOMIC` del `-06` sono passati dal jar di pgJDBC e il
  caricatore vero ha letto il CSV delle sorgenti (i due limiti della prova sullo scratch). pgTAP verdi col runner
  e doc autogenerata rigenerata, riferiti da Tid. Tolti gli scheletri `-20` … `-30`. Committato lo stesso giorno, su
  richiesta di Tid: nel commit i soli file del giro, non quelli della fattura numerata e non inviata. Resta di Tid
  la decisione del punto (1): portare «cambia nome, crea, rimpiazza, togli» in §5f delle linee guida SQL.
* **Le righe del §3.3 senza giro: la catena d'area (A1-11), «il livello arriva al minimo» (A1-12), quale veste si
  guarda (A2-9), lo stato della testata (C1-B4, con D-25), il messaggio nella lingua di sessione (G-30)** (via di Tid
  alla ripresa, 2026-12-23; censito e analizzato lo stesso giorno, in sola lettura sul catalogo di dbdev: corpi da
  `pg_get_functiondef`, chiamanti da `prosrc`, viste e policy, vincoli da `pg_constraint` e `pg_indexes`; i lettori
  del backend censiti in lettura). **Tid ha accolto D-SP-1 … D-SP-4 come proposte e dato il range `20261223-41` …
  `-60` (2026-12-23); il giro è scritto e provato sullo scratch, vedi «Esito» in fondo alla voce.** A1-1 e C1-1
  restano fuori, come dice il §3.3: la prima la decide Tid, la seconda aspetta il modello di `target_table`.

  **Che cosa esiste già**:

  | Oggetto | Che cosa garantisce | Chi lo legge |
  | --- | --- | --- |
  | `script.fn_get_permessi_ereditati_aree` | sede unica del passo «ereditato dal profilo» della catena d'area | `fn_resolve_livello_area`, `fn_get_user_permissions_map`; nel backend il pannello e `permissions_resolver` |
  | `script.fn_get_permessi_effettivi_azioni`, `_oggetti` | sede unica della catena di azioni e oggetti, una riga per voce, con un argomento per la voce puntuale | resolver, mappe, pannello: è la forma che alle aree manca |
  | `script.fn_area_consente_azione` | il confronto `livello <= minimo`, NULL → no; `IMMUTABLE` | `fn_get_permessi_effettivi_azioni`, la fixture `dbops.fn_pgtap_concedi_azione`, e il backend (`amm_software_repository.py:1030`) |
  | `script.fn_veste_di_riferimento` | fra le vesti di un tipo di una **credenziale**: l'accesa, poi la spenta più recente (`data_insert`, poi `id`) | `fn_get_user_profile`, `fn_get_operatore_detail`, due repository del backend |
  | `script.fn_doc_stato_modello`, `fn_doc_stato_codice(regclass, bigint)` | per una testata: colonna di stato, vocabolario, e il codice di uno stato dal suo id | il verbo comune e altri tredici lettori |
  | `config.sorgenti` (`target_table`, `etichetta`, `label_selector`; `codice_interno` unico) con `config.fn_sorgente_livelli` | la testata di un codice sorgente, la parola che la nomina e la colonna del suo numero | `script.fn_sorgente_documento`, che già costruisce la lettura dal catalogo |
  | `script.fn_get_messaggio` | la frase del catalogo nella lingua di sessione, col ripiego su `it` | `fn_log_and_raise_error`, `vendite.fn_ddt_riga_componenti_preview`, tre file del backend |

  **I fatti, riga per riga**:

  * **A1-11, la catena d'area.** `fn_resolve_livello_area` la scrive per un'area (gate di contesto, veste
    OPERATORE, area a catalogo e accesa, super admin, override valido, ereditato, BLOCCATO).
    `fn_get_user_permissions_map` la riscrive per tutte le aree accese, con un `CASE` suo; il COMMENT dice «stessa
    catena di». `fn_get_permessi_riepilogo_aree` chiama il resolver una volta per (operatore, area). Nel backend
    `permissions_resolver.py:393-406` rilegge override ed ereditato per sapere se il livello è una scelta o il
    default: la domanda è un'altra, le due sedi lette sono le stesse. Le due copie oggi rispondono uguale: la mappa
    non rifà il passo dell'area accesa perché filtra `af.attivo`.
    **Proposta**: `script.fn_get_permessi_effettivi_aree(p_auth_user_id, p_area_schema_db DEFAULT NULL)`, gemella
    delle altre due: una riga per area con `livello_override`, `livello_ereditato`, il profilo che lo dà, `livello`
    e `scelto` (c'è un override o un profilo, anche BLOCCATO). Con l'area valorizzata risponde una riga anche per
    un'area fuori catalogo, BLOCCATO, come fa la gemella delle azioni. Il resolver, la mappa e il riepilogo la
    leggono; la copia nella mappa si ritira nello stesso giro. I contratti letti dal backend non cambiano. Al team
    BE va la richiesta di leggere `scelto` dalla funzione invece che dalla sua query (§7, al via).
  * **A1-12, «il livello arriva al minimo».** `fn_guard_livello` e `fn_guard_livello_area` scrivono
    `v_livello IS NULL OR p_livello_minimo IS NULL OR v_livello > p_livello_minimo`, che è la negazione esatta di
    `fn_area_consente_azione`, NULL compresi. **Proposta**: i due guard la chiamano. Resta il nome (D-SP-1): dice
    «area» e «azione», e nel guard dell'oggetto il livello passato è quello dell'oggetto.
  * **A2-9, quale veste si guarda.** Gli indici unici dicono che per una credenziale, e per un `soggetto_ruolo`, la
    veste OPERATORE accesa è al più una: le regole divergono solo fra le spente.
    `fn_get_auth_user_id_for_risorsa_umana` ordina `attivo DESC, id DESC`, il BB `attivo DESC, data_insert DESC, id
    DESC`. Il BB non si può chiamare così com'è: entra dalla credenziale, la funzione entra dal `soggetto_ruolo`
    della risorsa umana. L'unico lettore DB è `anagrafiche.fn_notify_cambio_reparto`, che mette l'`auth_user_id`
    nel NOTIFY. `fn_denominazione_della_credenziale` fa un'altra domanda (il nome di una persona, fra vesti di tipi
    diversi) e il suo COMMENT dichiara l'ordine: non è una copia (D-SP-2).
  * **C1-B4 e D-25, lo stato della testata.** I sette rami-documento di `fn_get_stato_testata_documento` ricopiano
    due cose già dichiarate: testata, colonna di stato e vocabolario (`fn_doc_stato_modello`), e parola più colonna
    del numero (`config.sorgenti.etichetta`, `label_selector`). Confrontati uno a uno il 2026-12-23, coincidono:
    DDT, Ordine, Contratto, Reso e Preventivo su `numero`, Offerta e Commessa su `codice`. Fuori dal catalogo
    restano due cose: il suffisso « rev. n» del preventivo e il ramo `EMAIL`, che non ha un vocabolario e usa
    l'oggetto come etichetta. La fattura sta nel modello e nelle sorgenti ma non ha un ramo: chi la passa riceve
    `E_DOC_TIPO_NON_GESTITO`. È la divergenza che la copia produce; al via si legge chi la può passare fra i tre
    lettori che ricevono il documento come parametro (`fn_documento_ritira_legami`, `fn_articolo_riga_contesto`,
    `fn_check_listino_cambiabile`). La funzione è `SECURITY DEFINER` e la chiamano 23 funzioni, fra cui i lock
    «solo in bozza» montati su una cinquantina di tabelle di righe, note e indirizzi: gira a ogni riga scritta.
    Il ripiego dell'etichetta, `COALESCE(etichetta, …)`, è riscritto in tre chiamanti (D-25). Scelta D-SP-3.
  * **G-30, il messaggio nella lingua di sessione.** La riga del catalogo si legge in quattro query fra
    `fn_get_messaggio`, `fn_log_and_raise_error` (due volte: la frase dal BB, poi causa e soluzione da sé) e
    `fn_log_error_only` (due volte, la seconda per `E_MESSAGGIO_NON_DEFINITO`). **Proposta**: un BB che rende la
    riga (`messaggio`, `causa`, `soluzione`) per codice e lingua, letto dalle tre. Le due funzioni che registrano
    sono quelle che Q-S-17 riscrive (D-SP-4).

  **Le scelte per Tid** (accolte tutte e quattro come proposte, 2026-12-23):

  | Id | Domanda | Proposta |
  | --- | --- | --- |
  | D-SP-1 | `fn_area_consente_azione` cambia nome, ora che la leggono anche i due guard di livello? | **Sì**, un nome che dice la regola (`fn_livello_arriva_al_minimo`), col vecchio ritirato nello stesso giro. Il backend la chiama in un punto (`amm_software_repository.py:1030`): il pannello permessi resta rotto finché il BE non cambia il nome, e la richiesta va nel §7. L'altra strada: il nome resta e il COMMENT dice che vale per ogni livello |
  | D-SP-2 | `fn_get_auth_user_id_for_risorsa_umana`: stesso ordine del BB, o un ordine suo dichiarato? | **Lo stesso del BB** (`data_insert`, poi `id`), detto nel COMMENT come regola del BB, con un pgTAP che costruisce due vesti spente. Una sede sola dell'ordine chiederebbe un BB che entra da tutte e due le chiavi: per un lettore solo non lo propongo |
  | D-SP-3 | `fn_get_stato_testata_documento` diventa generica (lettura costruita dal catalogo), o restano i rami con un presidio che li confronta col modello? | **Generica**: testata da `config.sorgenti`, stato da `fn_doc_stato_codice`, etichetta da `etichetta` e `label_selector`; restano scritti a mano il ramo `EMAIL` e il suffisso del preventivo; il ripiego di D-25 entra nella funzione e le tre copie si ritirano. Una testata nuova entra dal modello e dalle sorgenti, e la fattura smette di essere rifiutata. Il costo: la lettura diventa dinamica dentro i trigger di riga. Prima dell'apply si misura sullo scratch contro i rami di oggi; se la misura smentisce, si torna ai rami col presidio |
  | D-SP-4 | G-30 si fa adesso o dentro il giro di Q-S-17? | **Dentro Q-S-17**: sono le stesse due funzioni, `fn_log_and_raise_error` ha 928 chiamanti, e riscriverla una volta sola dimezza il rischio. In questo giro resta fuori |

  **Il giro, come era proposto**: un BB nuovo e tre lettori riscritti (A1-11); il rinomino, i due guard e i
  tre lettori del nome vecchio (A1-12); una funzione (A2-9); la funzione generica e i tre chiamanti di D-25 (C1).
  Una quindicina di changeSet, tutti in `20_code/script`, nessun dato. I numeri `20261223-31` … `-40` sono occupati
  dal cantiere della fattura numerata e non inviata: serve un range di venti. pgTAP: i file che già provano
  resolver, mappa, guard e stato della testata (27 nominano queste funzioni) restano il presidio del comportamento
  invariato, e al via si scelgono quelli da lanciare; nuovi i casi della gemella delle aree,
  delle due vesti spente e della fattura nella funzione generica.

  **Guide verificate** (`scripts/guide_coinvolte.py` sui quindici oggetti, 2026-12-23: 14 guide, nessuna nota di
  dominio). `architettura-permessi-e-autorizzazioni` (§7.4 e l'elenco delle sedi): **guida indietro** se nasce la
  gemella delle aree e se cambia il nome di D-SP-1, si aggiorna nel giro. `modello-documento-di-vendita` (riga 368):
  **coerente**, lo stato e l'etichetta restano quelli. `Messaggi-di-Errore-e-Generazione-Log`: tocca a G-30, fuori da
  questo giro. `contratto-guc-app`: **coerente**. Le altre dieci nominano `fn_log_and_raise_error` o i guard come
  chiamati: **coerenti**, i contratti non cambiano. Nomi che nessuna guida cita: `fn_area_consente_azione`,
  `fn_get_user_permissions_map`, `fn_get_permessi_riepilogo_aree`, `fn_veste_di_riferimento`,
  `fn_get_auth_user_id_for_risorsa_umana`; i primi tre entrano nell'elenco delle sedi della guida dei permessi
  quando la si aggiorna. Dalla verifica (2026-12-23): `sorgente-polimorfa` entra nell'elenco, perché dal `-53` il
  lettore della testata legge `config.sorgenti` (`etichetta`, `label_selector`). **Coerente**: la guida dice già che
  nessuna funzione tiene un elenco di documenti scritto dentro, e il lettore a rami era l'eccezione.

  **Esito: scritto e provato sullo scratch (2026-12-23).** Diciassette changeSet, `20261223-41` … `-57`, sedici in
  `20_code/script` e uno in `20_code/dbops`; nessun dato. Dalla verifica critica altri due, di solo COMMENT: `-58` in
  `20_code/script` e `-59` in `00_schema/config` (vedi «Esito della verifica critica»). Il numero `-60`, che era uno scheletro riservato, è ora il changeSet
  della fixture delle vesti in `20_code/dbops` (punto 3 qui sotto): in tutto venti changeSet, `-41` … `-60`.

  | changeSet | Che cosa fa |
  | --- | --- |
  | `-41` | nasce `script.fn_get_permessi_effettivi_aree`, la sede della catena d'area: per ogni area livello che vale, override, ereditato col suo profilo, `accesa`, `scelto` |
  | `-42`, `-43`, `-44` | `fn_resolve_livello_area`, `fn_get_user_permissions_map` e `fn_get_permessi_riepilogo_aree` la leggono; la copia della catena nella mappa è ritirata |
  | `-45` | nasce `script.fn_livello_arriva_al_minimo` (D-SP-1) |
  | `-46`, `-47`, `-48` | `fn_get_permessi_effettivi_azioni`, `fn_check_azione_processo` (solo il COMMENT lo nomina) e `dbops.fn_pgtap_concedi_azione` passano al nome nuovo |
  | `-49`, `-50` | `fn_guard_livello` e `fn_guard_livello_area` la chiamano invece di riscrivere il confronto |
  | `-51` | ritira `fn_area_consente_azione`; la preCondition ferma l'apply se una funzione la nomina ancora |
  | `-52` | `fn_get_auth_user_id_for_risorsa_umana` con l'ordine di `fn_veste_di_riferimento` (D-SP-2), `BEGIN ATOMIC` |
  | `-53` | `fn_get_stato_testata_documento` dal catalogo (D-SP-3): stessa firma, stesso contratto, `SECURITY DEFINER` e `search_path` ripetuti |
  | `-54` | nasce `script.fn_doc_etichetta`, il ripiego di D-25 |
  | `-55`, `-56`, `-57` | `fn_articolo_riga_contesto` e i due guard della data di consegna leggono `fn_doc_etichetta` |
  | `-60` | `dbops.fn_pgtap_imposta_veste` scrive anche `data_insert`: serve al caso delle due vesti spente (A2-9) |
  | `-58`, `-59` | dalla verifica: i COMMENT di `script.fn_get_user_actions_map` e della colonna `config.azioni_processo.livello_minimo_area` nominano `fn_livello_arriva_al_minimo` |

  **Tre cose che Tid deve sapere prima dell'apply.**

  1. **Il ripiego di D-25 non è entrato nel lettore: è un BB a sé, `script.fn_doc_etichetta`.** È uno scarto dalla
     proposta accolta di D-SP-3. Il lettore risponde zero righe quando la testata non c'è, e i suoi chiamanti contano
     su quel segnale (il blocco delle righe lo legge come cancellazione a cascata): un ripiego dentro il lettore
     l'avrebbe tolto. **Cambia una frase**: a testata assente il ripiego dice la parola della sorgente
     (`config.sorgenti.etichetta`), «Offerta #12», dove prima riscriveva il codice, «Offerta Commerciale #12». Il
     pgTAP che fissava la frase vecchia è allineato (`vendite/test-grammatica-eccezioni-codice-sorgente-v1`, caso 12).
  2. **La misura di D-SP-3** (fatto datato: scratch `zeroerp_ruoli`, 2026-12-23, 20.000 chiamate per tre giri su un
     ordine in bozza): il lettore a rami costa circa 13 microsecondi a chiamata, quello dal catalogo circa 122. La
     differenza è la lettura costruita, che si ripianifica a ogni chiamata. Sono circa 0,1 millisecondi in più per
     ogni riga che passa dai guard di riga. La proposta accolta diceva «se la misura smentisce, si torna ai rami col
     presidio»: per me non smentisce, ma la soglia è di Tid.
  3. **Il test di A2-9 non costruisce il caso in cui l'ordine conta** (due vesti OPERATORE spente dello stesso
     `soggetto_ruolo`, con data e id in ordine opposto): i guard e l'audit delle vesti non lo lasciano fabbricare
     senza scavalcarli. La proposta di D-SP-2 parlava di «un pgTAP che costruisce due vesti spente». Il test confronta
     l'`ORDER BY` delle due funzioni, testo contro testo, e prova il comportamento su veste accesa, veste spenta e
     risorsa assente. Il limite è scritto in testa al test e nella pagina della funzione.
     **Chiuso il 2026-12-23, su richiesta di Tid: il caso è costruito.** I guard non c'entravano: mancava solo
     il modo di scrivere `data_insert`, che in una transazione sola nasce uguale per tutte le vesti (il DEFAULT
     è `now()`), mentre l'applicazione non aggiorna `identita_digitali` direttamente. `20261223-60` aggiunge
     `data_insert` alle colonne che `dbops.fn_pgtap_imposta_veste` scrive (corpo vivo, una voce in più
     nell'elenco; attributi e permessi invariati). Il test ha due casi in più, 7 e 8: una seconda veste
     OPERATORE nasce con un altro operatore (id più alto, un'altra credenziale), si spegne, passa sul
     `soggetto_ruolo` del primo e nasce un giorno prima; la funzione deve rendere la credenziale del primo.
     Provato sullo scratch nei due versi: con la funzione di prima il caso 8 è rosso (vinceva l'id più alto),
     con `-52` il test è 8 su 8. Gli altri 25 pgTAP che usano la fixture sono senza differenze prima e dopo.

  **pgTAP.** Nuovi: `script/test-permessi-effettivi-aree-v1` (16, runner owner: fabbrica due aree), `script/test-stato-testata-dal-catalogo-v1`
  (14), `script/test-veste-della-risorsa-umana-v1` (8, coi due casi delle vesti spente). Ritoccati: `script/test-permessi-tetto-area-v1` (il nome
  nuovo; il caso 5 chiede anche a resolver, mappa e guard di leggere le sedi), `script/test-fn-get-permessi-ereditati-v1`
  (il caso 4: resolver e mappa d'area leggono la catena effettiva, che chiama il BB dell'ereditato),
  `script/test-permessi-riepilogo-aree-v1` (il caso 3 cerca la sede), `vendite/test-grammatica-eccezioni-codice-sorgente-v1`
  (il caso 12, vedi sopra).

  **Che cosa è stato provato**, tutto con `scripts/prova_changeset.py` sullo scratch, in `ROLLBACK`:

  * i diciassette changeSet in fila: eseguiti per intero, catalogo identico prima e dopo. La preCondition del `-51`
    letta sullo stato di oggi dà 3 (i tre lettori del nome vecchio): diventa 0 dopo `-46` … `-48`, e all'apply la
    valuta Liquibase a quel punto;
  * i tre pgTAP nuovi verdi sopra l'estratto (16, 14, 6);
  * la regressione: 175 pgTAP, quelli che nominano le funzioni toccate e i tre presidi `dbops` su riferimenti morti,
    `search_path` dei DEFINER e DEFINER senza PUBLIC, ognuno senza e con l'estratto. 154 verdi con l'estratto; 20
    con gli stessi rossi senza e con (da owner sullo scratch i test di perimetro lo sono per costruzione: li lancia
    Tid col runner); uno, `vendite/test-documenti-numerazione-trasloco-v1`, lo strumento non lo lancia perché non apre
    con `BEGIN;`. Tre rossi nati dal giro, tutti nei test e tutti corretti: i due casi di forma dei test ritoccati e
    la frase del ripiego;
  * le rollback: i diciassette in avanti, poi le diciassette rollback in ordine inverso, e le funzioni tornano quelle
    di prima per corpo, COMMENT e GRANT (confronto funzione per funzione; cambia solo l'ordine delle voci nell'ACL di
    `fn_area_consente_azione`, a parità di privilegi);
  * la mutazione: cinque difetti iniettati nei changeSet (area spenta giudicata dopo il super admin, override scaduto
    che vale, `scelto` senza l'override, preventivo senza revisione, ordine per solo id) e cinque rossi;
  * i cancelli: `guardrail_forme_changeset`, `guardrail_comment_al_presente`, `guardrail_pgtap_preambolo`,
    `guardrail_pgtap_testo_catalogo` verdi. Il `-53` dichiara in testa l'eccezione di dominio per «rev.» nel COMMENT
    (è il formato dell'etichetta del preventivo), come già `20261113-30`.

  **Non fatto, e di chi è**: i pgTAP col runner su dbdev e l'apply (Tid); la doc auto-generata, dopo l'apply (la
  pagina `funzioni/fn_area_consente_azione.md` sparisce lì; la pagina `manual/` è già ritirata, e al suo posto c'è
  `manual/fn_livello_arriva_al_minimo.md`); la verifica critica (`/verifica-db`, sessione nuova).

  **Pagine e guide.** Nuove in `script/manual/`: `fn_get_permessi_effettivi_aree`, `fn_livello_arriva_al_minimo`,
  `fn_doc_etichetta`. Aggiornate: i due guard, la catena delle azioni, resolver, mappa e riepilogo d'area, la veste
  della risorsa umana, il lettore della testata, i tre chiamanti dell'etichetta, e `dbops/manual/fn_pgtap_concedi_azione`;
  dove il giro chiude un «Che cosa oggi non copre», la sezione è tolta. Guida `architettura-permessi-e-autorizzazioni`:
  le due sedi nuove nell'elenco, nel §3 e nel §7.3 (2026-12-23). `mappa-concentrica-changelog` nomina il nome vecchio
  in una voce datata del 31-10: è storia, resta.

  **Esito della verifica critica (2026-12-23, `/verifica-db`, sessione di revisione).** Niente è applicato: il
  `databasechangelog` di dbdev e dello scratch si ferma a `20261223-40`.

  * **Trovato e corretto: due COMMENT sul nome ritirato.** `script.fn_get_user_actions_map` e la colonna
    `config.azioni_processo.livello_minimo_area` nominano `script.fn_area_consente_azione` nel COMMENT. Il corpo non
    la chiama, quindi la preCondition del `-51` non li vede: dopo l'apply avrebbero indicato una funzione che non c'è.
    Scritti `20261223-58` (`20_code/script`) e `-59` (`00_schema/config`, che da zero gira prima del `20_code`: è un
    testo, non una dipendenza), al posto di due scheletri. Cercato sul catalogo di dbdev: nessun altro COMMENT, vista,
    policy o dipendenza nomina il nome vecchio.
  * **Confermato, senza correzioni:**
    * i corpi e i COMMENT di tutte le rollback, confrontati col vivo di dbdev funzione per funzione: uguali;
    * gli attributi fuori dal corpo (§13.7: `COST`, `ROWS`, `SET`, `SECURITY`, volatilità, proprietario, ACL), letti da
      `pg_proc` prima e dopo l'estratto: invariati su tutte le funzioni riscritte, e una sola firma per nome (i `%TYPE`
      nuovi delle firme si sciolgono negli stessi tipi);
    * la prova: i diciannove changeSet in fila eseguiti per intero, catalogo identico dopo; i tre pgTAP nuovi e i
      quattro ritoccati verdi (16, 14, 6, 27, 16, 37, 12), lanciati anche col `search_path` del runner;
    * `config.sorgenti`: le sette parole e le sette colonne del numero coincidono coi rami ritirati (letto su dbdev);
      `label_selector` ha il CHECK di identificatore e `target_table` è `regclass`, quindi la lettura costruita del
      `-53` non riceve mai testo libero, anche se la tabella la scrive l'applicazione dal pannello;
    * `pre-commit run --files` sul perimetro: verde.
  * **Da sapere, oltre alle tre cose di sopra:** `fn_resolve_livello_area` non ha più le uscite anticipate. Prima il
    super admin, la veste spenta e l'area spenta rispondevano senza leggere override ed ereditato; ora la sede li
    legge sempre e decide nel `CASE`. Il risultato è lo stesso; il costo si guarda su dbdev dopo l'apply, come
    applicazione (§13.1), perché il resolver è chiamato da ogni guard d'area (la misura può solo smentire).
  * **Corretto in un secondo passo (2026-12-23, chiesto da Tid):** il COMMENT dei due guard della data di consegna
    diceva «TG_ARGV[0] = documento (ORDINE, PREVENTIVO)», mentre il montaggio passa `ORDINE_VENDITA`, e portava una
    data. `20261223-56` e `-57`, che riscrivono quelle due funzioni e non erano applicati, portano ora anche il
    COMMENT al presente (col codice della sorgente giusto e `script.fn_doc_etichetta` come fonte dell'etichetta); la
    rollback rimette il testo vivo. Riprovati sullo scratch: `test-data-consegna-vs-data-documento` 22 su 22,
    `test-date-consegna-ordine` 13 su 13, senza differenze.

### 4.5 La riga Q-S-18 della tabella, com'era

| Decisione | Che cosa si costruisce | Scoperte |
| --- | --- | --- |
| Q-S-18 | l'esecuzione delle trigger function DEFINER tolta all'app, nei nove schemi | G-8, §5.1 |

### 4.6 La mappa: le righe C2, EH e F, com'erano

| Area | BB e sedi uniche (§4.4) | Aspetta una decisione (§4.5) |
| --- | --- | --- |
| C2 | C2-8 … C2-11 | — |
| EH | EH-2 | — |
| F | F-13, F-14, F-19 | F-4 |

### 5. Le decisioni per Tid: le righe costruite (Q-S-5, Q-S-8, Q-S-10, Q-S-18)

| # | Che cosa si costruisce | Giro |
| --- | --- | --- |
| Q-S-5 | la colonna dell'emittente si dichiara nel catalogo (`emittente_selector`) | §4.4 |
| Q-S-8 | `fn_get_testata_id_di_riga` legge righe e FK da `config.sorgenti` | §4.4 |
| Q-S-10 | il BB «proposto da parametro», guidato da `config.parameter_fk_surrogate`, coi nomi parlanti come involucri | §4.4 |
| Q-S-18 | l'esecuzione delle trigger function DEFINER tolta all'app, dal loop dei grant (linee guida SQL §11.8), in un giro suo. ⚠️ La metà su `fn_log_error_only` (passa a `zeroerp_owner` e perde `PUBLIC`) è **ritirata** da D-TF-2 (Tid, 2026-12-23): la funzione resta l'eccezione di linee guida SQL §11.8 | §4.5, §5.1, §5.2 |

### 5.1 Il censimento per Q-S-18

Fatto il 2026-12-20 sul catalogo di dbdev, in sola lettura; quello di Q-S-15, costruita nel giro 1b, è
nell'archivio, §5.1. Sono letture di struttura (vincoli, ACL, `prosecdef`); i
conteggi sono fatti datati.

**Q-S-18, le trigger function DEFINER eseguibili dall'app.**

* Le trigger function `SECURITY DEFINER` sono 26, in nove schemi: `anagrafiche` 11, `script` 4, `pagamenti` 3,
  `magazzino` 2, `vendite` 2, `catalogo`, `config`, `documenti` e `pratiche` 1 ciascuno.
* `zeroerp_app` ne può eseguire 25, e nessuna di queste controlla il proprietario della tabella. La sola fuori è
  `script.trgfn_storico_generic`, che ha l'esecuzione tolta e il controllo `fn_is_proprietario_tabella`.
* In `script` le tre esposte sono `trgfn_seed_primo_impianto`, `trgfn_sorgente_in_uscita` e
  `trgfn_righe_rinumera_dopo_cancellazione`.
* L'app può creare tabelle in un solo schema, `django`: è lì che potrebbe montarne una. Il privilegio di esecuzione
  si controlla quando il trigger si crea, non quando scatta: toglierlo all'app non ferma i trigger montati.
* `fn_log_error_only`: fra le 57 funzioni DEFINER di `script` è la sola di proprietà di `postgres` e la sola
  eseguibile da `PUBLIC`. ⚠️ Il testo di Q-S-18 dice «che è la regola dello schema»: per le funzioni DEFINER non lo è.

⚠️ Due righe qui sopra sono corrette dal §5.2 (2026-12-23): l'app monta un trigger anche su una tabella temporanea,
non solo in `django`; e `fn_log_error_only` è di `postgres` e aperta a `PUBLIC` per una decisione scritta, non per
una dimenticanza.

### 5.2 Q-S-18: il censimento alla ripresa e l'analisi (2026-12-23)

Sola lettura sul catalogo di dbdev, a `20261223-63` applicato. Niente YAML scritto. Sono letture di struttura (ACL,
`prosecdef`, proprietario, ACL di default); i conteggi sono fatti datati.

**Che cosa esiste già.**

| Oggetto | Che cosa garantisce | Presidio |
| --- | --- | --- |
| il loop `90_end/ci_apply/20260205-41`, ramo delle funzioni | dà `EXECUTE` all'app su ogni funzione del migratore, per nome; toglie `PUBLIC` a ogni DEFINER, **per specie** (Tid, 2026-11-29) | `dbops/test-definer-senza-public-v1` |
| `v_fn_riservate`, nel loop, nel provisioning (fase `post`) e nei forward | toglie `EXECUTE` a `PUBLIC` e all'app, **per nome**. Una sola trigger function ci sta: `script.trgfn_storico_generic` (`20261128-51`) | `storico/test-storico-scritto-dal-proprietario-v1` |
| il guard nel corpo di `trgfn_storico_generic` | risponde solo per una madre del proprietario (`fn_is_proprietario_tabella`) | lo stesso |
| `dbops.sec_functions_owner` e linee guida SQL §11.8, «Eccezione» | le DEFINER di `postgres` restano di `PUBLIC`, non si chiudono con l'ACL, e il presidio lo dichiara | `dbops/test-definer-senza-public-v1`, test 2 |
| ACL di default del migratore, in ogni schema | ogni funzione nuova **nasce** con `EXECUTE` all'app: la chiude solo la passata `ci_apply` | — |

**Il censimento regge.** Le trigger function DEFINER sono ancora 26 nei nove schemi, tutte di `zeroerp_owner`, tutte
col `search_path` fissato. L'app ne esegue 25, e nessuna delle 25 ha il controllo del proprietario. `PUBLIC`,
`zeroerp_job` e `zeroerp_log` non ne eseguono nessuna. Le INVOKER restano fuori: montate dall'app girano come l'app.

**Tre fatti nuovi.**

* **La tabella temporanea.** `zeroerp_app` ha `TEMP` sul database: il trigger lo monta anche su una tabella
  temporanea sua, senza passare da `django`. La chiusura con l'ACL copre tutti e due i casi. Ne viene un caso
  costruibile nel pgTAP **come app**: `CREATE TEMP TABLE`, poi `CREATE TRIGGER … EXECUTE FUNCTION` su una delle 25,
  atteso `42501`.
* **La funzione di domani.** Per le ACL di default una trigger function DEFINER nuova nasce eseguibile dall'app.
  Un elenco per nome la lascerebbe aperta finché qualcuno non la aggiunge in tre sedi.
* **`fn_log_error_only` non si può costruire come dice Q-S-18.** Vedi D-TF-2.

**Il piano, se D-TF-1 è la strada per specie.** Un changeSet forward in `90_end` che toglie `EXECUTE` a `PUBLIC` e
all'app sulle trigger function DEFINER del migratore; nel loop, lo stesso criterio accanto a quello delle DEFINER,
senza il `GRANT` all'app; nel provisioning, fase `post`, il blocco gemello, perché il `GRANT … ON ALL FUNCTIONS` che
lo precede le riapre; la voce `script.trgfn_storico_generic` esce dai due elenchi per nome, che la specie copre. Un
pgTAP nuovo di postura in `dbops`: il criterio sul catalogo, la prova che non guarda il vuoto, il caso della tabella
temporanea come app. Nessun corpo si ricrea: i 25 non prendono il guard del proprietario, come dice la proposta
accolta. Linee guida SQL §11.8 prende il capoverso. Nessuna ricaduta su BE e FE: l'app non crea trigger.

**Le scelte per Tid.**

| # | Domanda | Proposta |
| --- | --- | --- |
| D-TF-1 | La chiusura si dichiara per specie (trigger function DEFINER) o per nome (25 voci in `v_fn_riservate`)? | Per specie, come le DEFINER e `PUBLIC` dal 2026-11-29: vale per la funzione di domani. `trgfn_storico_generic` esce dagli elenchi per nome |
| D-TF-2 | `fn_log_error_only` «passa a `zeroerp_owner` e perde `PUBLIC`» (Q-S-18, 2026-12-20): revoca la decisione del registro e l'eccezione di §11.8 (2026-09-26, confermata il 2026-11-29) senza citarle | Si ritira questa metà di Q-S-18: la funzione resta l'eccezione dichiarata |

Perché D-TF-2. Il proprietario: il registro la vuole di `postgres` perché il canale `dblink` legge il servizio e la
password dalla casa di `postgres`, e la guida `Messaggi-di-Errore-e-Generazione-Log` dà `2F003` quando il
proprietario non è superuser (letto dalla guida e dal registro, non riprovato). `PUBLIC`: la chiamano
`fn_log_and_raise_error`, che è INVOKER, due trigger function INVOKER di `dbops` e undici `fn_run_automations_*`.
Chiunque sollevi un errore deve poterla eseguire, e `zeroerp_job` e `zeroerp_log` oggi la ricevono solo da
`PUBLIC`: tolto quello, sotto un job ogni errore diventerebbe `42501`. Togliere il superuser dal canale di log è un
tema del canale, non di questo giro.

**Guide verificate** (`scripts/guide_coinvolte.py --oggetti`, 11 guide e 2 note, lette nei passi che nominano gli
oggetti): `Messaggi-di-Errore-e-Generazione-Log` §«Hardening ownership funzioni» è **contraddetta** dalla seconda
metà di Q-S-18 (D-TF-2; coerente se si ritira); `architettura-permessi-e-autorizzazioni` §«Le porte»,
`automazione-db`, `storicizzazione-tabelle`, `audit-e-tracciabilita`, `sorgente-polimorfa`, `righe-del-documento`,
`messaggi-audit`, `processi-pgagent-funzionali`, `generazione-cliente`, `gestione-degli-indirizzi` e le due note:
**coerenti**, nominano le funzioni per ciò che fanno e non per chi le esegue. La sede della regola è linee guida SQL
§11.8, che si aggiorna nel giro.

**Le scelte di Tid (2026-12-23).** D-TF-1 e D-TF-2 accolte come proposte: la chiusura è per specie, e la metà di
Q-S-18 su `fn_log_error_only` è ritirata. Range `20261223-76` … `-81`.

**Esito (2026-12-23): scritto e provato sullo scratch, non applicato.**

| Sede | Che cosa |
| --- | --- |
| `90_end/20261223-76` | il forward: toglie `EXECUTE` a `PUBLIC` e all'app su ogni funzione trigger DEFINER del migratore. Idempotente. La rollback ridà l'`EXECUTE` all'app, tranne che sullo storico, già chiuso da `20261128-51` |
| il loop `90_end/ci_apply/20260205-41` | il campo `fn_trigger_definer` e un ramo in testa: la specie non riceve il `GRANT` e perde `PUBLIC` e l'app. `script.trgfn_storico_generic` esce da `v_fn_riservate` |
| `scripts/sql/provision_zeroerp.sql`, fase `post` | il blocco gemello dopo il `GRANT … ON ALL FUNCTIONS`; lo storico esce dall'elenco per nome |
| `db/pgtap/dbops/test-trigger-definer-non-montabili-v1.sql` | nuovo, 5 test: il criterio non è vuoto; nessun `EXECUTE` fuori dal proprietario nell'ACL; l'app non ne esegue nessuna; il gemello (un trigger proprio sulla tabella temporanea si monta); nessuna delle funzioni si lascia montare |
| documenti | linee guida SQL §11.8 e linee guida dei trigger (la regola); le pagine `manual/` di `trgfn_seed_primo_impianto` (esce la riga di G-8 da «Che cosa oggi non copre») e di `trgfn_storico_generic`; l'intestazione del pgTAP dello storico |

Senza l'eccezione del registro delle funzioni di `postgres`: quelle restano di `PUBLIC` perché qualcuno le chiama, e
una funzione trigger non la chiama nessuno. Oggi nessuna funzione trigger DEFINER è di `postgres`: se ne nasce una,
il forward e il loop non la possono chiudere e il presidio lo dice.

**Le prove**, con `scripts/prova_changeset.py` sullo scratch, in rollback:

* forward e loop nuovo: il pgTAP nuovo passa da 3 su 5 a 5 su 5; `test-storico-scritto-dal-proprietario-v1`,
  `test-definer-senza-public-v1` e `test-seed-primo-impianto-postura-v1` senza differenze;
* **mutazione del loop**: forward e loop di prima, il pgTAP torna rosso sui test 2 e 3. Senza la modifica del loop
  il forward muore alla prima passata;
* **mutazione del provisioning** (simulato: il `GRANT` largo, poi il blocco preso dal file): col blocco verde,
  senza blocco rosso, e cade anche il test 3 dello storico;
* forward e rollback: lo stato torna quello di prima, lo storico resta chiuso;
* il pgTAP nuovo lanciato **come app** sullo scratch, prima dell'apply: rossi 2, 3 e 5, verdi 1 e 4. È la prova in
  rosso del test 5, che dal proprietario si salta dichiarandolo.

**Che cosa non è provato.** Il test 5 in verde: chiede l'app su un database col forward applicato, cioè il runner
dopo l'apply. Il provisioning vero, da superuser: è provato il suo `SELECT`, eseguito come proprietario. Il migrate
da zero.

**Per l'apply.** Dopo il migrate serve la passata `ci_apply` (`make db-ci-apply`): il loop è `runAlways` e porta la
regola. Poi i pgTAP col runner: il nuovo, quello dello storico, `test-definer-senza-public-v1`. I segnaposto
`20261223-77` … `-81` restano per la verifica e si tolgono ad apply fatto.

**Ricadute su BE e FE.** Nessuna: censito dal DB in lettura, il backend non crea trigger.

**Esito della verifica critica (2026-12-23, `/verifica-db`, sessione di revisione).** Niente era applicato
(`databasechangelog` di dbdev e dello scratch fermo a `20261223-63`). Riletti forward, loop, blocco del provisioning
e pgTAP; riprovato sullo scratch: forward più loop, e il loop **da solo** (la strada di un database ricostruito),
portano il pgTAP nuovo da 3 su 5 a 5 su 5 (il 5 saltato, dal proprietario); `test-storico-scritto-dal-proprietario-v1`
e `test-definer-senza-public-v1` senza differenze. Nel provisioning nessun `GRANT EXECUTE` largo viene dopo il blocco
nuovo. Le mutazioni e la corsa come app non sono state rifatte.

* **Corretto**: in `docs/it/linee-guida-trigger.md` il punto nuovo era stato inserito **in mezzo** al punto
  precedente, staccandone le ultime due righe («Ogni guard su una tabella così si rilegge…»), che finivano sotto la
  regola delle funzioni trigger DEFINER. Rimesso dopo.
* ⚠️ **I segnaposto `20261223-77` … `-81` non ci sono** nel working tree: esiste solo `-76`. Il range dichiarato
  occupato qui sopra non lo è, e `scripts/prossimo_changeset.py` darebbe `-77` alla prima sessione che lo chiede. La
  verifica non ne ha avuto bisogno. **Deciso da Tid (2026-12-23): da `20261223-77` in poi i numeri sono liberi.**

**Dopo l'apply (riferito da Tid, 2026-12-23).** `20261223-76` è applicato, i pgTAP sono verdi col runner, la doc
autogenerata è rigenerata. Col runner che gira come applicazione il test 5 (nessuna delle funzioni si lascia
montare) non si salta più: delle tre voci di «Che cosa non è provato» resta aperto il provisioning vero da
superuser e il migrate da zero, che vede la CI. Le righe «Per l'apply» qui sopra sono storia: i segnaposto non ci
sono e non c'è niente da togliere. Committato su richiesta di Tid lo stesso giorno: il giro è chiuso.

### 5.3 Q-S-1: il censimento alla ripresa e l'analisi (2026-12-23)

Sola lettura sul catalogo di dbdev, a `20261223-76` applicato, e su `backend/`, `frontend/` e `db/pgtap/` in lettura.
Niente YAML scritto. Sono letture di struttura (corpi, `pg_depend`, policy, COMMENT, vincoli); i conteggi sono fatti
datati.

**La storia della decisione.** Q-S-1 (Tid, 2026-12-20) non revoca solo il §4.4 di `sviluppo-multi-face-auth`
(2026-04-18, il registro). Chiude anche due decisioni successive sugli adattatori, che il brief non citava:

* 2026-10-18 (`20261018-32`, `-33`, oggi in linee guida SQL §10.3): le policy smettono di chiamarli e gli adattatori
  «restano per la domanda su un emittente (verbi, guard, backend)». Q-S-1 la **revoca** per questa metà;
* 2026-11-07 (revisione di `dbops`, il registro dei modi): gli adattatori restano scritti a mano, e «il loro ritiro,
  se servirà, è un giro suo con il team BE». Q-S-1 è quel giro: la **completa**.

**Che cosa esiste già.**

| Oggetto | Che cosa garantisce | Presidio |
| --- | --- | --- |
| `script.fn_check_user_emittente_scope(utente, emittente)` | la regola del perimetro su un emittente; non risponde mai NULL | `script/test-scope-emittenti-fail-closed-v1` |
| `script.fn_resolve_emittente_fiscale_id(modo, valore)`, DEFINER, generato dal registro | la strada da una chiave al suo emittente, una per modo; un modo sconosciuto è un errore | `dbops/test-emittente-modi-registro-v1` |
| `dbops.emittente_modi`, 36 modi | la sede dei modi: `contabile`, che non ha adattatore, c'è già | lo stesso, test 13: ogni modo **letterale passato al risolutore** è nel registro |
| `script/test-scope-ef-perimetro-una-volta-per-istruzione-v1`, test 5 | nessuna policy chiama un adattatore `fn_scope_ef_whitelist_via_*` per riga | — |

Il BB di Q-S-1 non aggiunge una regola: dà un nome solo alla composizione delle prime due.

**Il censimento regge, con cinque correzioni.**

* **Gli adattatori che sono la composizione sono 12, non 13.** `via_efba` è un'altra domanda: confronta il perimetro
  in convenzione soggetto-ruolo con `fn_get_ba_emittente_sr_id`, e l'emittente di un conto non è un fatto della riga,
  quindi non è un modo. Un BB `(utente, modo, valore)` non lo sostituisce. Lo chiama solo
  `script.trgfn_doc_guard_emittente_ba` (D-PE-2).
* **Chi li chiama nel DB.** 43 funzioni chiamano uno dei dodici: 31 di `vendite`, 9 di `magazzino`, 3 di
  `anagrafiche`. ⚠️ Corretto scrivendo il passo 1: la prima stesura ne contava 44, con l'helper
  `script.fn_pgtap_emittente_sr_operatore`, che però nomina `via_sr` solo in un commento; non si ricrea adesso, il
  commento si aggiorna quando `via_sr` si ritira (passo 3). Due delle 31 sono `BEGIN ATOMIC`
  (`vendite.fn_listini_attivi_uom_non_convertibili`, `vendite.fn_prezzi_legame_oltre_la_fine`): il corpo non le
  mostra, le dà `pg_depend`, e l'adattatore non si lascia togliere finché non sono ricreate. Nessuna vista e nessuna
  policy li chiama.
* **La composizione scritta sul posto**: 17 volte in 15 funzioni, 14 di `pagamenti` e
  `vendite.fn_applica_cancellazione_fondo_fattura`, coi modi `contabile` (9), `fattura` (4), `soggetto_ruolo` (4).
* **I COMMENT.** Le policy con un COMMENT che nomina un nome da ritirare sono 19, non undici: 11 nominano un
  adattatore `via_*`, 8 la funzione del registro `fn_scope_ef_whitelist`. Con loro i COMMENT di
  `config.user_emittenti_fiscali`, di `magazzino.magazzini.emittente_fiscale_id`, di `fn_check_user_emittente_scope`,
  di `fn_resolve_emittente_fiscale_id` e delle funzioni chiamanti.
* **Il backend chiama un adattatore solo**, `via_sr`, in un punto solo (§7). Gli altri undici non hanno lettori
  fuori dal DB: si possono ritirare senza aspettare il BE.

**Due presidi che il BB accecherebbe.** Il test 13 riconosce i modi dal nome del risolutore: una chiamata
`BB(utente, 'fattura', id)` non la vede, e i 43 chiamanti uscirebbero dal presidio restando verdi. Il test 5 riconosce
gli adattatori dal nome `fn_scope_ef_whitelist_via_*`: il BB in una policy passerebbe. Tutti e due si estendono al
nome del BB **nello stesso changeSet che lo crea**, con la prova in rosso.

**Il registro, per il passo 3.** `config.scope_policy` e `config.identita_scope_bindings` non hanno lettori nel DB:
nessuna vista, nessun corpo (solo un commento in `fn_scope_fornitore_ownership`). Intorno hanno: le due ombre in
`storico`, le righe in `config/storico_set_storicizza.csv` e in `dbops/storico_scope_policy.csv`, il seed
`scope_policy.csv` con `20260418-70`, il backfill `80_data/20260418-71` che è `runOnChange` e **scrive** nei legami,
una policy RLS, i trigger d'automazione. ⚠️ Su un database ricostruito da zero `80_data` gira dopo `00_schema`: il
ritiro segue il precedente del registro dei canali (`80_data/20261106-62`, `vendite/test-registro-canali-ritirato-v1`),
non un `DROP` messo dove il seed lo trova già fatto. Il dettaglio si censisce al via del passo 3. ⚠️ Nei pgTAP e nei
CSV il nome `scope_policy` è quasi sempre `dbops.storico_scope_policy`, un'altra tabella che resta.

**Il piano in tre passi.**

1. **DB.** Il BB, sql `STABLE` `INVOKER` come gli adattatori, coi due presidi estesi, il pgTAP e la pagina. I 43
   chiamanti e le 15 funzioni con la composizione sul posto passano al BB. Si ritirano gli undici adattatori senza
   lettori nel backend, coi loro pgTAP, le pagine `manual/`, i COMMENT e le righe delle guide. `via_sr` resta, senza
   più chiamanti nel DB, per il solo backend.
2. **BE.** La chiamata passa al BB e i due modelli del registro si tolgono (§7).
3. **DB.** Si ritirano `via_sr`, le tre funzioni del registro e le due tabelle, con la sezione «Garanzie ritirate».

Il passo 1 ricrea 58 corpi (43 chiamanti e 15 con la composizione sul posto). Ognuno si prende dal catalogo, e la firma si ri-ancora ai suoi `%TYPE`.

**Le scelte per Tid.**

| # | Domanda | Proposta |
| --- | --- | --- |
| D-PE-1 | Nome e firma del BB | `script.fn_scope_ef_via(p_auth_user_id, p_modo, p_valore)`, come nel censimento (B-13) |
| D-PE-2 | `via_efba` non è la composizione: esce da Q-S-1? | Sì: resta col suo nome e il suo unico chiamante. «Il conto è nel perimetro» ha tre scritture (B-12) ed è un tema del BE, già al §7 |
| D-PE-3 | Il passo 1 tocca i verbi di annullo e di cambio stato di **tutti** i documenti di vendita (preventivo, offerta, contratto, ordine, DDT, reso, commessa, lotto, listino): è il caso del fermo dei temi trasversali | L'ok esplicito: è la sostituzione di un nome con un pezzo comune, nessuna regola cambia. Un giro solo, scritto e provato per famiglia (magazzino, anagrafiche, pagamenti, vendite) |
| D-PE-4 | Sette chiamanti avvolgono l'adattatore in `COALESCE(…, false)`, che non serve: la canonica non risponde NULL | ~~Fuori dal giro~~. Rivista il 2026-12-23, sotto: **dentro il giro** |
| D-PE-5 | Sette verbi del lotto (`fn_annulla_lotto_da_draft`, `fn_riporta_lotto_a_draft`, `fn_cambia_stato_lotto`, `fn_elimina_fattura_da_lotto`, i due `proietta_stato`, `fn_escludi_documento_da_giro`) li nomina anche il passo 2 di [brief-db-fattura-numerata-non-inviata](brief-db-fattura-numerata-non-inviata.md), che aspetta l'ok | L'ordine fra i due giri lo dà Tid. Chi arriva secondo riparte dal catalogo dopo l'apply del primo |

**Le scelte di Tid (2026-12-23).** D-PE-1, D-PE-2, D-PE-3 e D-PE-5 accolte come proposte. Su D-PE-4 Tid chiede
perché fuori dal giro, e la proposta è **rivista: dentro il giro**. Il motivo dato (la prova per confronto dei
corpi) era una comodità della sessione, non una ragione: i corpi si ricreano comunque, e un `COALESCE` lasciato lì
resta un debito che nessun giro riprende. Riletto sul catalogo: gli involucri sono 26 (4 nei controlli
dell'anagrafica, 14 nei verbi di pagamenti, 8 nei verbi di lotto e fattura; la prima rilettura ne contava 21),
tutti in corpi che il passo 1 ricrea. Che non servano lo dice la struttura:
`fn_check_user_emittente_scope` ritorna `fn_scope_ef_perimetro`, che è `perimetro IS NULL OR coalesce(emittente =
ANY (perimetro), false)` e non risponde NULL per nessun ingresso. Il pgTAP del BB lo fissa (utente NULL, valore
NULL, chiave che non si risolve, perimetro vuoto), così la garanzia che gli involucri davano a mano passa al BB.
Un fatto da scrivere nella pagina del BB, che il `COALESCE` non cambia: col perimetro «tutte» (super admin) una
chiave che non si risolve dà `true`; il «non trovato» lo dice il verbo, non il perimetro. Restano il via e il range.

**Guide verificate** (`scripts/guide_coinvolte.py --oggetti`, 5 guide e 2 note; esiti del censimento del 2026-12-20,
rilette oggi `architettura-multi-face-auth` §«Il registro delle regole» e linee guida SQL §10.3):

* `architettura-multi-face-auth`, `architettura-permessi-e-autorizzazioni`, `contratto-guc-app`,
  `risorse-umane-e-accessi`, `storicizzazione-tabelle`: descrivono il registro, che Q-S-1 ritira. **Contraddette, per
  decisione già presa**: si aggiornano nel passo 3;
* linee guida SQL §10.3 («gli adattatori restano per la domanda su un emittente») e §2, `gestione-magazzino` (la riga
  degli adattatori di magazzino): **contraddette, per decisione già presa**: si aggiornano nel passo 1;
* le note `_identificativo-fiscale` e `_veste-esterna` nominano `via_sr`: coerenti fino al passo 3.

**Ricadute su BE e FE.** Al §7, voce Q-S-1, con l'elenco chiuso. Nel frontend nessuna.

#### Esito del passo 1 (2026-12-23)

Scritto e provato sullo scratch. **Non applicato, non committato.**

**Che cosa c'è.**

| ChangeSet | Che cosa fa |
| --- | --- |
| `script/20261223-77` | crea `script.fn_scope_ef_via(utente, modo, valore)`: sql, `STABLE`, `INVOKER`, `COST 5000`, `EXECUTE` all'app |
| `anagrafiche/20261223-78` | 3 funzioni al BB |
| `magazzino/20261223-79` | 9 funzioni al BB |
| `pagamenti/20261223-80` | 14 funzioni al BB (qui c'era la composizione scritta sul posto) |
| `vendite/20261223-81` … `-84` | 32 funzioni al BB: annullo (7), stato (11), lotto e fattura (8), listino (6, due `BEGIN ATOMIC`) |
| `script/20261223-85` | ritira gli undici adattatori che il backend non chiama; la preCondition chiede che nessuna funzione e nessuna policy li nomini più |
| `script/20261223-86` | otto COMMENT che nominavano un adattatore ritirato: sei policy di `vendite`, `config.user_emittenti_fiscali`, `magazzino.magazzini.emittente_fiscale_id` |

* I 58 corpi vengono dal catalogo di dbdev, cambiati nei soli punti della sostituzione: 50 chiamate a un adattatore,
  17 composizioni sul posto, 26 involucri `COALESCE(…, false)` tolti e un `IS TRUE` in
  `pagamenti.fn_prenota_fatture_distinta`. La testata viene dall'ultimo changeSet che dichiara la funzione, coi suoi
  `%TYPE`. 34 COMMENT di funzione sono riscritti al presente, dove nominavano l'adattatore.
* Restano `via_sr` (lo chiama il backend) e `via_efba` (un'altra domanda, D-PE-2).
* pgTAP nuovo: `script/test-fn-scope-ef-via-v1` (16 asserzioni: forma, dentro e fuori perimetro, mai `NULL`, ogni
  modo del registro, modo sbagliato, gli adattatori rimasti, chi scrive la composizione).
* Presidi estesi: il test 13 di `dbops/test-emittente-modi-registro-v1` legge anche il modo passato al BB (nei corpi
  fra apici, negli apici raddoppiati di un `format()` e nelle `BEGIN ATOMIC`); il test 5 di
  `script/test-scope-ef-perimetro-una-volta-per-istruzione-v1` rifiuta il BB in una policy.
* pgTAP adeguati: `rls/test-rls-lotti-satelliti` e `rls/test-rls-listini-satelliti` (chiamavano un adattatore
  ritirato), `dbops/test-comment-al-presente-v1` (l'elenco degli oggetti fuori schema).
* Doc: pagina nuova `script/manual/fn_scope_ef_via`; tolte le pagine `manual/` di `via_commessa`, `via_fattura`,
  `via_magazzino`; aggiornate quelle di `via_sr`, `via_efba`, `fn_check_user_emittente_scope`, le pagine di
  magazzino, listino, anagrafiche e coda di stampa che nominavano un adattatore, le note `_identificativo-fiscale` e
  `_veste-esterna`, le linee guida SQL §10.3, `gestione-magazzino`, `contratto-guc-app`, `api.md` e
  `api_gestione_code`.

**Un fatto di modello fissato nel test e nella pagina.** L'azienda attiva di sessione restringe chiunque: con lei
accesa una chiave che non si risolve dà «no» anche al super admin. Senza, al super admin dà «sì». Il COMMENT del BB
lo dice così.

**Che cosa è provato**, sullo scratch `zeroerp_ruoli`, con `scripts/prova_changeset.py`, in `ROLLBACK`:

* i dieci changeSet girano per intero; dopo `-77` … `-84` la preCondition di `-85` legge 0 (prima 40);
* per le 58 funzioni, prima e dopo: argomenti, risultato, `SECURITY`, volatilità, `SET`, `COST`, `ROWS`, parallelismo,
  ACL e proprietario identici; il corpo cambia solo nelle righe della sostituzione; il corpo di partenza dello
  scratch è uguale a quello di dbdev;
* la rollback, simulata dall'ultimo al primo, riporta funzioni, COMMENT e adattatori allo stato di partenza (cambia
  solo l'ordine delle voci nell'ACL degli adattatori ricreati);
* il pgTAP del BB: 16 su 16; i due presidi: verdi, e **rossi sotto mutazione** (un modo finto in tre forme per il
  test 13, il BB in una policy per il test 5, il BB che risponde `NULL` per i test 7 e 8 del suo pgTAP);
* 21 pgTAP di regressione (uno per ogni funzione ricreata che un test nomina, più `test-riferimenti-morti-v1`,
  `test-catalogo-messaggi-errore-completo`, `test-security-definer-search-path-v1`,
  `test-definer-senza-public-v1`): nessun rosso nuovo;
* i guardrail delle forme, dei COMMENT al presente, di `runOnChange`, del preambolo e del testo di catalogo.

**Che cosa NON è provato.**

* La prova gira da proprietario su uno scratch senza dati di dominio: la suite col runner dell'applicazione, su
  dbdev, è di Tid dopo l'apply. In particolare il pgTAP nuovo crea due aziende e spegne la GUC dell'azienda attiva:
  col runner va visto.
* `magazzino.fn_guard_magazzino_nel_perimetro` non è nominata da nessun pgTAP: la esercitano i verbi che la chiamano.
* ~~Il test 16 del pgTAP del BB non vede una composizione riscritta dentro una `BEGIN ATOMIC`.~~ Chiuso dalla
  verifica (2026-12-23): il test legge anche `pg_get_function_sqlbody`.
* La doc autogenerata non è rigenerata: si rigenera dopo l'apply. Fino ad allora i link alla scheda
  `funzioni/fn_scope_ef_via` puntano a una pagina che non c'è ancora.

**Debito residuo, dichiarato.**

* Il COMMENT di `script.fn_resolve_emittente_fiscale_id` dice «gli adattatori `fn_scope_ef_whitelist_via_*`»: lo
  scrive il generatore `dbops.fn_genera_risolutori_emittente`, e resta vero finché c'è `via_sr`. Va col passo 3.
* Cinque policy nominano nel COMMENT `via_sr` (quattro) o `via_efba` (una, `rls_attivita_consumi_ef_whitelist`), e
  otto la funzione del registro: passo 3.
* Sette pgTAP nominano un adattatore ritirato in un commento datato, che racconta com'era la policy
  (`vendite/test-lista-commessa-attivita-fatturata-v1`, `vendite/test-numerazione-guard-coerenza-v1`,
  `vendite/test-fn-preventivo-ha-residuo-commessa-v1`, `vendite/test-preventivi-approvazione-prezzo`,
  `rls/test-rls-fatture-residuo`, `rls/test-rls-fatture-stampa-coda`, `script/test-policy-funzioni-cost-v1`): non
  toccati.
* `via_sr` resta una seconda scrittura della composizione fino al passo 3.
* Il COMMENT di `script.fn_check_user_emittente_scope` dice ancora che la usano «gli adapter RLS
  (`fn_scope_ef_whitelist` e famiglia)» e porta marche di revisione: non nomina il BB, che ora è il suo chiamante
  principale. Nomina la funzione del registro, quindi si riscrive col passo 3 (aggiunto dalla verifica, 2026-12-23).

**Per l'apply.** I dieci file vanno insieme e nell'ordine dei numeri. D-PE-5: sette verbi del lotto li ricrea
`vendite/20261223-83`; il cantiere della fattura numerata non inviata, se li tocca dopo, riparte dal catalogo.

#### Verifica critica del passo 1 (2026-12-23)

`/verifica-db` in una sessione nuova. Niente applicato né committato (`databasechangelog` di dbdev e dello scratch
fermi a `20261223-76`).

**Che cosa è stato riguardato, senza partire dagli strumenti di chi ha scritto.**

* I dieci changeSet rilanciati sullo scratch nell'ordine dei numeri, e il catalogo letto prima e dopo dentro la
  stessa transazione di prova (`pg_get_functiondef`, attributi di `pg_proc`, ACL, proprietario, COMMENT). Cambiano
  58 funzioni, e in nessuna cambiano argomenti, risultato, `SECURITY`, volatilità, `SET`, `COST`, `ROWS`,
  parallelismo, ACL o proprietario. Nei corpi cambiano solo le righe della sostituzione. Spariscono gli undici
  adattatori, nasce il BB, restano `via_sr` e `via_efba`. La preCondition di `-85` passa da 40 a 0.
* Ogni chiamata sostituita porta il modo che l'adattatore passava al risolutore: i dodici corpi letti dal catalogo
  hanno ciascuno il modo del proprio nome (`via_sr` è `soggetto_ruolo`).
* I 26 involucri `COALESCE` tolti e l'`IS TRUE`: la canonica finisce in `script.fn_scope_ef_perimetro`, che è
  `perimetro IS NULL OR coalesce(…, false)`, e non risponde `NULL`.
* L'ordine da zero (linee guida SQL §11.14): `00_schema` e `20_code` girano per numero, quindi `-77` precede i
  chiamanti e `-85` li segue. Nelle fasi dopo (`80_data`, `90_end`) nessun changeSet pretende un adattatore
  ritirato: i due che lo nominano lo fanno in un testo e in una rollback.
* I 34 COMMENT di funzione, parola per parola: cambiano il nome dell'adattatore e le marche di storia.
* Nomi ritirati fuori dal DB: nessuna chiamata in `backend/`, `frontend/` e nei pgTAP.

**Corretto.**

* `script/test-fn-scope-ef-via-v1`, test 16: leggeva solo `prosrc` e non vedeva una composizione riscritta in una
  `BEGIN ATOMIC`. Ora legge `coalesce(pg_get_function_sqlbody, prosrc)`. Provato in rosso con un mutante `BEGIN
  ATOMIC` che riscrive la composizione: cade il solo test 16.
* `docs/it/backend/vendite/manual/api_fattura_dettaglio.md`: la riga di storia dava `fn_scope_ef_whitelist_via_fattura`
  senza dire che è ritirato.

**Guide.** `scripts/guide_coinvolte.py` sui dieci changeSet dà 49 guide e 17 note, perché i verbi ricreati sono
nominati quasi ovunque. Nessuna guida e nessuna nota nomina più un adattatore ritirato, e le regole non cambiano:
**coerenti**. Restano gli esiti scritti sopra per il registro (passo 3).

**Regressione.** 28 pgTAP sullo scratch, da proprietario: nessun rosso nuovo. ⚠️ In una corsa del lotto il test 16
è uscito rosso una volta e verde nelle quattro corse successive (da solo, in un lotto piccolo, nel lotto intero),
senza che niente fosse cambiato in mezzo: non riprodotto e non spiegato. Se col runner esce rosso, è il primo da
guardare. `pre-commit` sui file del perimetro: verde, tranne `check-i18n-keys`, che è rosso per le chiavi già
chieste al FE in K-4 e K-5 di [brief-db-fattura-numerata-non-inviata](brief-db-fattura-numerata-non-inviata.md).

**Non rifatto.** La rollback dei dieci changeSet (provata da chi ha scritto) e le tre prove in rosso dei presidi.

#### Dopo l'apply (2026-12-23)

`20261223-77` … `-86` applicati da Tid su dbdev: i dieci sono nel registro dei changeSet, `script.fn_scope_ef_via`
esiste, e degli adattatori `fn_scope_ef_whitelist_via_*` restano due, `via_sr` e `via_efba` (riletto dal catalogo,
in sola lettura). pgTAP verdi col runner dell'applicazione (Tid). Doc autogenerata rigenerata (Tid): la scheda
`funzioni/fn_scope_ef_via` c'è, le undici degli adattatori ritirati non ci sono più. Committato su richiesta di
Tid, coi soli file di questo giro.

Dei punti lasciati «non provati» nell'esito del passo 1 si chiudono la suite col runner e la doc. Resta aperto
il debito dichiarato lì, tutto del passo 3. **La richiesta al BE (§7, voce Q-S-1) ora può partire.**

### 7. Ricadute su BE e FE com'erano al 2026-12-24, con l'esito del giro BE/FE

Nessuna nel giro 0. Qui restano le richieste aperte; quelle fatte (D-3, G-6, il giro 1b col ritiro della
scorciatoia del super admin, le due segnalazioni dell'area C2) sono nell'archivio, §7.

* D-21 e Q-S-14 (2026-12-21): nessun percorso del BE si rompe. **Dopo l'apply**, due file da allineare al catalogo:
  `backend/apps/core/services/error_policies_generated.py` (generato: si rigenera) e
  `backend/apps/core/services/error_messages_fallback.py`, riga 529 (`E_DOC_COMPONENTE_OBBLIGATORIO`, il testo nuovo) e
  riga 277 (`E_COMPONENTE_PREZZO_PENDENTE` parla ancora di emissione). `purge_componenti_riga` in
  `backend/apps/vendite/db/_componenti_repo_mixin.py` non ha chiamanti e ora sarebbe rifiutata sugli obbligatori: si
  ritira;
* Le cifre in aumento (§8.1, `20261221-41`, `-42`), **al team FE**, applicate il 2026-12-22: in
  `frontend/src/amministrazione/components/RegistroNumerazioneDrawer.vue` il campo delle cifre è disabilitato quando la
  forma è bloccata (`formaBloccata`), e il payload non le manda. Va abilitato anche a forma bloccata, col minimo alle
  cifre di adesso più una, e mandato nel payload. Il DB rifiuta ogni altro cambio. Il motivo del blocco, con la sua
  `reason_key`, resta quello di oggi; il testo di `E_REGISTRO_FORMA_NUMERO_IMMUTABILE` cambia nel catalogo. Cambia
  anche il testo della chiave `amministrazione.registri_fatturazione.forma_blocco.ha_numerato` in
  `frontend/src/locales/it.json` e `en.json`: dice che la forma «non si può più cambiare», e accanto al campo delle
  cifre abilitato va detto che si possono solo aumentare. ⚠️ Dopo un aumento lo stesso registro ha numeri di
  lunghezze diverse: una lista che li ordina come stringa li mette fuori progressione. Il BE non cambia: la chiamata
  a un argomento della check resta valida;
* Il numero del documento che finisce le cifre (§8.1, `20261221-40`): codice nuovo `E_NUMERO_DOCUMENTO_CIFRE_ESAURITE`,
  TECNICO, applicato il 2026-12-22. Si rigenera `backend/apps/core/services/error_policies_generated.py`, e il testo di ripiego
  va in `backend/apps/core/services/error_messages_fallback.py`, come per `E_CODICE_CIFRE_ESAURITE`. Nessun percorso
  cambia: il documento che prima riceveva un numero tagliato ora riceve l'errore;
* **Il nome nuovo del confronto fra livelli (2026-12-23): richiesta al BE e al FE, cambia per primo il DB.**
  `script.fn_area_consente_azione` diventa `script.fn_livello_arriva_al_minimo` (D-SP-1): stessa firma, stessa
  regola, il nome vecchio è ritirato dal `20261223-51`. **Dall'apply, finché il BE non cambia il nome, la lettura
  del profilo di reparto per area fallisce** (funzione inesistente): scelta di Tid, il progetto non è in produzione.
  Censito dal DB il 2026-12-23, in lettura. Elenco chiuso dei file:
  `backend/apps/amm_software/db/amm_software_repository.py`, riga 1030 (la chiamata nella query di `limitata_da_area`)
  e riga 1017 (il commento); `backend/apps/amm_software/tests/api/test_permessi_effettivi_operatore.py`, riga 144
  (`assertNotIn` sul nome vecchio: col nome nuovo, altrimenti il presidio non guarda più niente);
  `backend/apps/amm_software/tests/db/test_profilo_reparto_tetto_area_db.py`, riga 7 (commento);
  `frontend/src/amministrazione/components/OperatorePermessiTab.vue`, riga 34, e `RepartoProfiloEditor.vue`, riga 20
  (commenti). Nessun contratto di risposta cambia;
* **La sede della catena d'area (2026-12-23): proposta al BE, niente si rompe.**
  `backend/apps/core/services/permissions_resolver.py`, intorno alle righe 393-406, chiede «sull'area c'è una scelta
  di qualcuno?» rileggendo `config.user_override_aree` e `script.fn_get_permessi_ereditati_aree`: è la colonna
  `scelto` di `script.fn_get_permessi_effettivi_aree(utente, area)`, che nasce col `20261223-41`. La query di oggi
  resta valida; passare alla sede toglie una seconda lettura della stessa regola;
* **L'etichetta di ripiego del documento (2026-12-23): un controllo al BE.** A testata assente il DB ora dice la
  parola della sorgente e l'id («Offerta #12»), non più il codice riscritto («Offerta Commerciale #12»). A testata
  presente niente cambia. `backend/apps/vendite/services/_righe_bozza_guard.py` tiene in `PAROLA_ETICHETTA` una copia
  voluta delle parole con cui il DB apre l'etichetta, presidiata da `test_righe_bozza_guard`: oggi coincide con
  `config.sorgenti.etichetta`, che dal `20261223-53` è l'unica fonte del DB. La richiesta è censire se un test o una
  schermata fissa la frase di ripiego vecchia; dal DB, in lettura, non ne risultano;
* Q-S-4 e Q-S-2 cambiano contratti letti dal backend: se decisi, la richiesta al team BE/FE si scrive col percorso intero;
* Q-S-1 (aggiunta il 2026-12-20, mancava): il BE chiama un adattatore vivo, `fn_scope_ef_whitelist_via_sr`, in
  `pagamenti_repository.py` (riga 1969 al 2026-12-20), e ha i modelli Django delle due tabelle del registro in
  `apps/config/models.py`. La richiesta è «censisci i lettori degli adattatori `via_*` e delle due tabelle», con questi
  due file come elenco di partenza. **Cambia per primo il DB** per il BB (che nasce accanto agli adattatori), **poi il
  BE** passa al BB e toglie i modelli, **poi il DB** ritira adattatori e tabelle.
  **Censito dal DB il 2026-12-23, in lettura** (§5.3): il backend chiama un adattatore solo, `via_sr`, in
  `backend/apps/pagamenti/db/pagamenti_repository.py`, riga 1969; i due modelli `ScopePolicy` e
  `IdentitaScopeBinding` stanno in `backend/apps/config/models.py`, righe 379-430, e nessun altro file del backend
  li nomina. Quattro commenti nominano un nome che si ritira: `apps/anagrafiche/db/titoli_iva_repository.py` riga 21,
  `apps/vendite/services/vendite_service.py` riga 2018, `apps/core/api/base_views.py` riga 325,
  `apps/pagamenti/tests/db/test_perimetro_conti_incasso.py` riga 22. Nel frontend niente. La richiesta parte quando
  il BB è applicato (passo 1), col suo nome.
  **La richiesta, scritta il 2026-12-23 (parte ad apply fatto).** Il BB è `script.fn_scope_ef_via(utente, modo,
  valore)`, con `EXECUTE` all'applicazione. Elenco chiuso: (1) in `pagamenti_repository.py` la chiamata
  `script.fn_scope_ef_whitelist_via_sr(utente, sr)` diventa `script.fn_scope_ef_via(utente, 'soggetto_ruolo', sr)`:
  stessa risposta, mai `NULL`; (2) i modelli `ScopePolicy` e `IdentitaScopeBinding` si tolgono da
  `apps/config/models.py`; (3) i quattro commenti nominati sopra prendono il nome nuovo. Gli altri undici adattatori
  il backend non li chiama: dopo l'apply non esistono più. Quando il BE ha fatto, il DB ritira `via_sr`, le funzioni
  del registro e le due tabelle (passo 3);
* **Il codice di invocazione dell'annullo (2026-12-22): richiesta al BE, cambia per primo il DB.** Q-S-21 è rivista
  (§8.1): `E_TITOLO_IVA_ANNULLO_NON_INVOCABILE`, `TECNICO`, nasce coi changeSet `20261222-07` e `-08`. Lo sollevano il
  guard di parametro di `script.fn_check_annullo_movimento_titolo_iva`, che prima sollevava `E_PARAMETRO_INVALIDO`, e i
  due di `anagrafiche.fn_annulla_movimento_titolo_iva`, che prima sollevavano `E_TITOLO_IVA_ANNULLO_INCOERENTE`. La
  nota di catalogo di quest'ultimo ora dice solo la coerenza della riga. **Censito dal DB il 2026-12-22, in lettura**:
  nel backend e nel frontend i due codici compaiono solo nei due file qui sotto, e nessun test li nomina.
  Il chiamante (`titoli_iva_service.annulla_movimento`) chiede già il motivo e verifica il movimento prima di chiamare,
  quindi non cambia. Il DB è applicato (2026-12-22): il BE può partire. Elenco chiuso dei file:
  `backend/apps/core/services/error_policies_generated.py`, che si rigenera con `manage.py genera_error_policies`;
  `backend/apps/core/services/error_messages_fallback.py`, una riga a mano senza segnaposto: «L'annullo è stato
  chiamato senza il movimento o senza il motivo.»;
* Q-S-13 (aggiunta il 2026-12-20, notte): il cambio password obbligato si accende quando la password la imposta un
  amministratore per l'utente. Oggi il BE lo mette solo a falso (`auth_repository.set_deve_cambiare_password`). La
  richiesta chiede il censimento dei punti in cui una password è scelta da qualcuno che non è il titolare, e
  l'accensione lì. Se il censimento non ne trova, lo dice: allora l'interruttore non ha chi lo accende e torna a Tid;
* B-12, nell'allegato: il filtro del backend sopra la RLS dei billing account ha il NULL capovolto rispetto al DB. È una
  segnalazione per il team BE/FE, da girare con la richiesta del giro che tocca il perimetro.

#### Esito del giro BE/FE (2026-12-23, sessione `dev/backend-tid`)

Non committato. Provato coi test del blocco, sul DB vero dove il binding conta (`ZEROERP_TEST_DB_E2E=1`): 284 test
Django verdi, `vitest` verde sui due spec toccati, `pre-commit` verde sui file del giro.

| Richiesta | Esito |
| --- | --- |
| Q-S-1, passo 2 | ✅ `pagamenti_repository.emittente_nel_perimetro` chiama `script.fn_scope_ef_via(utente, 'soggetto_ruolo', sr)`, senza `COALESCE`; provato sul DB vero (`test_perimetro_conti_incasso`). I modelli `ScopePolicy` e `IdentitaScopeBinding` sono tolti da `apps/config/models.py`, con la loro voce del catalogo BB. I quattro commenti non nominano più nomi che si ritirano. **Il DB può ritirare `via_sr`, le funzioni del registro e le due tabelle (passo 3)** |
| Il nome nuovo del confronto fra livelli | ✅ `fn_livello_arriva_al_minimo` nella query di `limitata_da_area` e nel presidio `assertNotIn`; provato sul DB vero (`test_profilo_reparto_tetto_area_db`). L'elenco chiuso mancava di tre file, corretti: `frontend/src/amministrazione/tettoArea.js` (due commenti), `tettoArea.spec.js`, e la voce di `tettoArea.js` nel catalogo BB frontend |
| La sede della catena d'area | ✅ `PermissionResolver.area_configurata` legge `scelto` di `script.fn_get_permessi_effettivi_aree(utente, area)`. Stessa risposta in ogni caso, area fuori catalogo compresa (dal corpo: `uoa.id IS NOT NULL OR e.area_id IS NOT NULL`); provato sul DB vero (`test_area_configurata_db`) |
| Le policy d'errore e i ripieghi | ✅ `error_policies_generated.py` rigenerato: sedici codici nuovi, nessuna classe cambiata. Sedici ripieghi nuovi in `error_messages_fallback.py`, e tre riscritti: `E_DOC_COMPONENTE_OBBLIGATORIO`, `E_COMPONENTE_PREZZO_PENDENTE` (non parla più di emissione), `E_REGISTRO_FORMA_NUMERO_IMMUTABILE` (dice che le cifre si possono solo aumentare). Fra i sedici ci sono tre codici che nessuna richiesta nominava, `E_CONTATORE_CHIAVE_IMMUTABILE`, `E_CONTATORE_NON_ARRETRA`, `E_CONTATORE_SOTTO_IL_SEME` (brief-db-contatori-non-arretrano), e i codici di [brief-db-fattura-numerata-non-inviata](brief-db-fattura-numerata-non-inviata.md) |
| D-21 | ✅ `purge_componenti_riga` ritirato dal mixin, con la riga del test che lo nominava e la voce del catalogo BB |
| Le cifre in aumento | ✅ `RegistroNumerazioneDrawer.vue`: a forma bloccata prefisso e suffisso restano spenti, il campo delle cifre resta acceso e parte nel payload **solo se aumentato**. ⚠️ Scelta diversa dalla richiesta: il minimo del campo è alle cifre salvate, non a quelle più una, così il campo mostra il valore di adesso e «non tocco» resta un valore ammesso; chi non aumenta non manda le cifre. Al massimo delle cifre il campo si spegne. Spec nuovo, `RegistroNumerazioneDrawer.spec.js`, cinque casi, provato in rosso. La chiave `forma_blocco.ha_numerato` dice che le cifre si possono solo aumentare, in italiano e in inglese |
| L'etichetta di ripiego | ✅ Censito: nessun test e nessuna schermata fissa la frase di ripiego vecchia. `PAROLA_ETICHETTA` coincide con `config.sorgenti.etichetta` sulle cinque sorgenti che nomina |
| `E_TITOLO_IVA_ANNULLO_NON_INVOCABILE` | ✅ policy rigenerata e ripiego, col testo chiesto |

**Torna a Tid:**

* **Q-S-13, il censimento non trova chi accende l'interruttore.** Nel backend nessuno sceglie la password di un
  altro: l'operatore nasce con un segnaposto non utilizzabile e la sceglie dall'invito
  (`amm_software_service.crea_operatore`), il reset passa da un link monouso, l'iscrizione e l'attivazione della
  veste la chiedono al titolare, il cambio è del titolare, e `crea_primo_amministratore` lo lancia chi diventerà
  amministratore. Resta `provision_utenti_sviluppo`, che genera le password degli utenti `dev.*`: il verbo lo
  rifiuta in PRODUZIONE, e quelle password finiscono nell'ambiente per gli accessi automatici, quindi accendere lì
  l'obbligo fermerebbe gli smoke. Niente è stato acceso;
* **B-12, metà BE fatta il 2026-12-24** (via di Tid, non committata). **Il filtro del backend resta** sopra la RLS
  dei billing account: è la regola scritta in `api.md` §Enforcement RLS («il filtro applicativo sta sulle liste di
  testata di `vendite` e `anagrafiche`»), la presidia `test_scope_ba_delega_alla_fn` («togliere il filtro non è
  delegarlo») e `brief-be-pratiche-perimetro-emittente-lato-python` la estende a `pratiche`. Toglierlo sarebbe un
  cambio di modello, e in due punti non si può nemmeno: `_RUOLO_CL_SCOPE_SQL` (soggetti) e `_SCOPE_EMITTENTE_SQL`
  (istanze) non filtrano righe di billing account, dicono «il ruolo o l'istanza è visibile se lo è un suo conto».
  **Ciò che cambia è la funzione**: le sei chiamate dei quattro repository (`billing_account`, `clienti`,
  `istanze_utility`, `soggetti`) passano a `script.fn_scope_ef_perimetro(<perimetro>,
  script.fn_get_ba_emittente_sr_id(<ba>))`, la composizione della policy, con la convenzione del perimetro (NULL =
  tutti) e un parametro solo dove la riga è il conto. Nei due punti con la `EXISTS` il ramo `IS NULL` davanti
  resta: dice che chi non ha restrizioni vede anche il ruolo senza cliente e l'istanza senza conto.
  Presidi: `test_scope_ba_delega_alla_fn` (le due funzioni nominate dai quattro repository, e la funzione vecchia
  a zero chiamanti) e tre test nuovi sul DB vero in `test_lookup_restore_scope_db` (i quattro perimetri: proprio,
  tutti, un altro, nessuno), provati in rosso. **Al DB**: `script.fn_check_ba_visible_for_emittenti` non ha più
  chiamanti nel backend e si può ritirare (riga 5-nonies), dopo il commit di questo giro;
* **I numeri di lunghezze diverse dopo un aumento delle cifre**: censiti il 2026-12-24. Hanno un brief loro,
  [brief-db-progressivo-numerico-sui-documenti](brief-db-progressivo-numerico-sui-documenti.md), aperto e non
  iniziato, con le quattro decisioni prese da Tid il 2026-12-24: riparte la sessione DB;
* **Q-S-4 e Q-S-2** non hanno una richiesta scritta: non sono decise.

## Spostato dal documento vivo il 2026-12-26

Su richiesta di Tid, prima di riprendere il cantiere da Q-S-17: i giri chiusi fra il 2026-12-24 e il 2026-12-25 (il
passo 3 di Q-S-1 con B-12, Q-S-2, Q-S-11, Q-S-6, Q-S-13) escono dal documento vivo. I pezzi sono quelli del documento
vivo, non riscritti: «non applicato» e «riparte Tid» dicono lo stato del giorno in cui sono stati scritti. Tutto ciò
che qui è dato per fatto è committato. Le due domande a Tid nate da Q-S-11 restano aperte nel documento vivo, §5.6; la
richiesta al BE di Q-S-11, che qui risulta aperta, è chiusa (documento vivo, §7).

### «Chi riparte» com'era al 2026-12-25: il racconto dei giri chiusi

**Riparte: Tid**, con il via a Q-S-17 (il registro degli errori conserva i valori) e con le due decisioni nate da
Q-S-11, qui sotto. Il giro di Q-S-6 è **chiuso il 2026-12-25**: `20261224-55 … -63` e i due CSV verificati
(`/verifica-db`), applicati da Tid, scratch ricostruito da zero oltre `20261223-85`, pgTAP verdi, doc autogenerata
rigenerata, committato su richiesta di Tid (§5.7, «Chiusura»). Il giro di Q-S-11 è **chiuso il 2026-12-25**
(D-6, D-2, D-4): `20261224-47 … -54` verificati (`/verifica-db`), applicati da Tid, pgTAP verdi, doc autogenerata
rigenerata, committato su richiesta di Tid (§5.6, «Chiusura»). D-5 è decaduta senza codice (Tid, 2026-12-25): un kit si vende solo a
quantità fissa, come dice la I-D6. Il giro di Q-S-2 è **chiuso il 2026-12-25**:
`20261224-22 … -42` verificati (`/verifica-db`), applicati da Tid con `ci_apply`, pgTAP verdi, doc autogenerata
rigenerata, committato su richiesta di Tid (§5.5, «Esito», «Esito della verifica critica» e «Chiusura»). La
veste e l'identità di sessione hanno ciascuna la sua sede, `script.fn_ruolo_applicativo_di_sessione` e
`script.fn_identita_di_sessione`, e nessuna funzione, vista o policy le legge più da sé; una veste o
un'identità **fuori dominio** è `E_SCRIPT_CHIAMATA_NON_VALIDA` per tutti (§5.5, «Garanzie ritirate»). I
segnaposto `-43 … -45` sono tolti. La richiesta al team BE di Q-S-2 è **fatta il 2026-12-25** (`f149a66db`). Al team BE/FE resta una richiesta,
non bloccante: quella di Q-S-11. Lo smoke di Q-S-6 è fatto il 2026-12-26 (§7). Lo stesso giorno
**Q-S-13 è chiusa senza codice** (Tid, 2026-12-25; §7): nessun gesto imposta la password di un altro, quindi
l'obbligo di cambio resta spento e pronto; corrette le guide e le pagine che dicevano il contrario. **Decisioni
aperte di Tid:** due, nate da Q-S-11 (§5.6, «Trovato e non toccato»): la riga che cambia kit a parità di quantità, e la
copia di un kit con un legame chiuso.

Il 2026-12-24, su richiesta di Tid, i giri chiusi sono passati all'archivio: il racconto e le righe chiuse di
questa testata, le spunte, il §4.4, i §5.1 … §5.3 e le richieste al BE fatte stanno in [§«Spostato dal documento vivo il 2026-12-24»](brief-db-revisione-script-storia.md),
dopo quelli del 2026-12-22.

### «Chi riparte» com'era al 2026-12-25: le righe della tabella

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 5-quinquies | team BE/FE | ✅ `PermissionsResolver.get_ruolo_applicativo` legge la veste dalla sede, fatto il 2026-12-25 | §7 | — |
| 5-sexies | team BE/FE | Il codice nuovo dei componenti (policy generata e ripiego) e il censimento dei lettori | §7, Q-S-11 | — (il lato DB è applicato dal 2026-12-25) |
| 5-septies | team BE/FE | ✅ Lo smoke della fattura si adegua al ripiego sul domicilio fiscale, fatto il 2026-12-26 | §7, Q-S-6 | — |
| 6 | sessione DB | I giri nati dalle decisioni: righe e kit (Q-S-11, chiusa il 2026-12-25), indirizzi (Q-S-6, chiusa il 2026-12-25), registro errori (Q-S-17), trigger function DEFINER (Q-S-18, chiusa il 2026-12-23) | §4.5, fase 5 | per Q-S-17 il via |
| 7 | team BE/FE | Le richieste del §7, scritte col percorso intero al via del giro che le porta | §7 | il giro |

### 0. Il piano a spunta: le voci della fase 5 chiuse fra il 2026-12-24 e il 2026-12-25

  * [x] Q-S-1: il BB del perimetro al posto degli adattatori `via_*`, il registro ritirato (2026-12-24)
    * [x] Passo 1 (DB), `20261223-77` … `-86`, e passo 2 (BE), `387e179b6`: chiusi il 2026-12-23 (archivio)
    * [x] Passo 3 (DB), 2026-12-24: il ritiro di `via_sr`, delle tre funzioni del registro, delle due tabelle e delle loro
      ombre, col ritiro di
      `fn_check_ba_visible_for_emittenti` (B-12)
      * [x] Censito e analizzato in sola lettura; piano e scelte D-P3-1 … D-P3-4 per Tid (§5.4, 2026-12-24)
      * [x] Le scelte di Tid: D-P3-1 … D-P3-4 accolte come proposte (2026-12-24)
      * [x] Il via e il range: da `-15`, l'altra sessione lavora fino a `-14` (Tid, 2026-12-24)
      * [x] Scritto e provato sullo scratch, `ci_apply` simulato e rollback comprese; pgTAP, pagine e guide:
        `20261224-15 … -21` (2026-12-24; §5.4, «Esito»)
      * [x] Verifica critica: nessun difetto nei changeSet e nei pgTAP (2026-12-24; §5.4)
      * [x] Apply con `ci_apply` e pgTAP verdi (Tid, 2026-12-24); doc autogenerata rigenerata (2026-12-24)
      * [x] Commit, su richiesta di Tid (2026-12-24)
  * [x] Q-S-18: l'esecuzione delle trigger function DEFINER tolta all'app, dal loop dei grant: chiusa il
    2026-12-23 (`20261223-76`; archivio)
  * [x] Q-S-2: la sede della veste e dell'identità di sessione (chiusa il 2026-12-25)
    * [x] Via di Tid al giro (2026-12-24)
    * [x] La misura del costo nelle policy e il censimento dei lettori alla ripresa, in sola lettura; scelte
      D-VS-1 … D-VS-5 per Tid (§5.5, 2026-12-24)
    * [x] Le scelte di Tid: D-VS-1 … D-VS-5 accolte come proposte; il via e il range da `20261224-22`
      (2026-12-24)
    * [x] Scritto e provato sullo scratch: sedi, lettori, policy, presidi, pagine e guide (`20261224-22 … -42`,
      §5.5 «Esito», 2026-12-24)
    * [x] `/verifica-db` (2026-12-24); apply con `ci_apply`, pgTAP verdi, doc autogenerata e commit, su
      richiesta di Tid (2026-12-25)
  * [x] Q-S-11, le righe e i kit, ognuno col pgTAP che costruisce il caso (§5.6; chiusa il 2026-12-25)
    * [x] Via di Tid e censimento alla ripresa, in sola lettura (2026-12-25)
    * [x] D-6, D-2 e D-4 scritte e provate su un clone dello scratch, ritorno compreso: `20261224-47 … -54`,
      pgTAP, codice d'errore, pagine e guide (2026-12-25)
    * [x] D-5 decaduta senza codice: un kit si vende solo a quantità fissa, vale la I-D6 (Tid, 2026-12-25)
    * [x] `/verifica-db` in una sessione nuova (2026-12-25)
    * [x] Apply e pgTAP verdi (Tid), doc autogenerata rigenerata, commit su richiesta di Tid (2026-12-25)
  * [x] Q-S-6, la catena unica dell'indirizzo; la guida `gestione-degli-indirizzi` nello stesso giro (§5.7)
    * [x] Storia riletta, censimento dei lettori e due controesempi provati sullo scratch, in sola lettura (2026-12-25)
    * [x] Le scelte di Tid: D-IN-1 … D-IN-4 accolte come proposte; il via (2026-12-25)
    * [x] `20261224-55 … -63` e i due CSV scritti e provati sullo scratch, andata e ritorno; pgTAP, pagine e guide (2026-12-25)
    * [x] `/verifica-db` (2026-12-25)
    * [x] Apply di Tid su dbdev e sullo scratch (2026-12-25)
    * [x] Ricostruzione da zero (§5.4, «Trovato dalla CI») e pgTAP verdi (Tid), doc autogenerata, commit su richiesta di Tid (2026-12-25)
  * [x] Q-S-13, l'accensione del cambio password obbligato: chiusa senza codice, con la documentazione
    corretta (Tid, 2026-12-25; §7)

### 3.3 Duplicati e candidati building block: le righe chiuse fra il 2026-12-24 e il 2026-12-25

| Id | La regola | Dove sta | Proposta |
| --- | --- | --- | --- |
| A2-7 | la veste e l'identità di sessione | 366 letture inline nelle policy, 7 funzioni con due significati della GUC assente; la sede dichiarata la usa una sola funzione | Q-S-2 |
| B-13 | `check(u, resolve(modo, id))` | 32 adattatori `via_*`, e inline in più di 17 verbi | Q-S-1 |
| F-12, F-7 | quale indirizzo di tipo X | `fn_get_indirizzo` (col fallback fra tipi) e `fn_resolve_indirizzo_documento` (senza) | Q-S-6 |

### 3.6 Le guide: la tabella, chiusa il 2026-12-25

Le guide indietro sono aggiornate nel giro 0 ([storia](brief-db-revisione-script-storia.md) §3.6 e §8). Restano le parti contraddette dal codice.
Le decisioni sono prese (2026-12-20): ogni guida si riallinea nel giro che costruisce la sua decisione. La riga di
`emittenti-fiscali` (Q-S-3, giro 1b) è nell'archivio, §3.6.

| Guida | Che cosa | Decisione |
| --- | --- | --- |
| `gestione-degli-indirizzi` r. 155–159, 196, 198, 806 (al 2026-12-20) | dicono che processi e documenti scelgono l'indirizzo con la catena fra tipi o con `fn_get_indirizzo`; il codice dei documenti non lo fa | Q-S-6 |
| `distinta-dei-kit` §5 | ✅ riallineata il 2026-12-25 (§5.6) | Q-S-11 |
| `contratto-guc-app` §6 | la sede della veste di sessione | Q-S-2 (la misura) |
| `contratto-guc-app` §5.1 | usa ancora `fn_scope_ef_whitelist` e `fn_scope_ba_ownership` come esempi | cadono con Q-S-1 |

### 4.3 Ritiri: com'era, chiuso il 2026-12-24

⚠️ Riscritto il 2026-12-20: prima diceva «i morti del §3.4, dopo Q-S-1 e Q-S-9», e teneva insieme oggetti che non
dipendono da niente e oggetti che aspettano un building block.

* ✅ **Subito, col via** (fatto il 2026-12-21): il primo elenco del §3.4. I 19 adattatori senza chiamanti non aspettano il BB di Q-S-1: nessuno
  li chiama, e ritirarli non cambia nessun lettore. `fn_get_vie_discendenti` è fra questi (Q-S-20, accolta).
* **Con il giro di Q-S-1** (§4.4): i 13 adattatori vivi, `fn_scope_ef_whitelist`, `fn_scope_ba_ownership`,
  `fn_scope_fornitore_ownership` e le due tabelle del registro.
* **Non si ritirano**: il secondo elenco del §3.4.

Ogni ritiro toglie anche i pgTAP che provano l'oggetto, la pagina `manual/` e le righe delle guide che lo prescrivono.

✅ **Il primo elenco è ritirato** (`20261221-30` … `-34`, 2026-12-21): esito, censimento e prova nell'archivio, §4.3.
**Resta**: altre undici policy hanno un COMMENT che nomina un adattatore ancora vivo. Vanno col giro di Q-S-1, che
ritira quegli adattatori. ⚠️ Riletto il 2026-12-23 (§5.3 «Esito del passo 1»): sei nominano un adattatore che il
passo 1 ritira e sono riscritti in `20261223-86`; quattro nominano `via_sr` e vanno col passo 3; uno nomina
`via_efba`, che resta.

### 4.4 Building block e sedi uniche: com'era

Le righe del §3.3, nell'ordine di Tid. Quelli che cambiano un contratto letto dal backend chiedono una richiesta al
team BE/FE (§7).

* **Q-S-1, il perimetro.** Un BB al posto dei 13 adattatori vivi e delle composizioni inline; il registro si ritira.
  È un cambio di modello: revoca il §4.4 di `work-done/2026/sviluppo-multi-face-auth.md` (2026-04-18), che ha creato
  `config.scope_policy` e `config.identita_scope_bindings` (`20260418-50`, `-51`) come sede generale degli scope. Il
  giro ha la sezione «Garanzie ritirate» per le due tabelle. Il BE ne ha due lettori (§7). ⚠️ Corretto dal §5.3
  (2026-12-23): gli adattatori che il BB sostituisce sono 12, `via_efba` è un'altra domanda; il piano è in tre passi.
* ✅ **D-21, il prezzo in attesa sui componenti**, con D-1, D-7 e Q-S-14: `20261221-35` … `-39`, chiuso il
  2026-12-21 (`d97340618`). Il giro, chi scrive sui componenti e la verifica sono nell'archivio, §4.4.
* ✅ **Quattro giri chiusi fra il 2026-12-22 e il 2026-12-23**: le copie nelle check dei documenti, C2-8, C2-9,
  C2-11 (`20261222-09` … `-27`); C2-10 coi due residui (`20261222-28` … `-36`); le sedi uniche del catalogo
  delle sorgenti e delle anagrafiche, Q-S-5, Q-S-8, EH-2, Q-S-10, F-13, F-19 (`20261223-01` … `-19`); le righe
  del §3.3 senza giro, A1-11, A1-12, A2-9, C1-B4 con D-25 (`20261223-41` … `-60`). Censimenti, scelte (D-C10,
  D-SU, V-1, D-SP), esiti, verifiche critiche e guide verificate sono nell'archivio, §4.4 di
  §«Spostato dal documento vivo il 2026-12-24», con la stessa numerazione: changeSet, pgTAP e pagine che citano «§4.4» li trovano lì.
* **Le 7 funzioni che leggono le GUC della veste con due significati**: si allineano comunque (Q-S-2). La scelta
  della sede aspetta la misura del costo nelle policy, che è una voce del piano (fase 5) e la fa la sessione DB.
  ⚠️ Corretto dal §5.5 (2026-12-24): la misura è fatta, i lettori di oggi non sono più quei sette, e i due
  significati sono due domande che restano.
* **C1-B1 e C1-2, le capability di vendita**: cantiere a sé con il team BE/FE (Q-S-4), in un brief nuovo alla chiusura.

### 4.5 Difetti con decisione di modello: com'era

⚠️ Riscritto il 2026-12-20, notte: le decisioni del §5 sono tutte prese, e ognuna ha il suo giro nella fase 5.

| Decisione | Che cosa si costruisce | Scoperte |
| --- | --- | --- |
| Q-S-6 | una catena sola dell'indirizzo; sul documento il ripiego dello slot; il livello di provenienza | F-7, F-12; `gestione-degli-indirizzi` |
| Q-S-11 | le quattro regole delle righe e dei kit; scritte D-6, D-2, D-4, decaduta D-5 (§5.6) | D-2, D-4, D-5, D-6 |
| Q-S-13 | ✅ niente: chiusa senza codice il 2026-12-25 | §7 |
| Q-S-17 | i valori nel registro degli errori | G |

**Restano da decidere** le domande di dettaglio dei rapporti, quando il giro tocca il loro oggetto: B-2 (con B-12,
richiesta al BE), B-3, C1-3, C1-4, F-4, e i resi senza guard d'ammissione (area D, domanda 6).

### 4.6 La mappa: com'era

Scritta il 2026-12-20 dall'analisi critica (§9). Le colonne dei giri 1a e 1b sono chiuse: la mappa intera è
nell'archivio, §4.6. Restano:

| Area | BB e sedi uniche (§4.4) | Aspetta una decisione (§4.5) |
| --- | --- | --- |
| A1 | — | — |
| A2 | le 7 funzioni delle GUC (A2-4, A2-7) | — |
| B | B-13 (Q-S-1) | B-2, B-3 |
| C1 | C1-2 (cantiere a sé, Q-S-4) | C1-3, C1-4 |
| C2 | — | — |
| D | — | — |
| EH | — | — |
| F | — | F-4 |
| G | — | — |

### 5. Le decisioni per Tid: le righe com'erano

✅ Tutte prese (2026-12-20 … 2026-12-22). Le quattro tabelle, con domanda, proposta ed esito di ciascuna, sono
nell'[archivio](brief-db-revisione-script-storia.md), §5. Qui restano le decisioni che **un giro
deve ancora costruire**, con ciò che decidono; la domanda intera si legge lì. Le decisioni non sono il via ai giri:
lo dà Tid giro per giro.

| # | Che cosa si costruisce | Giro |
| --- | --- | --- |
| Q-S-1 | un BB unico al posto dei 32 adattatori `via_*` e delle composizioni inline; il registro `config.scope_policy` / `identita_scope_bindings` si ritira. Revoca il §4.4 di `sviluppo-multi-face-auth` (2026-04-18) | §4.4, §7 |
| Q-S-2 | la sede della veste di sessione si sceglie dopo la misura del costo nelle policy; le 7 funzioni che leggono le GUC con due significati si allineano comunque | §4.4, fase 5 |
| Q-S-4 | le 8 capability di vendita su un BB comune: cantiere a sé con il team BE/FE, in un brief nuovo alla chiusura | §4.4 |
| Q-S-6 | una catena sola per trovare l'indirizzo, usata da tutti i lettori; sul documento il ripiego resta quello dello slot (`tipi_indirizzi_allowed.ripiego_tipo_indirizzo_id`); la catena dice da quale livello viene la riga. ⚠️ Prima si rilegge la storia di `work-done/2026/brief-db-indirizzi-documento-seguono-il-cliente.md` | §4.5 |
| Q-S-11 | (D-6) il componente si giudica contro la distinta solo quando il legame nasce o cambia; (D-2) al cambio d'articolo la riga rilegge unità e fattore; (D-4) niente componenti sotto ADESIONE ed ESCLUSIONE, regola di tabella con un codice suo; (D-5) il kit su una riga a quantità a valle è ammesso, i componenti senza quantità finché il padre non ce l'ha. ⚠️ D-5 è decaduta il 2026-12-25: vale la I-D6 del 2026-10-21, kit solo a quantità fissa (§5.6) | §5.6 |
| Q-S-13 | ✅ chiusa senza codice (2026-12-25): il gesto «un amministratore imposta la password per l'utente» non esiste; la regola resta per chi lo costruirà | §7 |
| Q-S-17 | il registro degli errori conserva i **valori**, non la frase | §4.5 |

Restano senza giro, per decisione: Q-S-9 e Q-S-16 (i verbi senza consumatore restano, §3.4).

### 5.4 Q-S-1, passo 3, e B-12: il censimento alla ripresa e l'analisi (2026-12-24)

Sola lettura sul catalogo di dbdev e sul repository (`backend/`, `frontend/`, `db/pgtap/`, `docs/`). Niente YAML
scritto. Il giro BE/FE che il passo 3 aspettava è committato (`387e179b6`) ed è nel branch. Sono letture di struttura;
i conteggi sono fatti datati.

**Che cosa si ritira.**

| Oggetto | Che cos'è oggi | Chi lo legge |
| --- | --- | --- |
| `script.fn_scope_ef_whitelist_via_sr` | la composizione del BB col modo `soggetto_ruolo`, scritta una seconda volta | nessun corpo, nessuna policy, nessuna vista; il backend è passato al BB. Lo nomina un commento nel corpo di `script.fn_pgtap_emittente_sr_operatore` e lo chiama un pgTAP |
| `script.fn_scope_ef_whitelist` | un involucro di `fn_check_user_emittente_scope` | solo il suo pgTAP e la riga `EF_WHITELIST` del registro |
| `script.fn_scope_ba_ownership` | la composizione dei due BB delle policy (`fn_scope_ba_perimetro` su `fn_get_identita_ba_perimetro`) | due pgTAP e la riga `BA_OWNERSHIP`. Nessuna policy: leggono i due BB |
| `script.fn_scope_fornitore_ownership` | la composizione di `fn_scope_sr_perimetro` su `fn_get_identita_sr_perimetro` | il suo pgTAP e la riga `FORNITORE_OWNERSHIP` |
| `script.fn_check_ba_visible_for_emittenti` (B-12) | «il conto è fra questi emittenti», in plpgsql | un pgTAP (cinque casi). Il backend usa la composizione della policy dal 2026-12-24 |
| `config.scope_policy`, `config.identita_scope_bindings` | il registro delle regole di scope | nessun corpo, nessuna vista. Scrive i legami il solo backfill `80_data/20260418-71` |
| `storico.scope_policy`, `storico.identita_scope_bindings` | le due ombre, create da changeSet in `00_schema` | la policy della seconda |

**Che cosa hanno intorno le due tabelle**, e cade con loro: la FK dei legami verso le regole e verso
`anagrafiche.identita_digitali`; la policy `rls_identita_scope_bindings_via_veste`; i trigger d'automazione (audit,
`tx_id`, storico, i due «il padre dev'essere acceso»); il seed `scope_policy.csv`. Restano fuori dalle tabelle e
vanno tolti a parte: le righe 36 e 50 di `dbops.storico_scope_policy`, le due di `config.storico_set_storicizza`
(nei CSV e sul database, come nel ritiro del registro dei canali, `80_data/20261106-62`), la riga di
`dbops.fk_index_policy`, e **il trigger `trg_identita_digitali_a10_identita_scope_bindings_block_…` su
`anagrafiche.identita_digitali`**: è montato sul padre e porta il nome della figlia negli argomenti, quindi il
`DROP TABLE` non lo toglie, e da quel momento spegnere una veste fallirebbe. Si toglie nello stesso changeSet con
`DROP TRIGGER IF EXISTS` (lecito, linee guida SQL §11.5); va provato che `ci_apply` non lo ricrea
(`dbops.fn_ritira_attivo_orfani`).

**Dove sta il ritiro (linee guida SQL §11.14).** `80_data/20260418-70` pretende con `HALT` la tabella delle regole
e le tre funzioni del registro; `-71` pretende le due tabelle e la riga `EF_WHITELIST`. Tutti e due sono
`runOnChange`. Quindi il `DROP` delle quattro tabelle e delle tre funzioni sta in `80_data`, con un nome che viene
dopo. Da zero il registro nasce, si riempie e si ritira. `-70`, `-71` e `scope_policy.csv` non si toccano: un
ritocco al CSV li farebbe rigirare su un database dove la tabella non c'è più. `via_sr` e
`fn_check_ba_visible_for_emittenti` non li pretende nessuna fase successiva: si ritirano in `20_code`.

**I COMMENT che nominano un nome ritirato**, riletti dal catalogo: dodici policy (quattro nominano `via_sr`, otto
la funzione del registro; dieci di `vendite`, una di `documenti`, una di `pratiche`),
`script.fn_check_user_emittente_scope`, `script.fn_scope_ef_whitelist_via_efba` (dice che riusa
`fn_check_ba_visible_for_emittenti`, ma il corpo non la chiama) e il risolutore, il cui COMMENT lo scrive
`dbops.fn_genera_risolutori_emittente`.

**I pgTAP.** Si tolgono `script/test-fn-scope-ef-whitelist`, `script/test-fn-scope-ba-ownership`,
`script/test-fn-scope-fornitore-ownership`, `rls/test-fn-scope-ba-ownership-ruolo-aware`. Si adeguano
`script/test-emittente-attivo-impersonazione-scope` (chiama `via_sr`: passa al BB),
`script/test-ba-emittente-risoluzione-v1` (i cinque casi su `fn_check_ba_visible_for_emittenti`: prima di toglierli
si guarda se la composizione della policy ha già gli stessi casi), `script/test-fn-scope-ef-via-v1` (l'elenco degli
adattatori rimasti), `rls/test-rls-legami-della-veste-v1` (resta `config.profili_accesso_bindings`). Nasce il test
del ritiro, sul modello di `vendite/test-registro-canali-ritirato-v1`: gira dopo `ci_apply` e vede se un'ombra o un
trigger rinasce.

**Garanzie ritirate** (regola di `.codex/AGENTS.md`).

| Garanzia | Chi la dava | Lettori lato DB | Esito |
| --- | --- | --- | --- |
| Una veste con un legame di scope acceso non si spegne | il trigger su `anagrafiche.identita_digitali` | nessuna funzione legge i legami | cade senza sostituto: il legame non governava niente |
| Una regola di scope con legami accesi non si spegne; un legame nasce solo su una regola e una veste accese | i trigger delle due tabelle | nessuno | cadono con le tabelle |
| I legami si vedono e si scrivono solo per le vesti che la sessione vede | `rls_identita_scope_bindings_via_veste` | il pgTAP dei legami della veste | cade con la tabella; la stessa regola resta su `config.profili_accesso_bindings` |
| «Il conto è fra questi emittenti» non risponde mai NULL | `fn_check_ba_visible_for_emittenti` | nessuno | la composizione della policy ha la sua convenzione, già provata dal BE sui quattro perimetri |

Lato BE/FE il censimento è fatto in lettura: nessuna chiamata e nessun modello; restano commenti di storia e il
presidio `test_scope_ba_delega_alla_fn`, che tiene il nome ritirato a zero chiamanti. **Nessuna richiesta al team
BE/FE.** Due pagine della doc `backend/` nominano un nome che si ritira (`catalogo-building-block-backend`,
`api_pratica_detail`): si correggono nel giro.

**Brief vicini.** `analisi-modello-area-clienti` §5.1 nomina `fn_scope_ba_ownership` come oggetto toccato dalla
veste unica: il suo giro l'ha riscritta (`20261203-33`), ma la regola sta nei due BB che le policy leggono, e
quelli restano. `sviluppo-multi-face-da-completare` elenca le due tabelle fra quelle create: si aggiorna la riga.

**Guide verificate** (`scripts/guide_coinvolte.py --oggetti`, 6 guide e 2 note):

* `architettura-multi-face-auth` (§«Il registro delle regole», il diagramma, l'header),
  `architettura-permessi-e-autorizzazioni` (header e la riga «Ambito cliente e fornitore»), `contratto-guc-app`,
  `risorse-umane-e-accessi`, `storicizzazione-tabelle`: **contraddette, per decisione già presa** (Q-S-1,
  2026-12-20). Si aggiornano in questo giro;
* `gestione-magazzino`, le note `_identificativo-fiscale` e `_veste-esterna`: nominano il BB, **coerenti**;
* `emittenti-fiscali` (nomina `script.fn_check_user_emittente_scope` nell'header, come «l'utente può lavorare su
  quest'azienda?») e `pgtap-come-si-scrive-un-test` (l'uso di `script.fn_pgtap_emittente_sr_operatore`):
  **coerenti**. Le trova lo script sugli oggetti che il giro riscrive senza ritirarli; aggiunte dalla verifica
  critica del 2026-12-24;
* fuori dall'elenco dello script, perché nominano gli oggetti senza schema: linee guida SQL (§10, due punti),
  `postgresql/row-level-security`, le pagine `manual/` di `anagrafiche.identita_digitali`,
  `config.storico_set_storicizza` e una decina di pagine di `vendite`, `magazzino`, `shop`, `dbops`. Si rileggono
  una per una scrivendo;
* si tolgono dieci pagine `manual/`: sei funzioni di `script` (le cinque ritirate; quella di `via_efba` resta e si
  corregge), due tabelle di `config`, due di `storico`.

**Il piano.** Un giro solo, in quest'ordine:

1. `20_code`: `fn_pgtap_emittente_sr_operatore` senza il nome ritirato; il ritiro di `via_sr` e di
   `fn_check_ba_visible_for_emittenti`, con la preCondition «nessun corpo e nessuna policy li nomina»;
2. `20_code`: i COMMENT delle dodici policy, di `fn_check_user_emittente_scope` e di `via_efba`; il generatore dei
   risolutori col testo nuovo, e il COMMENT rigenerato;
3. `80_data`: il ritiro delle quattro tabelle, delle tre funzioni del registro e del trigger sul padre; le righe
   dei tre registri, coi due CSV;
4. pgTAP, pagine, guide; la prova sullo scratch con `ci_apply` simulato e la rollback.

**Le scelte per Tid.**

| # | Domanda | Proposta |
| --- | --- | --- |
| D-P3-1 | Il passo 3 e il ritiro di B-12 in un giro solo? | Sì: stessa materia, e il COMMENT di `via_efba` li tocca tutti e due |
| D-P3-2 | Le garanzie della tabella qui sopra cadono senza sostituto | Sì: nessun lettore, e la regola della veste resta su `profili_accesso_bindings` |
| D-P3-3 | `-70`, `-71` e `scope_policy.csv` restano nel repository, e il ritiro sta in `80_data` | Sì: è la regola di §11.14. Il changeSet del ritiro lo dichiara in intestazione, col divieto di ritoccare il CSV |
| D-P3-4 | `via_efba` resta l'unica `fn_scope_ef_whitelist_via_*` | Resta col suo nome (D-PE-2); si corregge solo il COMMENT |

**Le scelte di Tid (2026-12-24).** D-P3-1, D-P3-2, D-P3-3 e D-P3-4 accolte come proposte. Il via e il range lo
stesso giorno: da `-15`.

**Esito (2026-12-24): scritto e provato sullo scratch, non applicato.** Sette changeSet sui dodici numeri previsti.

| ChangeSet | Fase | Che cosa fa |
| --- | --- | --- |
| `20261224-15` | `20_code/script` | `fn_pgtap_emittente_sr_operatore`: il commento del corpo nomina il modo `soggetto_ruolo` del risolutore al posto di `via_sr` |
| `20261224-16` | `20_code/script` | ritira `fn_scope_ef_whitelist_via_sr` e `fn_check_ba_visible_for_emittenti`; preCondition «nessun corpo, policy o vista li nomina» |
| `20261224-17` | `20_code/script` | quattordici COMMENT al presente: le dodici policy, `fn_check_user_emittente_scope`, `fn_scope_ef_whitelist_via_efba` |
| `20261224-18` | `20_code/dbops` | `fn_genera_risolutori_emittente`: il COMMENT che scrive sui risolutori nomina `fn_scope_ef_via`. Il COMMENT vivo converge in `90_end/20261107-39`, senza un changeSet a parte |
| `20261224-19` | `80_data` | ritira le tre funzioni del registro; stessa preCondition |
| `20261224-20` | `80_data` | toglie il trigger sul padre, poi `DROP TABLE` delle due tabelle e delle due ombre, senza `CASCADE`; forward-only |
| `20261224-21` | `80_data` | toglie le righe 36 e 50 di `dbops.storico_scope_policy`, le due di `config.storico_set_storicizza`, quella di `dbops.fk_index_policy`; i due CSV nello stesso giro |

**Scostamenti dall'analisi, dichiarati.**

* **Il trigger sul padre si toglie per funzione e argomenti, non per nome.** Il nome porta un hash
  (`trg_identita_digitali_a10_identita_scope_bindings_block_ef3f5e`): `-20` cerca i trigger di
  `dbops.trgfn_prevent_deactivate_if_children` che hanno come primi due argomenti `config` e una delle due
  tabelle, fuori dalle due tabelle, e li toglie con `DROP TRIGGER IF EXISTS` (linee guida SQL §11.5).
* **`rls/test-fn-scope-ba-ownership-ruolo-aware` non si toglie, si porta.** Era l'unico a provare che una veste
  `API_CLIENT` non vede i conti: i suoi casi stanno ora in `rls/test-perimetro-conti-veste-ruolo-aware-v1`, sulla
  composizione delle policy (`fn_scope_ba_perimetro` su `fn_get_identita_ba_perimetro`).
* **Una policy in più cade con le tabelle**: `rls_sto_identita_scope_bindings_ef_whitelist`, sull'ombra dei legami.
* **Le pagine `manual/` tolte sono nove**, non dieci: cinque funzioni di `script`, due tabelle di `config`, due di
  `storico`.
* **I cinque casi di `fn_check_ba_visible_for_emittenti`** in `script/test-ba-emittente-risoluzione-v1` passano alla
  composizione `fn_scope_ef_perimetro(perimetro, fn_get_ba_emittente_sr_id(conto))`. Il caso del perimetro `NULL`
  cambia risposta attesa, da «nessuno» a «tutti»: è la convenzione della policy, quella che il BE usa dal
  2026-12-24 (la quarta garanzia della tabella qui sopra).

**pgTAP.** Nati `script/test-registro-regole-di-scope-ritirato-v1` (dieci asserzioni: tabelle, ombre, funzioni,
la famiglia `fn_scope_ef_whitelist*` ridotta a `via_efba`, il trigger cercato per argomenti, corpi, policy e
viste, COMMENT, i tre registri) e `rls/test-perimetro-conti-veste-ruolo-aware-v1`. Tolti i tre test delle funzioni
del registro e quello portato. Adeguati `script/test-fn-scope-ef-via-v1`,
`script/test-emittente-attivo-impersonazione-scope`, `script/test-ba-emittente-risoluzione-v1`,
`rls/test-rls-legami-della-veste-v1` (resta `config.profili_accesso_bindings`, tre asserzioni).

**La prova** (`scripts/prova_changeset.py`, scratch, 2026-12-24), con le preCondition di `-16`, `-19` e `-20`
simulate nel punto in cui girano, la convergenza `90_end/20261107-39` e le due automazioni di `ci_apply`:

* estratto eseguito per intero; dopo `ci_apply` il trigger sul padre e le ombre **non rinascono**;
* il test del ritiro: 0 su 10 senza l'estratto, 10 su 10 con; `test-fn-scope-ef-via-v1` da 14 su 16 a 16 su 16;
  gli altri quattro adeguati e il test nuovo del perimetro dei conti verdi;
* regressione su 113 presidi che toccano perimetro, veste, storico, automazioni e registri: nessun rosso nuovo
  (i rossi già presenti senza l'estratto sono gli stessi con l'estratto: lo scratch corre da proprietario);
* **il ritorno**: i blocchi di `-21 … -15` eseguiti in ordine inverso dopo l'andata. Definizione, COMMENT e
  proprietario delle cinque funzioni ricreate, di tutte le altre di `script` e `dbops` e dei COMMENT delle
  policy tornano identici a prima; i permessi sono gli stessi (cambia solo l'ordine delle voci). Le quattro
  tabelle non tornano: `-20` è forward-only;
* i guardrail statici sui sette YAML e sui pgTAP toccati: verdi.

**Limiti della prova.** Lo scratch non ha i dati dell'applicazione e la prova non passa dal loader di Liquibase:
i due `loadUpdateData` dei CSV ritoccati (righe tolte, campi ricontati) li vede il primo apply. La prova non vede
il `tagDatabase` di `ci_apply`. I pgTAP sono corsi da proprietario: quelli di perimetro li conferma la suite col
runner.

**Esito della verifica critica (2026-12-24, `/verifica-db`, sessione di revisione).** Nessuno dei sette changeSet è
applicato (letto dal `databasechangelog` di dbdev e dello scratch). **Nessun difetto nei changeSet e nei pgTAP.**

* Il censimento dei nomi ritirati rifatto sul catalogo di dbdev e dello scratch (corpi con `pg_get_functiondef`,
  policy, viste, COMMENT, argomenti dei trigger, default, CHECK, `dbops.fk_index_policy`): i due database danno lo
  stesso elenco, e ogni voce è toccata dal lotto. Nessun CSV di seed nomina una funzione o una tabella ritirata,
  tranne `scope_policy.csv`, che non si tocca.
* Da zero (linee guida SQL §11.14), letto sui changelog: nessuna fase tardiva riscrive i COMMENT di `-17`; le dodici
  policy nascono in `00_schema`; `90_end/20261129-14` nomina le due tabelle solo nel blocco di ritorno; i changeSet
  di `80_data` che leggono i due registri dello storico non pretendono le righe tolte dai CSV. Le quattro tabelle
  sullo scratch sono nate `EXECUTED`, non sotto `MARK_RAN`: il `DROP` senza `IF EXISTS` regge.
* Il blocco di ritorno di `-15`, `-17`, `-18`, eseguito da solo, non cambia niente (il «prima» nei file è il vivo);
  andata e ritorno di `-15 … -19`: definizione, COMMENT, proprietario e permessi identici.
* Prova rifatta sullo scratch con la convergenza `90_end/20261107-39` e i tre changeSet **veri** di `ci_apply` in
  coda (automazioni, scope dello storico, grant): il test del ritiro da 0 a 10 su 10; i quattro adeguati e il test
  nuovo del perimetro dei conti verdi; `test-comment-al-presente-v1` 8 su 8. Guardrail statici verdi.
* Corretto: le due guide in più qui sopra fra le «Guide verificate». Restano i limiti dichiarati in «Limiti della
  prova», più uno: l'ordine **da zero** è letto sui file, non eseguito (lo dà la CI).

**Chiusura (2026-12-24).** Tid ha applicato il lotto con `ci_apply`: sul `databasechangelog` di dbdev i sette
changeSet sono `EXECUTED`. I pgTAP sono verdi (esito riferito da Tid). La doc autogenerata è rigenerata da dbdev
dopo l'apply: escono nove schede (cinque funzioni di `script`, due tabelle di `config`, due di `storico`) e le
voci degli indici; cambiano le schede di `anagrafiche.identita_digitali` (senza il trigger sul padre), di
`fn_check_user_emittente_scope`, `fn_scope_ef_whitelist_via_efba`, `fn_pgtap_emittente_sr_operatore`,
`fn_resolve_emittente_fiscale_id` (il COMMENT converso in `90_end`) e `dbops.fn_genera_risolutori_emittente`.
Committato su richiesta di Tid, coi soli file di questo giro: il lotto `20261224-03 … -12` dell'altra
sessione, applicato insieme, ha il suo commit (`f3d6cf6b5`).

**Trovato dalla CI (2026-12-25).** Da zero il migrate si fermava su `20261223-85`, del passo 1: la sua `preCondition`
trovava viva `vendite.fn_chiudi_versioni_listino_scadute`, che nomina un adattatore e che `90_end/20261216-57` ritira
**dopo** `20_code`. Sui database già migrati era sparita prima, quindi lì non si vedeva. Con l'ok di Tid la `preCondition`
la lascia fuori dal conteggio; `changes` e rollback non cambiano. Provato sullo scratch in `ROLLBACK`: con la funzione
viva la domanda vecchia dà 1 e la nuova 0, e un altro lettore costruito la ferma ancora. ⚠️ La CI non era mai andata
oltre `-85`. **Esito:** lo scratch ricostruito da zero lo stesso giorno arriva in fondo, con `-85` e i nove changeSet di
Q-S-6 `EXECUTED` (letto nel suo `databasechangelog`). La CI su GitHub parte col push.

**Guide e pagine, esito.** Aggiornate nello stesso giro, con la data: `architettura-multi-face-auth` (via il
paragrafo del registro e il diagramma §10.3), `architettura-permessi-e-autorizzazioni`, `contratto-guc-app`,
`risorse-umane-e-accessi`, `storicizzazione-tabelle`, linee guida SQL §10 (gli esempi passano a
`fn_check_user_emittente_scope`; la regola del `num_nulls` resta senza esempio vivo: l'unica policy che lo era è
caduta con la tabella), `postgresql/row-level-security`. Pagine `manual/` corrette: `fn_scope_ef_via`,
`fn_scope_ef_whitelist_via_efba`, `fn_scope_ef_perimetro`, `fn_get_ba_emittente_sr_id`, `identita_digitali`,
`ddt`, `ordini`, `fatturazione_lotti`, `fatture_fondi_fattura_source`, `shop.ricevute`; della doc `backend/`,
`api_pratica_detail` (il catalogo dei building block era già allineato dal giro BE). Aggiornata la riga di
`sviluppo-multi-face-da-completare`. Gli indici `index.md` degli schemi e le schede sono generati: li rigenera
Tid. Restano commenti di storia che nominano i nomi ritirati in una ventina di pgTAP e nei changeSet già
applicati: non si toccano.

### 5.5 Q-S-2: il censimento alla ripresa, la misura e l'analisi (2026-12-24)

Via di Tid al giro 5-bis il 2026-12-24. Tutto in sola lettura: nessun changeSet scritto, niente applicato. La
misura usa solo oggetti temporanei, in transazioni annullate sullo scratch.

**Che cosa esiste già sulla lettura delle GUC d'identità.**

| Oggetto | Che cosa garantisce | Presidio |
| --- | --- | --- |
| `script.fn_utente_di_sessione(p_chi)` | la sede di `app.current_user_id` per funzioni, viste e policy: vuota dà `NULL`, un valore che non è un id dà `E_SCRIPT_CHIAMATA_NON_VALIDA` col nome di chi legge (Q60 (a), Tid 2026-11-22; giri 8 e 8b di `brief-db-revisione-ui`, 2026-11-23) | `script/test-fn-utente-di-sessione-v1`, test 14 … 17: nessuno legge la GUC da sé |
| la grafia del cancello nelle policy | `(SELECT current_setting('app.ruolo_applicativo', true) = '<VESTE>')`, una sola (Q-TR-1, Tid 2026-12-09) | `script/test-scope-ef-perimetro-una-volta-per-istruzione-v1`, test 7 (testo), 4 (piano), 8 (stima) |
| `script.fn_current_identita_context()` | la tripla, campo per campo; la legge solo `fn_get_user_profile` | — |
| `ui.fn_veste_corrente()` | la veste per le schermate (`20260923-11`): vuota o fuori dominio dà `NULL`, «tutte le vesti», mai un'eccezione | la leggono cinque funzioni di `ui` |
| `script.fn_veste_della_sessione(identità, utente)` | **un'altra domanda**: la veste letta dalle tabelle, prima che le GUC siano scritte | il nome della sede nuova non le deve somigliare |

**I lettori di oggi non sono più i sette del 2026-12-20** (catalogo di dbdev, `prosrc` e corpi SQL, 2026-12-24).
Dal giro `20261223-41 … -57` `fn_resolve_livello_area` e `fn_get_user_permissions_map` non leggono più la GUC: la
legge la sede della catena d'area, `fn_get_permessi_effettivi_aree`. `dbops.fn_storico_arma_scope` non è un
lettore: scrive il testo delle policy dello storico. Nessuna vista legge le GUC.

Che cosa risponde ciascuno, provato sullo scratch il 2026-12-24 cambiando la sola `app.ruolo_applicativo`:

| Lettore | `CLIENTE` | vuota | fuori dominio |
| --- | --- | --- | --- |
| il cancello di una policy (342 letture in 215 policy su 221; con lui `dbops.fn_accoda_lavoro`) | chiuso | chiuso | chiuso, in silenzio |
| `script.fn_is_super_admin` | falso | risponde per la credenziale | falso, in silenzio |
| `fn_get_permessi_effettivi_aree`, `_azioni`, `_oggetti` | niente identità, niente super admin | rispondono per la credenziale | `22P02` grezzo |
| `script.fn_current_identita_context` (e `fn_get_user_profile`) | `CLIENTE` | `NULL` | `22P02` grezzo |
| `ui.fn_veste_corrente` | `CLIENTE` | `NULL` | `NULL`: tutte le vesti |

`app.current_identita_id` la leggono 26 policy (`NULLIF(…)::bigint` dentro la sottoquery del perimetro) e
`fn_current_identita_context`: un valore che non è un numero dà il `22P02` grezzo, come faceva l'utente prima di
Q60. `app.soggetto_ruolo_id` la legge solo `fn_current_identita_context`.

**I «due significati» della GUC vuota non sono un difetto: sono due domande.** Il cancello chiede «la sessione è di
questa veste?», e senza veste la risposta è no. Le quattro funzioni dei permessi chiedono «la sessione è di
un'**altra** veste?», perché ricevono l'utente come parametro e servono anche fuori da una richiesta (processi,
pgTAP): senza veste la risposta è no, e rispondono per la credenziale. Le due risposte non si contraddicono.
A2-4 si chiude così: nessuna delle due va cambiata. Ciò che manca è che la domanda abbia un nome e una sede.

**Il difetto è il valore fuori dominio: ha quattro risposte.** Il backend scrive la GUC dalla colonna
`identita_digitali.ruolo_applicativo`, quindi un valore fuori dall'enum è un chiamante rotto. Oggi a un chiamante
rotto le policy rispondono «nessuna riga», il super admin «no», le catene dei permessi con un errore fuori
catalogo, le schermate con «tutte le vesti». Per l'utente la stessa domanda ha una risposta sola dal 2026-11-23.

In più le tre catene portano la stessa premessa copiata tre volte (la lettura della veste, il ramo «altra veste»,
`fn_has_identita_attiva`, `fn_is_super_admin`), e `fn_is_super_admin` rifà al suo interno la stessa lettura.

**La misura** (fatti datati: scratch `zeroerp_ruoli`, 2026-12-24, da owner con `FORCE ROW LEVEL SECURITY` su
tabelle temporanee, la sede come funzione `pg_temp`; `row_security_active` vero).

* **La stima non cambia.** Su 6000 righe: il cancello nudo di prima del 2026-12-09 ne stima 30; la forma di oggi
  3000; la sede in sottoquery 3000, sia plpgsql sia SQL. Il piano è lo stesso `InitPlan`.
* **Una lettura**: il confronto nudo 0,06 µs; una sede plpgsql fra 0,7 e 2,4 µs secondo come controlla il
  dominio; `fn_utente_di_sessione`, che le policy chiamano già, 0,8 µs.
* **Un'istruzione** (una riga per chiave, pianificata ogni volta): 23,7 µs con la forma di oggi, 33-35 µs con la
  sede, plpgsql o SQL. Sono circa 10 µs in più per ogni tabella sotto policy che l'istruzione tocca. Per confronto,
  il perimetro dell'operatore, che ogni policy calcola già una volta per istruzione, costa 79 µs.

La misura poteva portare un controesempio contro la sede nelle policy, e non lo porta. Non è lei il motivo della
proposta: i motivi sono qui sotto, sul modello.

**La storia delle decisioni che la proposta tocca.**

* Q60 (a) (2026-11-22): l'utente di sessione da una sede, anche nelle policy. La proposta la **completa** per le
  altre due GUC che decidono un accesso.
* Q-TR-1 (2026-12-09): il cancello in una sottoquery non correlata. La regola **resta**; cambia la grafia che il
  test 7 del presidio fissa.
* `20260923-11`: `ui.fn_veste_corrente` non solleva mai. D-VS-5 (b) la **revoca** per il solo valore fuori dominio.

**Le scelte per Tid.**

* **D-VS-1 — la sede.** `script.fn_ruolo_applicativo_di_sessione(p_chi)`, gemella di `fn_utente_di_sessione`:
  rende `config.ruolo_applicativo`; GUC assente o vuota `NULL`, e decide chi legge; un valore fuori dall'enum
  `E_SCRIPT_CHIAMATA_NON_VALIDA` col nome di chi legge. Proposta: sì.
* **D-VS-2 — le policy.** (a) Passano alla sede: `(SELECT script.fn_ruolo_applicativo_di_sessione('<schema>.<tabella>.<policy>') = '<VESTE>')`.
  Il confronto diventa fra valori dell'enum, quindi una veste scritta male in una policy è rifiutata alla
  creazione, dove oggi dà zero righe in silenzio; il chiamante rotto si ferma con un codice a catalogo; il presidio
  «nessuno legge la GUC da sé» vale senza eccezioni, come per l'utente. Costa il giro: 215 policy riscritte per
  schema come Q-TR-2, il generatore dello storico, i due presidi. (b) Restano come sono: la grafia è una sola ed è
  presidiata, e la sede vale per le sole funzioni. Proposta: (a).
* **D-VS-3 — l'identità.** `script.fn_identita_di_sessione(p_chi)` con lo stesso contratto, per le 26 policy e per
  `fn_current_identita_context`. Proposta: sì insieme a D-VS-2 (a), perché quelle policy si riscrivono comunque;
  con D-VS-2 (b) resta fuori.
* **D-VS-4 — la premessa copiata nelle tre catene.** Un building block che rende i due flag dell'operatore nel
  contesto della sessione (ha la veste di operatore, è super admin), letto dalle tre catene; `fn_is_super_admin`
  legge la veste dalla sede. Le risposte non cambiano. Proposta: sì, nello stesso giro, perché le tre funzioni si
  ricreano comunque.
* **D-VS-5 — `ui.fn_veste_corrente`.** (a) Resta com'è, esenzione dichiarata nel presidio col suo motivo.
  (b) Legge dalla sede: vuota resta «tutte le vesti», fuori dominio diventa errore. Proposta: (b) con D-VS-2 (a),
  perché a quel punto ogni lettura di una tabella sotto policy si ferma comunque e il ripiego non protegge niente;
  (a) con D-VS-2 (b).

Senza scelta: `dbops.fn_accoda_lavoro` e `fn_current_identita_context` leggono dalla sede, con le risposte di oggi.

**Le scelte di Tid (2026-12-24).** ✅ D-VS-1 … D-VS-5 accolte tutte come proposte: le due sedi, le policy sulla
sede (D-VS-2 (a)), il building block della premessa, `ui.fn_veste_corrente` dalla sede (D-VS-5 (b)). Via al giro e
range: da `20261224-22`. Occupati subito `-22 … -45`; i numeri che avanzano si tolgono a giro chiuso.

**Il giro, se accolto con D-VS-2 (a).** Le sedi e il building block con i loro pgTAP; i sei lettori ricreati dal
catalogo; le `ALTER POLICY` generate dal testo vivo, un changeSet per schema in `00_schema` (dieci schemi) e lo
storico in `90_end`, come Q-TR-2; `dbops.fn_storico_arma_scope`; i presidi (`test-fn-utente-di-sessione-v1` esteso
alle due GUC o un gemello, il test 7 della grafia, la riga della sede fra le funzioni economiche di
`test-policy-funzioni-cost-v1`). Una ventina di changeSet: servono il via e il range.

**Guide verificate** (`scripts/guide_coinvolte.py --oggetti` sui dieci oggetti, 2026-12-24: otto guide, una nota).

* `contratto-guc-app`: **indietro già oggi** al §6, che nominava ancora `fn_resolve_livello_area` e
  `fn_get_user_permissions_map` fra i lettori: corretto in questo giro. §4.1, §4.2, §6, §7.2, §7.3 e l'area
  tecnica vanno **indietro col giro** e si riscrivono lì.
* Linee guida SQL §10.3 (gli esempi) e §10.4 (la regola delle «altre GUC» e l'helper): **indietro col giro**.
* `architettura-permessi-e-autorizzazioni` §6.4 (la tabella «Usato da») e `architettura-multi-face-auth` §6.2:
  **indietro col giro**, una riga ciascuna.
* `risorse-umane-e-accessi`, `emittenti-fiscali`, `gestione-code-di-lavoro`,
  `processi-automatici-classe-e-identita`, `storicizzazione-tabelle` e la nota
  `anagrafiche/_emittente-del-billing-account`: **coerenti**, descrivono il cancello e non come si legge.
* `script.fn_get_user_permissions_map` non è citata da nessuna guida: è un dettaglio del profilo, non un concetto.

**Ricadute sul team BE/FE** (censite in lettura; la richiesta è scritta nel §7).
`core/services/permissions_resolver.py` legge `app.ruolo_applicativo` con un `current_setting` suo: passa alla
sede. `E_SCRIPT_CHIAMATA_NON_VALIDA` è già nelle policy d'errore generate. Nessun altro file dell'applicazione
legge le due GUC: le scrive `jwt_audit_authentication.py`.

**Esito (2026-12-24): scritto e provato sullo scratch, non applicato né committato.**

| ChangeSet | Che cosa |
| --- | --- |
| `20261224-22`, `-23` | le due sedi: `script.fn_ruolo_applicativo_di_sessione(p_chi)`, `script.fn_identita_di_sessione(p_chi)`. GUC assente o vuota `NULL`; fuori dominio `E_SCRIPT_CHIAMATA_NON_VALIDA` col nome di chi legge |
| `-24`, `-25` | le due domande: `script.fn_sessione_di_altra_veste(p_veste, p_chi)` (senza veste: `false`) e `script.fn_operatore_nel_contesto(p_auth_user_id, p_chi)` (`ha_identita`, `e_super_admin`), la premessa di D-VS-4 |
| `-26 … -30` | i lettori: `fn_is_super_admin`, le tre catene (`-27`), `fn_current_identita_context`, `dbops.fn_accoda_lavoro`, `ui.fn_veste_corrente` (D-VS-5 (b)) |
| `-31` | `dbops.fn_storico_arma_scope`: il generatore scrive il cancello con la sede |
| `-32 … -41` (`00_schema`) | le policy, un changeSet per schema: 158 policy, 285 cancelli e 26 letture dell'identità. `ALTER POLICY` generate dal testo vivo; preCondition `HALT` sul numero di policy ancora nella forma di prima più le due sedi |
| `-42` (`90_end`) | le policy dello storico, dal modello del generatore: riscrive quelle uguali al modello di prima, salta quelle già nuove, si ferma su un testo che non viene dal generatore. Idempotente, senza preCondition |

Il corpo dei sette lettori viene dal vivo: il generatore di lavoro asserisce che il corpo nello YAML ancorato sia
uguale a `prosrc` prima di applicare le sostituzioni, e la testata si ri-ancora con `%TYPE`. Il nome
`fn_ruolo_applicativo_di_sessione`, e non «veste di sessione», perché `script.fn_veste_della_sessione` esiste già
e risponde a un'altra domanda (la veste è della credenziale ed è utilizzabile).

**Le prove** (`scripts/prova_changeset.py`, scratch, 2026-12-24):

* l'estratto dei ventuno changeSet eseguito per intero, in `ROLLBACK`; catalogo identico prima e dopo. Le
  preCondition di `-24 … -41` risultano «non girerebbe» lette prima dell'estratto, perché contano le sedi che il
  lotto stesso crea: è atteso;
* **andata**: 201 policy cambiate (158 più le 43 dello storico armate sullo scratch; su dbdev sono 57), nessuna
  legge più le due GUC, comando, ruoli e `PERMISSIVE` invariati; il testo che PostgreSQL ricostruisce è uguale a
  quello generato, per tutte (328 cancelli, tutti col nome della propria policy). Degli otto oggetti ricreati
  cambiano solo corpo e, dove riscritto, COMMENT: proprietario, permessi, `SECURITY`, volatilità, `COST`, `SET` e
  firme sono gli stessi; una firma per nome;
* **ritorno**: i blocchi di rollback dei ventuno, in ordine inverso, riportano funzioni e policy identiche a
  prima (definizione, COMMENT, permessi);
* **misura per l'elenco delle economiche**: 20.000 chiamate in 11,7 ms la veste e 15,7 ms l'identità (ciclo vuoto
  0,9 ms; la lettura a mano 3,4 e 3,7 ms; `fn_utente_di_sessione` 7,7 ms). Entra come fatto datato in
  `test-policy-funzioni-cost-v1`;
* **pgTAP, senza e con l'estratto**: il nuovo `script/test-sedi-veste-e-identita-di-sessione-v1` 39 su 39 dopo la verifica critica (38 alla scrittura; forma,
  risposte, valori rifiutati, le due domande, i sette lettori col valore rotto, il cancello di una policy
  costruita, la veste scritta male rifiutata alla creazione della policy, il presidio su funzioni, viste e
  policy con quattro esenzioni chiuse); adeguati e verdi `script/test-scope-ef-perimetro-una-volta-per-istruzione-v1`
  (test 4, 7, 8), `script/test-policy-funzioni-cost-v1`, `ui/test-fn-lista-colonne-ricerca-full-v1` (test 16),
  `rls/test-rls-policies-structure`, `rls/test-rls-policies-20260420-structure`. Ripetuti col `search_path`
  dell'applicazione. In più i 57 pgTAP che nominano una delle funzioni ricreate o ne leggono il corpo: nessun
  rosso nuovo, gli stessi rossi senza e con l'estratto;
* i guardrail statici (forme, COMMENT al presente, letterali SQL, testo di catalogo e preambolo dei pgTAP): verdi.

**Limiti della prova.** I pgTAP sono corsi da proprietario: quelli di perimetro li conferma la suite col runner.
La prova non vede l'ordine da zero né `ci_apply`: che nessuna policy fuori dallo storico nasca in una fase
tardiva è letto sui changelog; il generatore dello storico in `ci_apply` gira dopo `-31` e scrive la forma nuova.
Su dbdev le policy fuori dallo storico sono uguali allo scratch (confronto del 2026-12-24), quelle dello storico
sono tutte nel modello di prima: se nel frattempo ne nasce una, `-32 … -41` si fermano sulla preCondition e si
rigenerano.

**Garanzie ritirate** (regola di `.codex/AGENTS.md`). Tutte per lo stesso caso: una GUC con un valore **fuori
dominio**. Il backend scrive solo il valore della colonna della veste o la stringa vuota
(`jwt_audit_authentication.py`), quindi il caso è un difetto di chi apre la sessione.

| Garanzia | Chi la dava | Lettori | Esito |
| --- | --- | --- | --- |
| `ui.fn_veste_corrente` non solleva mai: una veste che non esiste vale «tutte le vesti» | la funzione (blocco `EXCEPTION`) | le liste, le dashboard, la ricerca libera | cade per scelta (D-VS-5 (b)): errore dalla sede. Senza veste resta `NULL` |
| una veste che non esiste nasconde le righe senza errore | il confronto come testo nelle policy | ogni lettura sotto RLS | cade per scelta (D-VS-2 (a)): la lettura si ferma col codice e il nome della policy |
| `fn_is_super_admin` risponde `false` a una veste che non esiste | il confronto come testo | policy delle email, permessi, profilo | cade: errore dalla sede |
| le tre catene, `fn_current_identita_context` e le policy del cliente danno `22P02` | il cast scritto sul posto | il resolver del backend, il profilo | cambia il codice: `E_SCRIPT_CHIAMATA_NON_VALIDA`, già nelle policy d'errore del BE |
| `dbops.fn_accoda_lavoro` risponde `E_CODA_SCOPE_ALTRUI` a una veste che non esiste | il confronto come testo | chi accoda | cambia il codice: `E_SCRIPT_CHIAMATA_NON_VALIDA`. Senza veste resta `E_CODA_SCOPE_ALTRUI` |

**Guide e pagine, esito.** Aggiornate nello stesso giro, con la data: `contratto-guc-app` (§1, §2, §4.1, §4.2,
§4.4 «Una sede per ogni valore», §5.2, §6, §7.2, §7.3, §7.5, area tecnica, «Vedi anche»), linee guida SQL (§10.3
gli esempi e la regola della veste, §10.4 la regola delle tre sedi, §10.6-bis l'esempio del `num_nulls`),
`architettura-permessi-e-autorizzazioni` §6.4, `postgresql/row-level-security`. `architettura-multi-face-auth`
§6.2 riletta: descrive il cancello e non come si legge, resta com'è. Pagine `manual/` nuove:
`fn_ruolo_applicativo_di_sessione`, `fn_identita_di_sessione`, `fn_sessione_di_altra_veste`,
`fn_operatore_nel_contesto`. Corrette: `fn_is_super_admin`, le tre catene (la riga di «⚠️ Che cosa oggi non
copre» sul cast grezzo è tolta: il difetto è chiuso), `fn_current_identita_context`, `fn_utente_di_sessione`,
`dbops/fn_accoda_lavoro`, `dbops/fn_storico_arma_scope`, `ui/fn_veste_corrente`, `ui/fn_resolve_lista_config`,
`ui/fn_resolve_dashboard_config`. I COMMENT di `fn_check_azione_processo`, `fn_resolve_livello_oggetto` e
`fn_get_user_profile` nominano la GUC per descrivere il cancello: riletti, restano veri. Gli indici e le schede
sono generati: li rigenera Tid dopo l'apply.

**Esito della verifica critica (2026-12-24, `/verifica-db` in una sessione nuova).** Nessun difetto nei ventuno
changeSet. Rifatto in lettura e in prova:

* nessuno dei ventuno è nel `databasechangelog` di dbdev né dello scratch; nessun numero doppio; nessun changelog
  pushato modificato (i soli `M` sono i quattro CSV `ui/lista_*` dell'altro cantiere);
* le 158 espressioni di ritorno di `-32 … -41` confrontate col vivo, in sola lettura, su dbdev e sullo scratch:
  uguali (tre differiscono per i soli rientri di un'espressione su più righe). Ogni cancello è nella forma
  `= '<VESTE>'` (285) e ogni `p_chi` è il nome della propria policy: nessuna forma negata, per cui la GUC vuota
  letta come `NULL` cambierebbe la risposta;
* chi **scrive** le due GUC, censito sul catalogo di dbdev e nei pgTAP: quattro helper di test, con `OPERATORE` o
  col valore salvato; nei pgTAP i valori fuori dominio stanno solo in questo giro
  (`test-sedi-veste-e-identita-di-sessione-v1`, `ui/test-fn-lista-colonne-ricerca-full-v1`). Nessuna
  impostazione di ruolo o di database le valorizza;
* l'estratto dei ventuno più `20261224-46`, in `ROLLBACK`, catalogo identico; verdi gli otto pgTAP del giro e, senza
  rossi nuovi, `dbops/test-storico-scope-policy-v1`, `dbops/test-storico-scope-madre-costruita-v1`,
  `storico/test-storico-scope-congelato-v1`, `storico/test-storico-dal-registro-v1`,
  `rls/test-rls-write-policies-structure`, `rls/test-rls-vesti-scope-emittente-v1`,
  `dbops/test-fn-accoda-lavoro-porta-v1`, `script/test-permessi-effettivi-aree-v1`,
  `script/test-permessi-tetto-area-v1`, i due `script/test-fn-is-super-admin*`, `config/test-totp-obbligo-v1`,
  `dbops/test-comment-al-presente-v1`.

Corretto: nel pgTAP nuovo l'operatore del contesto non è super admin, quindi `e_super_admin` di
`fn_operatore_nel_contesto` era provato solo dal lato falso (i casi 27 e 29 erano veri comunque). Aggiunto il caso
**29-bis**, con un super admin costruito: vero in veste `OPERATORE` e senza veste, falso in veste `CLIENTE`. Il
piano passa da 38 a 39. Restano da decidere i segnaposto `-43 … -45`: non sono serviti, e vanno tolti prima
dell'apply (il master autogenerato li includerebbe come changelog vuoti).

**Chiusura (2026-12-25).** I tre segnaposto `-43 … -45` sono tolti. Tid ha applicato il lotto con `ci_apply`:
sul `databasechangelog` di dbdev i ventuno changeSet sono `EXECUTED` (letto il 2026-12-25). Sul catalogo di
dbdev nessuna policy legge più `app.ruolo_applicativo` o `app.current_identita_id` da sé; 215 chiamano la sede
della veste, 57 delle quali nello storico. I pgTAP sono verdi (esito riferito da Tid). La doc autogenerata è
rigenerata dopo l'apply: nascono le quattro schede delle funzioni nuove e le voci negli indici di `script`;
cambiano le schede di `fn_is_super_admin`, delle tre catene, di `fn_current_identita_context`,
`dbops.fn_accoda_lavoro`, `dbops.fn_storico_arma_scope` e `ui.fn_veste_corrente`. Committato su richiesta di
Tid, coi soli file di questo giro: `20261224-46` dell'altra sessione, applicato insieme, ha il suo commit. La
richiesta al team BE (§7) resta aperta e non blocca.

### 5.6 Q-S-11: le righe e i kit (2026-12-25)

Via di Tid il 2026-12-25, coi numeri dal primo libero. Chiuso lo stesso giorno («Chiusura», in fondo).

**D-6, il componente e la distinta** (`20261224-48`). Il controllo 4 di
`script.trgfn_componenti_guard_coerenza_bom` (il legame sta nella distinta alla data) si fa in inserimento e quando
cambiano la voce di distinta, il componente o la riga padre. La proposta del censimento era un `UPDATE OF` sul
montaggio: avrebbe tolto anche i controlli 1, 2 e 3, che fermano i componenti del kit di prima quando la riga
cambia kit e la quantità si propaga. La condizione sta quindi nel corpo, e i cinque montaggi non cambiano.

**D-2, il cambio d'articolo** (`20261224-49`, `-50`). In `script.trgfn_qta_from_operativa` l'articolo e la fonte
entrano fra gli ingressi. Articolo cambiato e unità no: unità base del nuovo e suo fattore, come diceva la domanda
accolta. Unità cambiata nella stessa istruzione: resta. Una riga che passa dalla quantità a valle a quella fissa
senza scriverla riceve `E_QTA_MISSING`, come in inserimento. Un'unità riscritta uguale a prima non si distingue da
una non scritta: la riga prende l'unità base.
Trovato scrivendo: il guard del reso oltre il consegnato era montato su `UPDATE OF quantita, qta_operativa,
ddt_riga_id`, e la quantità base la ricalcola un altro trigger. Già prima, cambiare la sola unità di un reso (da
pezzi a cartoni) superava il consegnato in silenzio; il cambio d'articolo sarebbe stato un secondo varco. Il
montaggio prende tutti gli ingressi.

**D-4, niente componenti senza prezzo proprio** (`20261224-47`, `-51 … -54`). Il guard nuovo
`vendite.trgfn_componenti_guard_riga_con_prezzo`, su contratto e offerta, rifiuta con
`E_DOC_COMPONENTE_RIGA_SENZA_PREZZO` (`DATO_ERRATO`; righe nuove nei due CSV degli errori, messaggio con id 1762). Il
criterio era ricopiato in tre funzioni: ora lo dice `vendite.fn_tipo_eccezione_porta_prezzo`, e le tre copie (i due
init, `script.fn_check_offerta_kit_con_componenti`) sono ritirate a pari esito. I due CHECK del prezzo per tipo
restano la rete, e il pgTAP li valuta tipo per tipo contro la funzione.

**D-5 è decaduta, senza codice (Tid, 2026-12-25): un kit si vende solo a quantità fissa.** «Un kit su una riga a
quantità a valle è ammesso» (2026-12-20) contraddiceva la I-D6 di Tid (2026-10-21,
[brief-db-offerta-emissione-ed-erogazione](brief-db-offerta-emissione-ed-erogazione.md)), che la
domanda di quel giorno non citava. Riletta la contraddizione, Tid conferma la I-D6. È già costruita:
`vendite.fn_articolo_erogazioni` tiene su un kit la sola fonte fissa, il guard del perimetro la fa valere sulla riga
anche in modifica, e la fonte fissa pretende la quantità (`20261224-49`). Un kit senza quantità quindi non si
scrive, e il «coefficiente per uno» di `trgfn_componenti_calcola_quantita` resta un ripiego che nessuna riga
raggiunge. Corretta la pagina `manual/` che lo dava per possibile.

**Garanzie ritirate.** Una, voluta dalla D-6: la modifica di un componente non chiede più se il legame è ancora in
vigore. La fotografia dell'unità e del fattore resta, tranne quando cambia l'articolo a cui apparteneva.
Lettori lato DB della proprietà «il legame del componente è in vigore»: nessuno. Fra le funzioni che leggono i
componenti dei documenti, la sola che apre anche la distinta è `vendite.fn_documento_righe_preview`. E la proprietà
valeva solo nell'istante della scrittura: chiudere un legame nel catalogo non ha mai rigiudicato i componenti già
scritti, quindi un lettore non ci poteva contare neanche prima. Il censimento applicativo è nella richiesta del §7.

**Guide verificate.** `unita-di-misura` §5: indietro, aggiornata (cambio d'articolo). `distinta-dei-kit` §5:
coerente, il codice la raggiunge; aggiunti quando si confronta un componente e la regola di adesione ed esclusione.
`gestione-offerte-commerciali`: coerente: è la I-D6, confermata. `gestione-contratti` §2: coerente (i componenti solo
per OVERRIDE e AGGIUNTA). `gestione-listini`: coerente. Le pagine dei due init tacevano l'ADESIONE: corrette.

**Prova.** Lo scratch era occupato da un'altra corsa, quindi la prova sta su un clone PG19 usa-e-getta dello
scratch, col runner dell'applicazione. Estratto eseguito per intero; ritorno eseguito, e funzioni, commenti, grant
e trigger di `script` e `vendite` tornano identici. pgTAP nuovo
`vendite/test-righe-e-kit-articolo-e-legame-v1`: 21 su 21; senza i changeSet sette asserzioni sono rosse e il file
si ferma alla 17. Prima e dopo su 596 pgTAP (quelli che nominano le tabelle, le funzioni o i registri toccati, più
tutti quelli di `dbops` e `script`): un solo rosso nuovo, il conteggio dei trigger di
`vendite/test-contratti-righe-componenti-v1`, portato da 17 a 18. Cinque file sono rossi anche senza i changeSet,
per ciò che il clone non ha (documenti, canale di log, `pgagent` intero). L'upsert completo dei due CSV degli errori
passa. `plpgsql_check` non dà errori sulle funzioni cambiate. **Non coperto:** `ci_apply` e i dati di dbdev: li vede l'apply.

**Trovato e non toccato.**

* Una riga che passa a un altro kit a **parità di quantità base** non propaga niente, e i componenti del kit di
  prima restano dove sono fino alla prima scrittura. È così anche oggi. Il BE non cambia l'articolo di una riga
  dopo averla creata, quindi serve una scrittura diretta. È scritto in «Che cosa oggi non copre» della pagina del
  guard; il rimedio (rifiutare il cambio di kit con componenti, o rifarli) è una regola nuova e la decide Tid.
* **La copia di un kit con un legame chiuso.** La revisione di un'offerta (`fn_crea_revisione_offerta`) e il passaggio
  a contratto (`fn_push_offerta_a_contratto`) ricopiano i componenti con un inserimento, e lì il legame **nasce**: se
  la voce è finita prima della data del documento nuovo, la copia si ferma con `E_DOC_COMPONENTE_BOM_NON_VALIDA`. È
  così anche prima di questo giro, letto sui corpi e non provato. Se il documento derivato deve tenere la distinta
  di quello a monte è una regola di modello, e la decide Tid.
* I resi senza guard d'ammissione dell'articolo restano la domanda 6 dell'area D (§4.5).

**Esito della verifica critica (2026-12-25).** Nessun difetto nella logica dei changeSet: i corpi di ritorno coincidono
col vivo, le differenze sono solo quelle dichiarate, e il guard nuovo scatta prima della coerenza su tutte e due le
tabelle. Corretto:

* i `COMMENT` dei due init (`-52`, `-53`) erano una cronaca di revisioni: riscritti al presente, col caso in cui
  non creano niente; il ritorno rimette quelli di prima;
* il pgTAP nuovo non provava il legame che cambia perché cambia la **riga padre**: aggiunto il caso 17 su preventivo,
  ordine e DDT (contratto e offerta ammettono una sola aggiunta per articolo), rosso togliendo il ramo. Ora 22 casi;
* pagine `manual/` saltate dal censimento: i due elenchi di trigger dei componenti di contratto e offerta, la riga del
  reso, il conteggio dei controlli su preventivi, ordini e DDT; nelle pagine dei due init i codici d'errore erano
  quelli di prima del 2026-08-07;
* l'header di `distinta-dei-kit` non elencava i tre oggetti che il §5 ora descrive.

**Chiusura (2026-12-25).** Tid ha applicato il lotto: gli otto changeSet sono `EXECUTED` nel `databasechangelog` di
dbdev e dello scratch (letto il 2026-12-25). I pgTAP sono verdi (esito riferito da Tid). La doc autogenerata è
rigenerata da dbdev dopo l'apply: nascono le schede di `vendite.fn_tipo_eccezione_porta_prezzo` e di
`vendite.trgfn_componenti_guard_riga_con_prezzo`, con le voci negli indici di `vendite`; cambiano le schede delle cinque
funzioni riscritte e delle tre tabelle coi trigger toccati. Committato su richiesta di Tid insieme ai documenti di
Q-S-13. Restano aperte le due domande di «Trovato e non toccato» e la richiesta al team BE (§7), che non bloccano.

### 5.7 Q-S-6: la storia riletta, il censimento, l'analisi e la scrittura (2026-12-25)

Ripreso su richiesta di Tid. L'analisi è in sola lettura; che cosa è stato scritto dopo il via sta in «Esito».

**Le due catene, com'erano al censimento.** Tutte e due guardano istanza, ruolo generico, soggetto. Divergono in tre
punti; il primo era nel censimento (F-12), gli altri due no:

| | `script.fn_get_indirizzo` | `script.fn_resolve_indirizzo_documento` |
| --- | --- | --- |
| Tipi di ripiego | le due matrici (ruolo, natura), a catena | nessuno: lo slot ne dichiara uno, e lo prova chi chiama |
| Ordine | prima il **livello**: esaurisce i ripieghi sul ruolo, poi guarda il soggetto | prima il **tipo**: lo cerca su tutti i livelli, poi passa al ripiego |
| Lettori | uno, `script.fn_get_search_detail` | `vendite.fn_doc_indirizzo_default`, `vendite.fn_snapshot_indirizzi_fattura`, `vendite.fn_snapshot_intestazione_fattura` |

I lettori vengono dal catalogo (`prosrc` e `pg_depend`). Il backend non chiama nessuna delle due: le nomina in
commenti, e uno smoke interroga la seconda (`backend/scripts/tests/smoke-indirizzi-documento-catena.py`).

**I controesempi**, costruiti sullo scratch in una transazione annullata, su un cliente società:

1. **Un cliente valido che non si fattura.** Col solo domicilio fiscale sul ruolo, i guard degli obbligatori passano:
   la riga `CL` × `FATT` ammette il ripiego `DOMFISC` (R9 della guida). La catena dei documenti per `FATT` dà zero
   righe, e in quel caso `fn_snapshot_indirizzi_fattura` solleva `E_INDIRIZZO_FATTURA_MANCANTE` (letto sul corpo, non
   eseguito). L'anagrafica dice che il domicilio fiscale basta, la fattura dice di no.
2. **Due indirizzi diversi per la stessa domanda.** Domicilio fiscale sul ruolo e fatturazione sul soggetto: per
   `FATT` la catena dei documenti dà la fatturazione, quella delle matrici il domicilio fiscale.

**Trovato nel lettore delle matrici.** Il dettaglio della ricerca chiede `RES` per il cliente (se la fornitura non ha
un indirizzo) e per gli altri ruoli, `SEDEOP` per il fornitore. Nel seed `RES` non ha ripiego e una società non può
averlo; `SEDEOP` non è fra i tipi del fornitore, e sulla natura non ha ripiego. Una società con la sola sede legale
esce quindi senza indirizzo, come cliente e come fornitore. Letto sui corpi e sul seed.

**La storia.** La catena fra tipi delle matrici nasce fra il 2025-11-30 e il 2026-02-15. Quella dei documenti nasce il
2026-07-30 (C-14b di `piano-db-satelliti-fattura`) come estrazione della catena **Python** dei documenti: la prima non
è citata. Il ripiego dello slot è del 2026-10-11 (§7.2 a di `brief-db-indirizzi-documento-seguono-il-cliente`), e
lascia fuori la fattura «perché ha la sua funzione»; il `CHECK` `chk_tipi_indirizzi_allowed_ripiego_solo_slot` lo
impone. Il 2026-11-16 `brief-db-fornitore-privato-indirizzi` (§8.2, punto 5) nota che il ripiego delle matrici ha due
mestieri, requisito e risoluzione.

**La forma proposta.** Un building block in `script` riceve ruolo, istanza e un **elenco ordinato di tipi**, e dice
quale indirizzo ha trovato: il livello (istanza, ruolo, soggetto), il tipo, e l'id in **due colonne distinte**, una per
tabella, così un id del soggetto non si scambia più con uno del ruolo. Quali tipi provare lo dichiara chi chiama.
`fn_resolve_indirizzo_documento` tiene firma e risposta e ci sta sopra.

**Le scelte per Tid.** ✅ Accolte tutte e quattro come proposte, col via e i numeri dal primo libero (Tid, 2026-12-25).

| # | Domanda | Proposta | Rapporto con le decisioni prese |
| --- | --- | --- | --- |
| D-IN-1 | Prima il tipo o prima il livello? | **Prima il tipo**: un ripiego sostituisce un indirizzo che non c'è, non uno scritto sul soggetto | completa Q-S-6; contraddice la «Policy di risoluzione» della guida |
| D-IN-2 | La fattura accetta il domicilio fiscale quando manca la fatturazione? | **Sì**, come ripiego dichiarato sulla riga `FATTURA` × `FATT`, togliendo il `CHECK`; se mancano tutti e due la fattura si ferma come oggi | completa la decisione del 2026-10-11, che lasciava fuori la fattura |
| D-IN-3 | Che indirizzo mostra il dettaglio della ricerca? | Un elenco: residenza, sede legale, domicilio fiscale; per il fornitore la sede operativa davanti | nuova |
| D-IN-4 | `fn_get_indirizzo` e `fn_get_indirizzo_by_soggetto` si ritirano? | **Sì**: con D-IN-3 non hanno più lettori. Il ripiego delle matrici resta per il requisito degli obbligatori | **revoca** la risoluzione per matrici (2025-11-30 … 2026-02-15) |

**Il costo di D-IN-4, dichiarato.** Il ripiego su una riga **non obbligatoria** delle matrici (per esempio `CL` ×
`SPED` → `RES`) non lo leggerebbe più nessuno, e la maschera di configurazione continuerebbe a offrirlo. L'alternativa
è tenere `fn_get_indirizzo` sopra il building block, con la catena delle matrici scritta una volta sola.

**Resta fuori.** Lo slot `CON` degli altri documenti ha il solo ripiego `FATT`: per il cliente del controesempio 1 resta
vuoto, e l'operatore sceglie l'indirizzo a mano. Sulla fattura l'operatore non c'è.

**Guide verificate.** `gestione-degli-indirizzi`: contraddetta («Policy di risoluzione», «Chi risolve e chi copia»,
«Best practice»), e non nomina la catena dei documenti: si riscrive nel giro. `gestione-ddt`, riga 564: indietro, dice
«best-effort» e dal 2026-10-12 un errore sale. `_indirizzi-obbligatori` e `_tipo-indirizzo-ammesso`: citano le matrici per
il requisito e i tipi ammessi, che non cambiano; da rileggere per intero alla scrittura.

**Prova da scrivere.** I due controesempi come pgTAP. L'asserzione 11 di `test-indirizzi-istanza-cascata` (`count >= 0`)
è vera sempre: si sostituisce. `dbops/test-character-n-v1` elenca `fn_get_indirizzo`: si adegua se si ritira.

**Esito (2026-12-25).** Scritto e provato sullo scratch, non applicato né committato:

| changeSet | Che cosa |
| --- | --- |
| `-55` | `config.tipi_indirizzi_allowed`: via il `CHECK` «ripiego solo sullo slot di default» (D-IN-2) |
| `-56` | `script.fn_trova_indirizzo`: ruolo, istanza ed elenco ordinato di tipi; prima il tipo, poi il livello (D-IN-1) |
| `-57` | `script.fn_resolve_indirizzo_documento` sopra la catena; firma e risposta restano, dichiara `ROWS 1` |
| `-58` | `script.fn_resolve_indirizzo_slot`: il tipo dello slot, poi il suo ripiego. Con la fattura la regola avrebbe avuto due copie |
| `-59` | `vendite.fn_doc_indirizzo_default` legge da `-58`; comportamento invariato |
| `-60` | `vendite.fn_snapshot_indirizzi_fattura` legge da `-58`, ripiego compreso (D-IN-2) |
| `-61` | `script.fn_get_search_detail`: l'elenco dei tipi, una ricerca per chiamata; forma del JSON invariata (D-IN-3) |
| `-62` | DROP di `script.fn_get_indirizzo` e `script.fn_get_indirizzo_by_soggetto` (D-IN-4) |
| `-63` | DROP di `script.fn_get_indirizzi_by_ruolo`, rimasta senza lettori |

I CSV: `tipi_indirizzi_allowed` (`FATTURA` × `FATT` → ripiego `DOMFISC`) e `messaggi_errore` (la spiegazione e la
soluzione di `E_INDIRIZZO_FATTURA_MANCANTE` non nominavano il domicilio fiscale).

*Prove.* Il lotto passa in `ROLLBACK`. Dopo l'andata firme, volatilità, `SECURITY` e permessi delle quattro funzioni
ricreate sono quelli vivi; dopo il ritorno il catalogo confrontato è identico a prima. pgTAP col lotto: nuovo
`script/test-catena-indirizzo-unica-v1` 20 su 20, rosso senza; `vendite/test-snapshot-indirizzi-fattura-v1` 18 su 18;
verdi gli altri quattro file adeguati. Gli altri lettori provati danno gli stessi conteggi con e senza il lotto.
⚠️ Il valore del CSV è simulato con un `UPDATE` nella prova: il caricamento vero lo fa l'apply. La suite intera non è
stata corsa.

*Trovato nel fare.* `test-snapshot-indirizzi-fattura-v1` sullo scratch non trovava la sua fixture e saltava quasi tutte
le asserzioni: ora la costruisce con `dbops.fn_pgtap_crea_fattura`, e prova anche `E_INDIRIZZO_FATTURA_MANCANTE`, che
nell'analisi era solo letto sul corpo.

*Che cosa cambia per chi usa il sistema.* Un cliente col solo domicilio fiscale si fattura; una società compare nel
dettaglio della ricerca col suo indirizzo.

*Garanzie ritirate.* Il `CHECK` che teneva il ripiego sullo slot di default: ora un ripiego è lecito su ogni slot, e lo
legge `-58`. Nel diario degli errori un parametro non valido porta il nome `fn_trova_indirizzo` al posto di
`fn_resolve_indirizzo_documento`; i codici sono gli stessi.

*Aggiunto dopo, su richiesta di Tid (2026-12-25).* `-63` ritira `script.fn_get_indirizzi_by_ruolo`: aveva un solo
lettore, la funzione tolta da `-62`. Il layer ruolo si legge da `anagrafiche.vw_indirizzi_resolved_ruolo`. Escono i suoi
quattro casi pgTAP e la pagina.

*Guide e note.* `gestione-degli-indirizzi` riscritta («Policy di risoluzione», «Chi risolve e chi copia», «La fattura
risolve per istanza», «Lettura e risoluzione», «Best practice», pgTAP) e `gestione-ddt` corretta. `_indirizzi-obbligatori`
e `_tipo-indirizzo-ammesso` rilette: coerenti. Pagine nuove: `fn_trova_indirizzo`, `fn_resolve_indirizzo_slot`,
`fn_doc_indirizzo_default`; riscritta `tipi_indirizzi_allowed`; ritirate le tre delle funzioni tolte. Le schede
autogenerate sono rigenerate dopo l'apply (vedi «Chiusura»).

**Esito della verifica critica (`/verifica-db`, 2026-12-25).** Nessun difetto nei nove changeSet; niente applicato né committato.

* Corretto: la richiesta al BE del §7, che diceva «nessuna richiesta di codice» (lo smoke della fattura va adeguato); la
  pagina `vw_indirizzi_resolved_soggetto`, che taceva il backend fra i lettori; la pagina `api_tipi_ruolo_tipi_indirizzo`,
  che dava il ripiego della matrice per un sostituto automatico dell'indirizzo mancante.
* Provato di nuovo sullo scratch, in `ROLLBACK`: il lotto; il ritorno, col ripiego della fattura già scritto, che lascia
  identiche le funzioni di `script` e `vendite` (corpo, commento, permessi) e i vincoli e commenti di
  `config.tipi_indirizzi_allowed`; quattordici pgTAP, tredici verdi. `script/test-search-soggetti-universale` si
  interrompe allo stesso punto con e senza il lotto: sullo scratch non prova niente.
* Non provato in quella sede: il caricamento vero dei due CSV. L'ha provato l'apply (vedi «Chiusura»).

**Chiusura (2026-12-25).** Tid ha applicato il lotto. Sullo scratch, ricostruito da zero, i nove changeSet sono
`EXECUTED` e la coppia `FATTURA` × `FATT` ha il ripiego scritto dal CSV (letto il 2026-12-25). I pgTAP sono verdi (esito
riferito da Tid). La doc autogenerata è rigenerata: nascono le schede di `script.fn_trova_indirizzo` e
`script.fn_resolve_indirizzo_slot`, cadono quelle delle tre funzioni ritirate, cambiano quelle delle funzioni riscritte e
di `config.tipi_indirizzi_allowed`. Committato su richiesta di Tid. Resta al team BE lo smoke della fattura (§7), che non
blocca.

### 7. Ricadute su BE e FE com'erano al 2026-12-26, tutte chiuse

Le richieste fatte e i loro esiti sono nell'archivio: D-3, G-6, il giro 1b e le due segnalazioni dell'area C2
al §7 dello spostamento del 2026-12-22; il giro BE/FE del 2026-12-23 e del 2026-12-24 (il passo 2 di Q-S-1, il
nome nuovo del confronto fra livelli, la sede della catena d'area, le policy d'errore coi ripieghi, D-21, le
cifre in aumento, l'etichetta di ripiego, il codice di invocazione dell'annullo, la metà BE di B-12) al §7 di
[§«Spostato dal documento vivo il 2026-12-24»](brief-db-revisione-script-storia.md). È committato (`387e179b6`).

Restano:

* **Il passo 3 di Q-S-1 e il ritiro di B-12: nessuna richiesta al team BE/FE.** Il censimento dei lettori è
  fatto in lettura (§5.4): nessuna chiamata, nessun modello;
* **Q-S-4** cambia un contratto letto dal backend. Non ha una richiesta scritta: se decisa, si scrive col
  percorso intero;
* **Q-S-2, una richiesta al team BE, non bloccante.** Il lato DB cambia per primo e il backend di oggi continua
  a funzionare: scrive le GUC come prima e riceve le stesse risposte. Il lato DB è applicato dal 2026-12-25:
  1. `backend/apps/core/services/permissions_resolver.py`, `get_ruolo_applicativo`: la query
     `SELECT NULLIF(current_setting('app.ruolo_applicativo', true), '')` diventa
     `SELECT script.fn_ruolo_applicativo_di_sessione('core.PermissionsResolver.get_ruolo_applicativo')::text`.
     Stesse risposte: la veste, o `None` senza veste. È l'unico lettore applicativo delle due GUC (censimento
     del 2026-12-24 su `backend/`, esclusi i test e i commenti);
  2. `backend/apps/core/tests/services/test_permissions_resolver.py`: i casi che fingono la query leggono la
     funzione; e la pagina `docs/it/backend/core/manual/permissions_resolver.md`, riga di
     `get_ruolo_applicativo`;
  3. niente da fare su `jwt_audit_authentication.py` (scrive il valore della colonna o la stringa vuota: sempre
     in dominio), sul file generato degli errori (`E_SCRIPT_CHIAMATA_NON_VALIDA` c'è già) e sul frontend.

  Da sapere: un test o uno script che scrive in `app.ruolo_applicativo` un valore che non è una veste ora riceve
  `E_SCRIPT_CHIAMATA_NON_VALIDA` alla prima lettura sotto RLS, dove prima vedeva zero righe. Il censimento dei
  valori scritti in `backend/` trova solo vesti vere e la stringa vuota.

  ✅ **Fatta dal team BE il 2026-12-25** (`f149a66db`): i punti 1 e 2. Provata con una
  chiamata vera su dbdev, in una transazione annullata: `OPERATORE` e `CLIENTE` tornano come sono, la GUC vuota
  dà `None`, un valore fuori dominio solleva `E_SCRIPT_CHIAMATA_NON_VALIDA` col nome del chiamante. Il test del
  modulo finge il cursore e guarda solo che la domanda vada alla sede: il binding lo dice la chiamata vera;
* **Q-S-6, una richiesta al team BE, non bloccante: lo smoke della fattura.** Nel codice applicativo non cambia
  niente: il backend non chiama le funzioni ritirate, e quelle che chiama tengono firma, risposta e codici. Dopo l'apply `backend/scripts/tests/smoke-fattura-indirizzi-snapshot.py` diventa rosso ai
  controlli 1 e 2, e il 2b non prova più gli indirizzi mancanti. Per avere un cliente senza `FATT` sposta quelle righe
  sul primo tipo fuori dall'ambito `FATTURA`, che è `DOMFISC`, ora il ripiego; e se il cliente ha già un `DOMFISC` la
  fattura si risolve comunque. Da cambiare nella «FASE ERRORE»: escludere `DOMFISC` dai tipi di parcheggio, e togliere
  `DOMFISC` oltre a `FATT` su tutti e due i layer, ruolo e soggetto. Se le righe del ruolo da spostare sono due, servono
  due tipi di parcheggio diversi: l'unicità è per ruolo e tipo. Poi rilanciare anche `smoke-indirizzi-documento-catena.py`.
  La pagina `api_search_universale` è già corretta.

  ✅ **Fatta dal team BE il 2026-12-26**: la fase d'errore toglie `FATT` e il suo ripiego sui due layer, un parcheggio
  per tipo. Il ripiego lo legge da `config.tipi_indirizzi_allowed`, non è scritto nello smoke. Rilanciati su dbdev,
  verdi tutti e due: `smoke-fattura-indirizzi-snapshot.py` e `smoke-indirizzi-documento-catena.py`;
* **Q-S-11, una richiesta al team BE, non bloccante.** Il lato DB cambia per primo, e il backend di oggi continua a
  funzionare: gli init rendono 0 come prima, e il BE non cambia l'articolo di una riga già creata. Il lato DB è applicato dal 2026-12-25:
  1. rigenerare `backend/apps/core/services/error_policies_generated.py` e aggiungere il ripiego di
     `E_DOC_COMPONENTE_RIGA_SENZA_PREZZO` in `backend/apps/core/services/error_messages_fallback.py`: «Su una riga di
     adesione o di esclusione non si aggiungono componenti del kit.»;
  2. niente sul frontend: il messaggio arriva dal catalogo, e nessun campo del form va evidenziato;
  3. censire i lettori dei componenti dei documenti (`*_righe_componenti`, `offerte_commerciali_eccezioni_componenti`)
     che contano su «il legame con la distinta è ancora in vigore»: una modifica del componente non lo garantisce più.

  Da sapere, per chi un giorno farà cambiare l'articolo di una riga: l'unità si manda solo se l'operatore l'ha
  scelta diversa; se non cambia, la riga prende quella base dell'articolo nuovo;
* **I numeri di lunghezze diverse dopo un aumento delle cifre** hanno un brief loro,
  [brief-db-progressivo-numerico-sui-documenti](brief-db-progressivo-numerico-sui-documenti.md);
* **Q-S-13, il censimento non trova chi accende l'interruttore.** Nel backend nessuno sceglie la password di un
  altro: l'operatore nasce con un segnaposto non utilizzabile e la sceglie dall'invito
  (`amm_software_service.crea_operatore`), il reset passa da un link monouso, l'iscrizione e l'attivazione della
  veste la chiedono al titolare, il cambio è del titolare, e `crea_primo_amministratore` lo lancia chi diventerà
  amministratore. Resta `provision_utenti_sviluppo`, che genera le password degli utenti `dev.*`: il verbo lo
  rifiuta in PRODUZIONE, e quelle password finiscono nell'ambiente per gli accessi automatici, quindi accendere lì
  l'obbligo fermerebbe gli smoke. Niente è stato acceso.

  **Chiusa senza codice (Tid, 2026-12-25).** La decisione del 2026-12-20 resta com'è, l'obbligo si accende
  quando la password di una persona la imposta qualcun altro: quel gesto non esiste, quindi non c'è dove
  accenderlo. Riletto sul codice anche il reset (`password_reset_views.py`): la password la sceglie la persona
  dal link monouso, e la conferma spegne l'obbligo. Il meccanismo (flag, login, cancello degli obblighi, pagina
  del cambio) resta pronto: chi costruirà un gesto che imposta la password di un altro lo accende lì, con
  `script.fn_imposta_deve_cambiare_password`. Nessuna richiesta al team BE/FE.

  Su richiesta di Tid è corretta, nello stesso giro, la documentazione che diceva il contrario o non lo diceva:
  * `guide/risorse-umane-e-accessi`, «Cambio password obbligatorio»: la tabella dava l'accensione all'admin
    «quando vuole forzare un cambio»; ora dice che nessun gesto lo accende, perché, e chi sceglie la password
    caso per caso (utente nuovo, password dimenticata, iscrizione da sé, primo amministratore);
  * `guide/architettura-multi-face-auth` §3 e `guide/sicurezza`, che prometteva il cambio «quando un
    amministratore lo chiede»;
  * `dbzero/config/manual/credenziali`, «Cosa azzera cosa»: il reset riuscito **spegne** l'obbligo (la cella
    diceva «a cura del cambio password»); `dbzero/script/manual/fn_imposta_deve_cambiare_password`, il perché;
  * `backend/core/manual/api_token_cambio_password`: diceva «lo accende l'invito operatore» e «al primo
    accesso», falsi (doc del BE indietro, corretta da qui in sola documentazione).

### 8.3 Presidi deboli: la riga chiusa col registro

* Il seed di `config.scope_policy`, riga `EF_WHITELIST`, dice «whitelist vuota = accesso globale», falso (si ritira col
  registro, Q-S-1).
