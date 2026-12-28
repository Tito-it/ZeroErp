# Brief DB — La richiesta all'amministratore

> **Destinatari:** team DB (`dev/db-tid`); poi il BE/FE, con le richieste di §6.
>
> **Tipo:** brief di cantiere. Il modello e le decisioni stanno nell'analisi
> [analisi-gestione-operativa-attivita](analisi-gestione-operativa-attivita.md) §10: qui c'è il lavoro.
>
> **Aperto il** 2026-12-27 · **Ultima revisione:** 2026-12-28

---

## ⏭️ Chi riparte — aggiornato al 2026-12-28

**Riparte: Tid**, col collaudo a video (giro 3). Il giro 2 (BE/FE) è scritto, provato e committato (§7.7).

**Il team DB qui non ha più niente da fare:** prosegue con gli eventi dell'operatore, nel
[brief dell'agenda](brief-db-agenda-operatore-e-avvisi.md) §9.4. Riapre questo brief solo se il collaudo trova un difetto del DB.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ | fase 0: i due difetti della coda, scritti e provati sullo scratch | §3 | — |
| 2 | ✅ | `20261227-17` e `-18` applicati, pgTAP verdi, doc dello schema `pratiche` rigenerata (Tid, 2026-12-27) | §3 | — |
| 3 | ✅ | le domande Q-RA-1 … Q-RA-4, decise come proposte (Tid, 2026-12-27) | §5 | — |
| 4 | ✅ | la rilettura critica e le domande Q-RA-5 … Q-RA-8, decise come proposte (Tid, 2026-12-27) | §7 | — |
| 5 | ✅ | giro 1: struttura, riservatezza, verbi, `bersaglio`, seed; `20261227-37` … `-59`, scritti e provati (2026-12-27) | §7.5, §7.6 | — |
| 6 | ✅ | `/verifica-db`, apply di `20261227-37` … `-59`, pgTAP verdi, doc rigenerata (Tid, 2026-12-27) | §7.5, §7.6 | — |
| 7 | ✅ | giro 2: censimento, endpoint, pulsante, pannello in home (2026-12-27) | §7.7 | — |
| 8 | Tid | giro 3: il collaudo a video, pratiche e richiesta insieme | §7.3 | 7 |
| 9 | Tid | l'archiviazione in `work-done/` | — | 8 |

⚠️ **Al collaudo (2026-12-28):** il pannello in home descritto in §7.7 è confluito nell'agenda, `AgendaPanel`
([brief](brief-db-agenda-operatore-e-avvisi.md) §8). I gesti sono gli stessi.

**Decisioni aperte di Tid:** nessuna (Q-RA-9 decisa il 2026-12-27, §7.6).
**Da committare:** niente del lavoro: il giro 2 è in `5cd947ae2`, integrato con la PR #604.

**Brief vicini verificati (2026-12-27):**

- [analisi-gestione-operativa-attivita](analisi-gestione-operativa-attivita.md): è l'analisi da cui nasce. Resta aperta per il
  resto dell'agenda (rinvii, assenze, viste del responsabile); questo brief ne costruisce il §10.
- [gestione-pratiche-come-procedere](gestione-pratiche-come-procedere.md): il documento del motore. I due difetti della fase 0
  erano suoi (§3); il collaudo a video (§2) e la scelta della direzione (§5.4) restano lì.
- [brief-be-pratiche-perimetro-emittente-lato-python](../work-done/2026/brief-be-pratiche-perimetro-emittente-lato-python.md): chiuso il
  2026-12-28. Tocca il parametro emittente delle liste di pratiche, lo stesso che la coda su più aziende cambia:
  le due cose vanno al BE insieme (§6).
- [crm-ticketing-pratiche](crm-ticketing-pratiche.md): le richieste dei clienti, con uno schema suo. Non copre quelle interne.
- `work-done/2026/brief-db-be-fe-messaggi-cross-azienda`: archiviato; da lì viene il rifiuto `E_MODIFICA_RISERVATA_AMMINISTRATORE`.
- `work-done/2026/brief-design-coda-lavoro-mie-attivita`: la coda per assegnazione, che qui si estende.

**Guide verificate (2026-12-27)**, da `scripts/guide_coinvolte.py` sugli oggetti di §2:

- `gestione-pratiche`: **guida indietro** per la fase 0, aggiornata nello stesso giro (la riattivazione non tocca il flusso
  sospeso da solo). Per le fasi 1 e 2 si rilegge all'inizio di ciascuna.
- `architettura-permessi-e-autorizzazioni` §6.5 e §7.1: **contraddetta** dalla coda su più aziende. È un cambio di modello già
  deciso (D-AO-5): la guida si aggiorna nel giro che lo costruisce.
- `sorgente-polimorfa`: **coerente**, perché l'oggetto della richiesta non passa da `pratiche_sorgenti` (D-AO-4).
- `gestione-pratiche-configurazione`: da leggere all'inizio della fase 2 (il tipo di pratica e il suo step).
- `risorse-umane-e-accessi`, `audit-e-tracciabilita`, `uso-di-obsoleto`: lette nelle righe che citano le pratiche, senza
  contrasti.
- Aggiunte dalla verifica del 2026-12-27, sugli oggetti del giro 1:
  - `storicizzazione-tabelle`: **guida indietro**, aggiornata (la seconda policy di lettura sulla storia delle pratiche);
  - `generazione-cliente`, `gestione-delle-istanze-utility`, `emittenti-fiscali`, `distinta-dei-kit`, `soggetti-e-ruoli-anagrafici`,
    `gestione-dei-pagamenti` e le note `_pdp-in-servizio`, `_cambio-di-natura`, `_identificativo-fiscale`, `_soggetto-acceso`,
    `_emittente-del-billing-account`: **coerenti**, perché nei loro guard cambia solo il bersaglio, non la regola.
- **Nomi che nessuna guida cita:** `pratiche.fn_coda_lavoro_operatore`, `pratiche.fn_prendi_in_carico_flusso`. Sono concetti
  del dominio: entrano nel «Vedi anche» di `gestione-pratiche` nel giro della fase 1.

---

## 0. Il piano da percorrere

> ⚠️ Le fasi 1, 2 e 3 qui sotto sono superate (Tid, 2026-12-27): il piano da spuntare è in §7.3.

**Fase 0 — i due difetti della coda**

- [x] la coda ordina la priorità per sequenza: `20261227-17`, pgTAP `test-coda-ordine-priorita-v1` (2026-12-27)
- [x] riattivare la pratica non riattiva il flusso sospeso da solo: `20261227-18`, pgTAP
  `test-sospensioni-riattiva-flusso-sospeso-da-solo-v1` (2026-12-27)
- [x] pagine `manual/` delle due funzioni e guida delle pratiche (2026-12-27)
- [x] apply, pgTAP verdi, doc auto-generata rigenerata (Tid, 2026-12-27)

**Fase 1 — le capacità del motore** (dopo il collaudo a video)

- [ ] censimento dei lettori, DB e applicativi, delle garanzie che cambiano (§4.3)
- [ ] il richiedente: colonna di `pratiche.pratiche`, e l'approvazione prezzo che ci passa
- [ ] la coda su più aziende
- [ ] la presa in carico per ruolo
- [ ] la lettura per tipo di pratica, anche su note e giornale
- [ ] l'accesso alle proprie richieste senza l'area `pratiche`

**Fase 2 — la richiesta**

- [ ] il tipo di pratica col suo step
- [ ] la tabella della richiesta: oggetto e modifica voluta
- [ ] il verbo che invia e il verbo che chiude, coi tre esiti
- [ ] il motivo ricalcolato per l'amministratore
- [ ] gli avvisi con «letto»

**Fase 3 — BE/FE** (§6)

- [ ] richieste consegnate al BE/FE

---

## 1. Che cosa si costruisce

Un operatore fermato da `E_MODIFICA_RISERVATA_AMMINISTRATORE` chiede all'amministratore dal punto in cui è stato fermato. La
richiesta è una pratica interna, arriva ai `SUPER_ADMIN` come lavoro a una data, e torna all'operatore con una risposta. Il
modello è nell'analisi, §10.2 … §10.4.

Le decisioni, tutte di Tid del 2026-12-27:

| # | Decisione |
| --- | --- |
| D-AO-1 | un pezzo comune per tutti i rifiuti che rimandano a un amministratore; si parte da `E_MODIFICA_RISERVATA_AMMINISTRATORE` |
| D-AO-2 | la ricevono tutti i `SUPER_ADMIN`; il primo che la prende in carico la toglie agli altri |
| D-AO-3 | scade il giorno stesso, salvo una data indicata dall'operatore |
| D-AO-4 | oggetto e modifica voluta in una tabella 1:1 con la pratica; il richiedente è una colonna della pratica; una richiesta aperta non impedisce di cancellare l'oggetto |
| D-AO-5 | l'amministratore vede le richieste di tutte le aziende, qualunque azienda abbia scelto; aprirne una porta sull'azienda di chi l'ha fatta |
| D-AO-6 | richiesta e risposta le leggono chi ha chiesto e i `SUPER_ADMIN`; la lettura ristretta si sceglie per tipo di pratica e la applica il DB |
| D-AO-7 | le richieste «a chi può decidere» convergono sulla pratica: approvazione prezzo, richiesta all'amministratore, approvazione del rinvio, proposta di riallocazione |

Per D-AO-7 ciò che la richiesta chiede al motore si costruisce come **capacità del motore** (fase 1), usabile dalle altre tre.

---

## 2. Che cosa esiste già

Letto sulla doc auto-generata e sul catalogo dello scratch il 2026-12-27.

| Oggetto | Che cosa garantisce oggi | pgTAP |
| --- | --- | --- |
| `pratiche.trgfn_pratiche_guard_contesto` | una pratica senza soggetto è ammessa (pratica interna) | — |
| `pratiche.fn_coda_lavoro_operatore` | la coda di un operatore per **una** azienda, su quattro livelli | `test-coda-lavoro-presa-carico`, `test-coda-esclude-pratiche-terminali`, `test-coda-ordine-priorita-v1` |
| `pratiche.fn_prendi_in_carico_flusso` | la presa in carico per competenza o per reparto; senza l'una e l'altro, libera | `test-assegnazione-flusso-eligibilita` |
| `pratiche.competenze_flussi` | lo step riservato a chi è elencato (skill-lock), dentro un reparto | `test-coda-lavoro-presa-carico` |
| policy di `pratiche.*` | una pratica e i suoi satelliti si leggono e si scrivono per azienda | `rls/test-rls-pratiche-satelliti` |
| `script.fn_motivo_fuori_perimetro` | il motivo completo al `SUPER_ADMIN` e ai processi, generico agli altri | — |
| approvazione prezzo (tipo `APPROVAZIONE_PREZZO`) | una richiesta dell'operatore che apre una pratica: senza step, con una coda sua nel backend, il richiedente in `meta` (`richiedente_auth_user_id`) | — |
| `pratiche.sospensioni`, note, giornale | stato, scadenza, note e storia di ogni pratica | `test-sospensioni-tempi` e altri |

Non esistono: una colonna per il richiedente, una coda su più aziende, una presa in carico per ruolo, una lettura più stretta
dell'azienda, una tabella di avvisi.

---

## 3. Fase 0 — i due difetti della coda (2026-12-27)

✅ Scritti, provati e **applicati** (Tid, 2026-12-27).

| ChangeSet | Che cosa cambia |
| --- | --- |
| `20261227-17-update-fn-coda-lavoro-operatore-priorita-per-sequenza` | dentro un livello la coda ordinava la priorità per nome del codice (URGENTE, NORMALE, BASSA, ALTA); ora per `config.priorita_pratiche.sequenza`. Cambia una riga dell'`ORDER BY`: firma e colonne invariate |
| `20261227-18-update-trgfn-sospensioni-riattiva-flusso-sospeso-da-solo` | alla riattivazione della pratica un flusso con una sospensione propria ancora aperta resta `SOSPESO`. Il montaggio del trigger non cambia |

**Il backend non cambia.** `list_coda_lavoro` conserva l'ordine della funzione (`WITH ORDINALITY`), e `riattiva_flusso` chiude
già la sospensione del flusso dopo averne cambiato lo stato.

**Le prove** (`scripts/prova_changeset.py`, scratch `zeroerp_ruoli`, transazione annullata):

- i due pgTAP nuovi sono rossi senza l'estratto (un'asserzione ciascuno, quella della regola) e verdi con l'estratto: 4 su 4
  e 9 su 9;
- andata e ritorno: dopo l'estratto argomenti, risultato, volatilità, `SECURITY`, costo, righe e privilegi delle due funzioni
  sono uguali al vivo; dopo il rollback corpo e `COMMENT` tornano identici al vivo;
- nessuna regressione nei test che attraversano le due funzioni: `test-coda-lavoro-presa-carico` (13), `test-coda-esclude-pratiche-terminali`
  (5), `test-assegnazione-flusso-eligibilita` (9), `test-sospensioni-tempi` (22), `test-sospensioni-anti-overlap-data-futura`
  (12), `test-giornale-tx-id-via-unica` (9), `rls/test-rls-pratiche-satelliti` (12).

La prova sullo scratch gira da proprietario. Dopo l'apply Tid ha lanciato i test: verdi (2026-12-27).

**Aggiornati con la fase 0:** `pratiche/manual/fn_coda_lavoro_operatore.md`, `pratiche/manual/trgfn_sospensioni_riattiva.md`,
la guida `gestione-pratiche` (esempio della sospensione di un flusso), `gestione-pratiche-come-procedere` §3 e l'analisi §5.3.
La doc auto-generata delle due funzioni è rigenerata dopo l'apply.

**`/verifica-db`** (2026-12-27): nessun difetto nei due corpi. Corretto il `COMMENT` del `-18`, che si contraddiceva su chi riattiva un
flusso sospeso da solo: lo stato lo cambia chi chiude la sua sospensione, non il trigger. Aggiornata la pagina
`pratiche/manual/sospensioni.md`, che non diceva la regola nuova. La guida `gestione-pratiche` e la mappa concentrica davano per
esistente la riattivazione automatica via pgAgent, che non c'è: corrette. Se costruirla resta da decidere
([come procedere](gestione-pratiche-come-procedere.md) §3).

---

## 4. Le fasi che aspettano

> ⚠️ Superata il 2026-12-27: i fatti corretti sono in §7.1, il piano in §7.3, ciò che è scritto in §7.5.

Il dettaglio di ogni voce si scrive all'inizio della sua fase, dopo aver riletto gli oggetti sul catalogo. Qui c'è il perimetro.

### 4.1 Fase 1 — le capacità del motore

| Capacità | Oggi | Che cosa serve |
| --- | --- | --- |
| Richiedente | `user_insert`, un testo; l'approvazione prezzo lo tiene in `meta` | una colonna di `pratiche.pratiche`; l'approvazione prezzo la scrive e smette di leggere `meta` (richiesta al BE, §6) |
| Coda su più aziende | la funzione filtra una sola azienda; in «tutti gli emittenti» è vuota | la coda di chi ha più aziende nel perimetro. In «tutti gli emittenti» non è un'eccezione al modello; lo è per l'amministratore con un'azienda scelta (D-AO-5) |
| Presa in carico per ruolo | per competenza o per reparto | lo step dichiara il tipo di profilo che può prenderlo, e la funzione lo chiede a `script.fn_is_super_admin` (Q-RA-1) |
| Lettura per tipo di pratica | policy per azienda | un tipo di pratica può dichiarare che la leggono solo il richiedente e i `SUPER_ADMIN`; vale per pratica, flussi, note, giornale, sospensioni, allegati |
| Accesso senza l'area `pratiche` | coda e presa in carico chiedono l'area | chi ha chiesto legge e segue le **proprie** richieste anche senza l'area |

### 4.2 Fase 2 — la richiesta

- **Il tipo di pratica** col suo step unico, come seed di catalogo.
- **La tabella della richiesta**, una riga per pratica: tipo e chiave dell'oggetto, operazione, modifica voluta. La modifica
  voluta porta i soli parametri che servono a ricalcolare il motivo (Q-RA-2).
- **Due verbi.** Chi invia: crea pratica, step e riga; una seconda richiesta uguale dello stesso operatore sullo stesso
  oggetto riporta a quella aperta. Chi chiude: solo un `SUPER_ADMIN`, con una risposta e uno dei tre esiti: eseguita,
  sbloccata (l'operatore riprova), rifiutata. La richiesta si chiude a mano: salvare la modifica non la chiude (Q-RA-2).
- **Il motivo ricalcolato**, letto dall'amministratore quando apre la richiesta e mai scritto nella pratica (analisi §10.4).
  Dei rifiuti che passano da `script.fn_motivo_fuori_perimetro`, undici, una `fn_check_*` ce l'hanno natura, identificativo
  fiscale, legame di distinta e l'emittente dei conti dell'istanza. Gli altri sette rifiutano e basta: per loro l'amministratore
  riprova la modifica e legge il rifiuto completo.
- **Gli avvisi con «letto»**: la risposta arriva all'operatore come avviso. La tabella serve agli eventi; le scadenze si
  calcolano alla lettura.

### 4.3 Le garanzie che cambiano

Da censire all'inizio della fase 1, sui lettori DB e, in sola lettura, su quelli applicativi.

| Garanzia di oggi | Che cosa cambia | Chi ci conta (da censire) |
| --- | --- | --- |
| «la coda mostra solo l'azienda passata» | con più aziende nel perimetro ne mostra più di una | il repository della coda, il pannello «Le mie attività», i test Django della coda |
| «una pratica dell'azienda la legge chi vede l'azienda» | un tipo di pratica può restringerla a richiedente e `SUPER_ADMIN` | liste e contatori di pratiche, dashboard, giornale, ricerca |
| «un flusso senza reparto né competenze lo prende chiunque» | uno step può essere riservato a un profilo | la presa in carico dal pannello, l'elenco dei flussi prendibili |

---

## 5. Le decisioni Q-RA-1 … Q-RA-4 (Tid, 2026-12-27)

Tid ha accettato le quattro proposte così come sono scritte.

| # | Domanda | Decisione |
| --- | --- | --- |
| Q-RA-1 | La presa in carico per ruolo: regola nuova o configurazione esistente? | **Regola nuova, derivata dal profilo**: lo step dichiara il tipo di profilo che può prenderlo, e la funzione lo chiede a `script.fn_is_super_admin`. L'alternativa è lo skill-lock che c'è già (`competenze_flussi`): non richiede codice, ma chiede un reparto e ripete a mano l'elenco degli amministratori, che così sta in due posti |
| Q-RA-2 | La chiusura automatica al salvataggio entra nel primo giro? | **No.** Per chiudere col salvataggio serve un verbo, e c'è solo per la distinta: natura e identificativo fiscale passano da un `UPDATE` diretto. Tre esiti a mano: eseguita, sbloccata (l'operatore riprova), rifiutata |
| Q-RA-3 | Con questo brief la direzione del cantiere pratiche è l'ampiezza? | **Sì**: la richiesta è il secondo consumatore fuori dalle vendite ([come procedere](gestione-pratiche-come-procedere.md) §5.4). Offerta, contratto e ordine restano dopo |
| Q-RA-4 | Il segnale «questo codice rimanda a un amministratore» in `config.codici_errore` si costruisce ora? | **No**: nel primo giro il codice è uno solo. Serve quando D-AO-1 si allarga ai permessi mancanti, e si decide lì (debito dichiarato, non un lavoro di questo brief) |

---

## 6. Consegna al BE/FE (2026-12-27; il DB è applicato)

**Prima di cominciare, il censimento:** i lettori delle pratiche che contano su «chi vede l'azienda vede tutte le sue pratiche» e
su «chi vede una pratica la può modificare» (§7.3, garanzie). Punti già noti, da cui partire e non a cui fermarsi:
`apps/pratiche/db/pratiche_repository.py` (liste, contatori, giornale), `cerca_pratiche`, la dashboard e il pannello «Le mie
attività». Una scrittura diretta di chi ha chiesto su una sua pratica riservata tocca **zero righe, senza errore**.

| Che cosa | Contratto DB |
| --- | --- |
| Invia | `pratiche.fn_invia_richiesta_amministratore(p_target_tipo, p_target_chiave, p_codice_rifiuto, p_campo, p_modifica_voluta, p_nota, p_data_scadenza)` → `pratica_id`, `gia_aperta`. Gli ultimi quattro sono facoltativi: si passano per nome |
| Chiudi | `pratiche.fn_chiudi_richiesta_amministratore(p_pratica_id, p_esito, p_risposta)`; esito `ESEGUITA`, `SBLOCCATA` o `RIFIUTATA` |
| Ritira | `pratiche.fn_ritira_richiesta_amministratore(p_pratica_id)` |
| Segna letta | `pratiche.fn_segna_letta_risposta_amministratore(p_pratica_id)` → quando |
| Le mie richieste | `pratiche.vw_richieste_amministratore` **filtrata** su `richiedente_auth_user_id`: a un `SUPER_ADMIN` la vista mostra anche quelle degli altri |
| Tutte le aziende | `pratiche.fn_richieste_amministratore_di_tutte_le_aziende(p_anche_chiuse)`, stesse colonne della vista. Rende le aperte e, dopo, le sospese (`aperta` falso, `stato_pratica` `SOSPESA`), che aspettano ancora: per chiuderne una si riattiva prima la pratica |
| Presa in carico | `pratiche.fn_prendi_in_carico_flusso`, invariata, col `flusso_id` della vista |

- **Endpoint.** Quelli dell'operatore (invia, ritira, segna letta, le mie) non chiedono l'area `pratiche`. Il permesso lo applica
  il database: il backend non lo ripete.
- **Codici nuovi**, da rigenerare in `error_policies_generated.py` e nel ripiego dei messaggi: `E_FLUSSI_PROFILO_RICHIESTO`,
  `E_RICHIESTA_AMMINISTRATORE_NON_APERTA`, `E_RICHIESTA_AMMINISTRATORE_IN_LAVORAZIONE`,
  `E_RICHIESTA_AMMINISTRATORE_SENZA_RISPOSTA`.
- **Il pulsante** nel toast comune: si accende con `E_MODIFICA_RISERVATA_AMMINISTRATORE` **e** un bersaglio in `error.targets`. Il
  primo bersaglio dà tipo e chiave; il campo viene da `error.fields`. ⚠️ Senza bersaglio niente pulsante: succede sulla sola
  conversione generale fra unità di misura, che non ha un articolo.
- **Bersagli nuovi**: `PSP` e `ISTANZA_UTILITY`. Chiavi i18n `config.tipi_entita.psp` e `config.tipi_entita.istanza_utility` (it, en):
  ⚠️ finché mancano, `scripts/check_i18n_keys.py` è rosso, nel pre-commit e nella CI del frontend. Servono anche
  le destinazioni in `frontend/src/core/bersagli.js`. Anche i rifiuti ordinari di questi guard ora portano il bersaglio: nel
  drawer dell'oggetto stesso il gesto «Apri» è superfluo, da valutare a video.
- **Il pannello in home.** Per l'operatore: aperte, ritirabili, risposte da leggere (`aperta`, `ritirabile`, `risposta_da_leggere`).
  Per l'amministratore: la lettura di tutte le aziende; aprirne una passa a `emittente_fiscale_id` della riga.
- **La chiusura** avvisa che la risposta la leggerà l'operatore, e non deve nominare altre aziende.
- **L'editor dei workflow** non conosce le due opzioni nuove (`tipi_prestazione.riservata`, `template_flussi.profilo_richiesto`): i campi
  dello step sono un elenco chiuso, `STEP_CORE_FIELDS` in `apps/pratiche/db/definizioni_repository.py`. La copia di un'edizione le
  conserva lo stesso; se l'editor le debba mostrare si decide nel giro 2.
- **L'approvazione prezzo** toglie `richiedente_auth_user_id` dal `meta`: lo scrive il database in `pratiche.pratiche`.
- **Doc backend**: gli endpoint nuovi, e la parte applicativa di `architettura-permessi-e-autorizzazioni`.

---

## 7. La rilettura critica (2026-12-27)

Letta sul catalogo dello scratch e, in sola lettura, sul backend e sul frontend. Il modello regge; il lavoro cambia forma.

### 7.1 I fatti che correggono il brief

| # | Classe | Il brief dice | Che cosa risulta |
| --- | --- | --- | --- |
| 1 | A | chiude solo un `SUPER_ADMIN`, col verbo (§4.2) | non basta: l'app può scrivere su `pratiche.pratiche` e `pratiche.flussi`, e chi ha chiesto vede la sua richiesta. Senza una regola di scrittura può chiudersela da sé (provato, §7.4). Lettura e scrittura vogliono due regole |
| 2 | A | la lettura ristretta copre pratica, flussi, note, giornale, sospensioni, allegati (§4.1) | mancano `calcoli_tempo`, `pratiche_sorgenti` e le sei tabelle di `storico`, che l'app può leggere: `pratiche`, `flussi`, `sospensioni`, `note_pratiche`, `note_flussi`, `pratiche_sorgenti` |
| 3 | B | un pulsante comune accanto al rifiuto (§6) | il rifiuto non dice su quale oggetto è avvenuto: il `bersaglio` c'è solo nei guard della distinta e delle unità di misura. Il canale esiste (`bersaglio`, `error.targets`): va riempito negli altri |
| 4 | C | la coda su più aziende è una capacità del motore (§4.1) | un operatore ha al massimo un'azienda (`uq_user_emittenti_fiscali_auth_user`): più aziende le ha solo il `SUPER_ADMIN`. Basta una lettura riservata a lui; `fn_coda_lavoro_operatore` non si tocca e la prima garanzia di §4.3 resta |
| 5 | C | l'approvazione prezzo smette di leggere il richiedente da `meta` (§4.1, §6) | nessuno lo legge: il backend lo scrive e basta. Se la colonna la riempie il DB dall'utente di sessione, al BE resta solo da togliere la chiave |
| 6 | C | l'accesso senza l'area `pratiche` è una capacità del motore (§4.1) | l'area la controlla il backend, non le policy: è una scelta dei nuovi endpoint |
| 7 | C | il tipo dell'oggetto è da definire (§4.2) | il vocabolario c'è: `config.tipi_entita`, lo stesso del `bersaglio`. Ha già soggetto e articolo; mancano PSP e istanza |
| 8 | C | la risposta e i tre esiti (§4.2) | hanno già una sede: `flussi.note_esito`, e gli esiti di ramo di `config.esiti_flussi_pratiche` su uno step `DOMINIO`, che rifiuta i verdetti generici. Lo step con `chiude_pratica` chiude la pratica da sé |

Chiuso anche il dubbio dell'analisi §10.10: una veste `OPERATORE` di una persona, e quindi ogni `SUPER_ADMIN`, vuole il ruolo
`RIS_UMANA` (`anagrafiche.trgfn_identita_digitali_guard_coerenza`).

### 7.2 Le decisioni Q-RA-5 … Q-RA-8 (Tid, 2026-12-27)

Accettate come proposte.

| # | Domanda | Decisione |
| --- | --- | --- |
| Q-RA-5 | Il giro DB aspetta il collaudo a video delle pratiche? | **No**: un collaudo solo, alla fine, sulle pratiche e sulla richiesta. Il rischio: un difetto del motore trovato dopo può far rifare la presa in carico, la sola funzione del motore che il giro modifica |
| Q-RA-6 | Il motivo ricalcolato entra nel primo giro? | **No.** Coprirebbe quattro rifiuti su undici. L'amministratore apre l'oggetto, riprova e legge il motivo completo, per tutti e undici. La modifica voluta resta registrata |
| Q-RA-7 | Una tabella di avvisi? | **No, per ora**: basta «risposta letta il» sulla richiesta. È l'unico evento di questo blocco; la tabella nasce col secondo (riassegnazione) |
| Q-RA-8 | Chi ha chiesto può ritirare la richiesta? | **Sì**, finché lo step è da eseguire. Il brief non lo prevedeva: una richiesta superata resterebbe fra le scadute |

Una conseguenza, senza domanda: chiude **qualunque** `SUPER_ADMIN`, non solo chi l'ha presa in carico. Così l'assenza di chi l'ha
presa non la blocca, e non serve un verbo per rilasciarla.

### 7.3 Il piano: un giro DB, un giro BE/FE, un collaudo

I numeri partono da `20261227-37`, il primo libero (Tid, 2026-12-27).

#### Giro 1 — DB, un solo apply

✅ Scritto, provato e **applicato** il 2026-12-27, `20261227-37` … `-59`. Che cosa è cambiato rispetto a
questo piano, e le prove, in §7.5.

I passi sono nell'ordine di scrittura. Ognuno si prova sullo scratch prima di passare al successivo.

**Passo 1 — la struttura** (`00_schema`, `90_end`)

- [x] `pratiche.tipi_prestazione.riservata`, booleano, di base falso: è qui che si sceglie la lettura ristretta (D-AO-6)
- [x] `pratiche.pratiche.riservata` e `richiedente_auth_user_id`. La FK verso `django.auth_user` va in `90_end`, con `MARK_RAN`
- [x] `pratiche.template_flussi.profilo_richiesto`, di tipo `config.tipo_profilo_accesso`; un `CHECK` ammette il solo
      `SUPER_ADMIN` (Q-RA-1). Vuoto: vale la regola di oggi
- [x] `pratiche.richieste_amministratore`, 1:1 con la pratica: tipo dell'oggetto (FK a `config.tipi_entita`) e sua chiave come
      testo, senza FK all'oggetto (D-AO-4); codice del rifiuto, campo, modifica voluta, nota, risposta letta il

**Passo 2 — la nascita e la copia** (`20_code`)

- [x] un trigger alla nascita della pratica copia `riservata` dal tipo e scrive il richiedente dall'utente di sessione; dopo, le
      due colonne sono ferme. Vale per ogni pratica: l'approvazione prezzo prende il richiedente senza cambiare il BE
- [x] `pratiche.fn_copia_definizione` copia anche `profilo_richiesto`: elenca le colonne una per una, e senza la modifica il fork
      di un'azienda perderebbe la riserva in silenzio

**Passo 3 — la riservatezza** (`00_schema`, dopo la funzione di scope)

- [x] la funzione di scope in `script`, col suo costo dichiarato
- [x] `pratiche.pratiche`: legge chi ha chiesto o un `SUPER_ADMIN`; modifica solo un `SUPER_ADMIN`; una pratica riservata non si
      cancella
- [x] i nove satelliti: si vede ciò che appartiene a una pratica che si vede; i flussi li modifica solo un `SUPER_ADMIN`
- [x] `pratiche.richieste_amministratore`: la stessa regola di lettura, scrittura dai soli verbi
- [x] le sei tabelle di `storico`: qui la chiave della pratica sta nello `snapshot`, non in una colonna. ⚠️ La regola nasconde solo
      ciò che è riservato: chiedere «la pratica esiste e la vedo» farebbe sparire la storia delle pratiche normali cancellate

**Passo 4 — i verbi e le letture** (`20_code`)

- [x] `pratiche.fn_prendi_in_carico_flusso`: con un profilo richiesto, passa solo un `SUPER_ADMIN` che prende per sé; gli altri rami
      non cambiano
- [x] **invia**: crea pratica, step e riga nella stessa transazione, con scadenza oggi se non indicata (D-AO-3). La stessa richiesta,
      dello stesso operatore sullo stesso oggetto e con lo stesso rifiuto, riporta a quella aperta, anche con due invii insieme
- [x] **chiudi**: qualunque `SUPER_ADMIN`, con risposta obbligatoria e uno dei tre esiti; porta lo step a `IN_CORSO` e poi a
      `COMPLETATO`, e la pratica si chiude da sé
- [x] **ritira**: solo chi ha chiesto, finché lo step è da eseguire; step e pratica diventano annullati
- [x] **segna letta**: solo chi ha chiesto, a richiesta chiusa
- [x] la lettura dell'amministratore, su tutte le aziende e con il nome di ognuna, in ordine di scadenza (D-AO-5); chi non è
      `SUPER_ADMIN` è rifiutato. Presa in carico e chiusura restano dentro l'azienda aperta
- [x] la lettura delle proprie richieste, con stato, esito, risposta e «letta il»

**Passo 5 — il `bersaglio` nei rifiuti** (`20_code`)

- [x] sul soggetto: cambio di natura, identificativo fiscale, spegnimento (quest'ultimo dopo l'apply di `20261227-28`)
- [x] sul PSP: `anagrafiche.trgfn_psp_guard_enti_incasso_attivi`
- [x] sull'istanza: conto dell'azienda, conto già presente, istanza fittizia, punto di prelievo col cliente, punto occupato
- [x] distinta e unità di misura lo nominano già: si controlla che ci sia anche nel ramo del motivo generico, e che la conversione
      generale, senza articolo, abbia una risposta (oggi non porta oggetto)
- [x] il `bersaglio` nomina **solo** l'oggetto che l'operatore sta modificando, mai quello dell'altra azienda (analisi §10.4)

**Passo 6 — i seed e i registri** (`80_data`, dal CSV)

- [x] il tipo `RICHIESTA_AMMINISTRATORE`, riservato; la definizione la crea già il trigger del tipo
- [x] lo step unico: obbligatorio, chiude la pratica, esito `DOMINIO`, profilo richiesto `SUPER_ADMIN`
- [x] tre esiti di ramo: `ESEGUITA`, `SBLOCCATA`, `RIFIUTATA`
- [x] `config.tipi_entita`: PSP e istanza; codici e messaggi di errore dei verbi
- [x] i registri di `dbops` per la tabella nuova: `storico_scope_policy`, `fk_index_policy`, e quelli che i presidi chiedono.
      ⚠️ Prima si guarda se il cantiere del fornitore ha ancora modifiche aperte sugli stessi CSV

**Passo 7 — prove, doc, consegna**

- [x] pgTAP nuovi: riservatezza (dal prototipo di §7.4, più `storico`), i quattro verbi, le due letture, la presa in carico per
      profilo, il `bersaglio` su ogni guard, il fork che conserva la riserva
- [x] pgTAP da adeguare: i due di §7.4
- [x] pagine `manual/` degli oggetti nuovi e cambiati
- [x] guide: `gestione-pratiche` (richiedente, riservatezza, profilo, «Vedi anche» con la coda e la presa in carico),
      `gestione-pratiche-configurazione` (le due opzioni nuove), permessi §6.5 e §7.1 (D-AO-5, la seconda eccezione)
- [x] §6 riscritto con firme, codici e file: è la consegna al BE/FE
- [x] `/verifica-db` in una sessione nuova (2026-12-27, §7.6)
- [x] apply, pgTAP verdi e doc rigenerata (Tid, 2026-12-27)

**Garanzie che cambiano nel giro 1** (censimento DB prima del passo 3; quello applicativo apre il giro 2):

| Garanzia di oggi | Che cosa cambia |
| --- | --- |
| chi vede l'azienda vede tutte le sue pratiche | non quelle riservate: liste, contatori, dashboard, giornale |
| chi vede una pratica può modificarla | non chi ha chiesto: la scrittura diretta tocca zero righe, senza errore |
| un flusso senza reparto né competenze lo prende chiunque | non se lo step chiede un profilo |

#### Giro 2 — BE/FE, un solo giro

- [x] il censimento dei lettori, qui sopra: se chiede qualcosa al DB, torna tutto insieme prima di cominciare
- [x] gli endpoint dei quattro verbi e delle due letture; quelli dell'operatore non chiedono l'area `pratiche`
- [x] il pulsante «Chiedi all'amministratore» nel toast comune, acceso da `E_MODIFICA_RISERVATA_AMMINISTRATORE` con un `bersaglio`;
      apre un dialogo con nota e scadenza
- [x] in `frontend/src/core/bersagli.js` le destinazioni di PSP e istanza, che oggi mancano: servono all'amministratore per aprire
      l'oggetto
- [x] il pannello in home: per l'operatore le sue richieste e le risposte non lette; per l'amministratore quelle da chiudere, col
      passaggio all'azienda della richiesta all'apertura
- [x] la chiusura coi tre esiti, e l'avviso che la risposta la leggerà l'operatore e non deve nominare altre aziende
- [x] via la chiave `richiedente_auth_user_id` dal `meta` dell'approvazione prezzo

Il brief del perimetro emittente lato Python non è più legato a questo: la coda che condivide quel parametro non cambia.

#### Giro 3 — il collaudo a video (Tid)

- [ ] le pratiche ([come procedere](gestione-pratiche-come-procedere.md) §2) e la richiesta, insieme
- [ ] poi la suite intera, una volta, e il brief in `work-done/`

#### Che cosa resta fuori, per decisione

Il motivo ricalcolato (Q-RA-6), la tabella degli avvisi (Q-RA-7), la chiusura al salvataggio (Q-RA-2), i permessi mancanti
(Q-RA-4), il passaggio delle altre tre richieste di D-AO-7 alle capacità nuove.

### 7.4 La prova delle policy (2026-12-27)

Prototipo con `scripts/prova_changeset.py`, scratch `zeroerp_ruoli`, transazione annullata, `FORCE ROW LEVEL SECURITY`: nove
asserzioni su nove. Chi ha chiesto crea la pratica e lo step e legge il giornale, ma non modifica né l'una né l'altro; un collega
della stessa azienda non vede pratica, flussi e giornale; il `SUPER_ADMIN` vede e modifica, e con un'altra azienda scelta non la
vede (per questo la sua lettura è a parte).

- **Vicolo cieco:** una policy sola `FOR ALL` sui flussi, «vedo la pratica quindi scrivo», lascia a chi ha chiesto la chiusura.
- **Due pgTAP da adeguare:** `rls/test-rls-pratiche-satelliti` (il test 3 pretende la rotta dell'emittente su ogni policy) e
  `script/test-policy-funzioni-cost-v1` (la funzione di scope nuova dichiara il suo costo). Altri sei, provati, restano verdi.
- **Non provate:** le policy sulle tabelle di `storico`.

### 7.5 Il giro 1: che cosa è scritto e come è provato (2026-12-27)

| ChangeSet | Che cosa fa |
| --- | --- |
| `-37`, `-38` | colonne su tipo, pratica e step; `pratiche.richieste_amministratore` |
| `-39`, `-40` | le due funzioni di scope; le policy su pratica, nove satelliti e richiesta |
| `-41`, `-42` | richiedente e riservatezza alla nascita; il guard del profilo richiesto |
| `-43` | la copia di un'edizione porta il profilo richiesto |
| `-44` … `-48` | la vista, la lettura di tutte le aziende, i quattro verbi |
| `-49` … `-53` | il bersaglio nei guard di soggetto, PSP, istanza, punto occupato, distinta |
| `-54` | la funzione che arma lo storico |
| `-59` | la coda di lavoro non propone uno step che chi guarda non può prendere (§7.6) |
| `-55` … `-57` (`90_end`) | la chiave verso `django.auth_user`; postura e storico; lucchetti |
| `-58` (`90_end/ci_apply`) | lo storico, dopo le automazioni |

Più i CSV di §7.3, tre mirror con la colonna nuova, e la postura nelle altre due sedi (il loop dei grant e
`scripts/sql/provision_zeroerp.sql`).

**Che cosa è cambiato rispetto al piano:**

- `pratiche.fn_prendi_in_carico_flusso` **non si tocca**. Il profilo richiesto lo controlla un guard sull'assegnatario: nel solo
  verbo sarebbe rimasta aperta l'assegnazione fatta da un altro.
- `pratiche.richieste_amministratore` non ha una copia nello storico: quella è solo delle tabelle registrate, e qui cambia una
  volta sola «letta il».
- Una pratica riservata **e i suoi flussi** non si cancellano, nemmeno dal `SUPER_ADMIN`: è ciò che tiene riservata la loro storia.
- Le colonne dell'oggetto si chiamano `target_tipo` e `target_chiave`: è il nome che il presidio della grammatica chiede.
- `anagrafiche.fn_guard_pdp_libero_nel_periodo` prende l'istanza in coda, facoltativa: cambia firma.

**Le prove** (scratch, da proprietario, transazione annullata; i CSV simulati con le righe generate dai file):

- tre pgTAP nuovi verdi: `pratiche/test-richiesta-amministratore-riservatezza-v1` (29), `…-verbi-v1` (39),
  `script/test-rifiuto-amministratore-bersaglio-v1` (4, l'insieme dei guard è derivato dal catalogo);
- andata e ritorno di `-37` … `-54`: funzioni, privilegi, `COMMENT`, policy, colonne e trigger tornano identici;
- circa 150 pgTAP esistenti, nessun rosso nuovo; adeguati i due di §7.4;
- i guardrail statici, tutti verdi.

**Non provato sullo scratch** (dopo l'apply Tid ha lanciato i pgTAP su dbdev, verdi, 2026-12-27; il database costruito da zero lo
prova la CI):

- ⚠️ come applicazione: lo scratch gira da proprietario. Lo dicono i pgTAP dopo l'apply;
- i caricatori dei CSV (la colonna `profilo_richiesto` è un enum: il precedente è `config.profili_accesso.tipo`) e il
  database costruito da zero;
- `pratiche/test-workflow-definizioni-fase0`: comincia fuori dalla transazione, e lo strumento di prova lo rifiuta.

**All'apply:** dopo il migrate, `make db-ci-apply`: la tabella nuova riceve i trigger di audit e `tx_id` dalle automazioni.

### 7.6 La verifica del giro 1 (`/verifica-db`, 2026-12-27)

Corretti nei file non applicati. I primi tre erano rossi in un controesempio prima della correzione.

| Classe | ChangeSet | Difetto | Correzione |
| --- | --- | --- | --- |
| B | `-42`, `-46` | se chi ha in carico la richiesta smette di essere `SUPER_ADMIN`, nessuno la chiudeva più: la chiusura riscriveva l'assegnatario e il guard lo rifiutava | il guard giudica solo l'assegnazione che cambia; il verbo non riscrive un assegnatario che c'è |
| A | `-42` | un flusso in carico a un operatore passava a uno step riservato cambiando `template_flusso_id`, che il trigger non guardava | la colonna è nell'`UPDATE OF` |
| B | `-44` | una richiesta sospesa spariva dalla lettura dell'amministratore, mentre l'invio la dava per «già aperta» | restano fuori solo gli stati terminali, la regola della coda di lavoro |
| B | `-44` | la vista chiamava una funzione `SECURITY DEFINER` sopra una tabella protetta: rosso in `rls/test-rls-viste-security-invoker` | il nome del richiedente lo legge la vista |
| C | `fk_index_policy.csv` | la riga nominava vincolo e colonna della prima stesura (`tipo_entita`) | `fk_richieste_amministratore_target_tipo`, `target_tipo` |
| C | pgTAP dei verbi | la copia del profilo era provata cercando nel testo della funzione | il test fa il fork e legge lo step |

**Le prove:** i due pgTAP della richiesta verdi, 29 e 39, e quello del bersaglio, 4; 288 pgTAP vicini, con le automazioni simulate:
un solo rosso nuovo, quello della vista, poi corretto e riprovato; andata e ritorno di `-37` … `-54` identici al vivo su funzioni, policy,
colonne e trigger; i guardrail della CI verdi. Restano i limiti di «Non provato» in §7.5.

**Q-RA-9, decisa (Tid, 2026-12-27): la coda di lavoro propone solo ciò che chi guarda può prendere.** Su un tipo di pratica non
riservato con uno step riservato, `pratiche.fn_coda_lavoro_operatore` lo proponeva a chi aveva la competenza, il reparto o la pratica, e
la presa in carico lo rifiutava con `E_FLUSSI_PROFILO_RICHIESTO`. Scritto in `20261227-59`:

- la regola è in `pratiche.fn_check_profilo_richiesto`, che nasce nella `-42`: la leggono il guard e la coda;
- uno step già assegnato resta nella coda di chi ce l'ha, anche se perde il profilo;
- firma, colonne e ordine della coda non cambiano: **al BE/FE non si chiede niente**.

Supera il punto 4 di §7.1, «`fn_coda_lavoro_operatore` non si tocca», che valeva per la coda su più aziende.
Prove: `pratiche/test-coda-profilo-richiesto-v1` (5), rosso senza la `-59`; verdi gli altri tre pgTAP della coda e quello
dell'eleggibilità; andata e ritorno di `-37` … `-54` e `-59` identici al vivo.

### 7.7 Il giro 2: che cosa è scritto e come è provato (2026-12-27)

**Il censimento.** Nessuna richiesta torna al DB.

| Lettore | Esito |
| --- | --- |
| `PraticheRepository.update_pratica` (modifica e assegnazione della pratica) | **adeguato**: non guardava le righe toccate, e chi ha chiesto riceveva un 200 senza che fosse cambiato niente. Ora è `E_PRATICA_NOT_FOUND` |
| cambio di stato di pratica e flussi, assegnazione del flusso, sospensioni, note, allegati | non dipendono: zero righe era già un «non trovato» |
| completamento manuale dello step | non dipende: l'esito è `DOMINIO`, e `require_completamento_operatore_ammesso` lo rifiuta |
| liste, conteggi, giornale, dashboard, strumenti dell'assistente AI | non dipendono: filtra la RLS, e vedere meno righe è il risultato voluto |

**Che cosa c'è.**

- **Backend**: `api/views_richieste_amministratore.py`, il suo service e il suo repository. Contratto in
  `docs/it/backend/pratiche/manual/api_richieste_amministratore.md`.
- **Frontend**, in `src/core`: il pulsante nel toast comune (`richiestaAmministratore.js`), i due dialog, il pannello in home
  (`RichiesteAmministratorePanel`), le destinazioni di `PSP` e `ISTANZA_UTILITY`. Il cambio di azienda con la conferma è ora un
  building block, `useCambioEmittente`, usato anche dalla combo in alto.
- Via `richiedente_auth_user_id` dal `meta` dell'approvazione prezzo, e il parametro `auth_user_id` che serviva solo a quello.

**Le scelte (Tid, 2026-12-27).**

- «Apri» su un'istanza porta alla scheda del suo soggetto: l'istanza non ha una schermata sua.
- La **modifica voluta** resta vuota: chi chiede la scrive nella nota. L'endpoint non accetta la chiave.
- L'editor dei workflow non mostra `riservata` e `profilo_richiesto`: la copia di un'edizione le conserva.

**Da sapere al collaudo.**

- Passare all'azienda di una richiesta ricarica l'applicazione, che riparte dalla home: la richiesta è lì, coi gesti accesi.
- Il pannello non è una lista a catalogo: ha «Mostra altre», fino a 200 righe, senza ricerca né export. Farne una lista chiede
  una riga in `ui.liste_def` al team DB.
- Una richiesta la cui pratica viene annullata da un amministratore, invece che chiusa con una risposta, esce dall'elenco di chi
  l'ha mandata senza un avviso.

**Le prove.** Sul DB vero, in transazione annullata: il giro intero, il ritiro, i rifiuti col campo, la lettura di tutte le
aziende, la scrittura negata a chi ha chiesto, e un rifiuto vero (la partita IVA del soggetto di un'altra azienda) che arriva al
client col bersaglio e diventa una richiesta. Più i test degli endpoint, dei dialog, del pannello e del pulsante. **Non provato:**
niente è stato visto a video.

### 7.8 La verifica del giro 2 (`/verifica`, 2026-12-27)

| Classe | Dove | Difetto | Correzione |
| --- | --- | --- | --- |
| B | `RichiesteAmministratorePanel` | dopo una risposta rifiutata («non è aperta: ricaricare l'elenco») l'elenco restava vecchio, e il pannello non ha un modo per ricaricarlo | si rilegge alla chiusura del dialog, qualunque sia l'esito; via l'evento `chiusa`, che non serve più |
| C | `RichiesteAmministratorePanel` | una pratica senza scadenza (la colonna è nullable) mostrava «Entro il» senza data | la riga non compare |
| C | `api_richieste_amministratore` | chi non è `SUPER_ADMIN` riceve `E_ACCESSO_RISERVATO_ADMIN`, non `E_PERMESSO_NEGATO`; la colonna `ordinality` non era detta | pagina corretta |
| C | `api_pratica_assegnazione`, `api_pratica_detail`, `api_flusso_assegnazione` | mancavano il `404` di chi legge la pratica e non la modifica, e il `403` `E_FLUSSI_PROFILO_RICHIESTO` | pagine aggiornate |

I due difetti del pannello hanno un test, rosso col codice di prima. **Guide verificate:** `gestione-pratiche` e
`architettura-permessi-e-autorizzazioni` §6.5, aggiornate dal giro 2, **coerenti** col codice; `audit-e-tracciabilita`,
`risorse-umane-e-accessi` e `uso-di-obsoleto` non descrivono la richiesta. Le rotte e i corpi della pagina API corrispondono allo
schema OpenAPI generato.
