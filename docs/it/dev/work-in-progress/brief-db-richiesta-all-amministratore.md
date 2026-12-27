# Brief DB — La richiesta all'amministratore

> **Destinatari:** team DB (`dev/db-tid`); poi il BE/FE, con le richieste di §6.
>
> **Tipo:** brief di cantiere. Il modello e le decisioni stanno nell'analisi
> [analisi-gestione-operativa-attivita](analisi-gestione-operativa-attivita.md) §10: qui c'è il lavoro.
>
> **Aperto il** 2026-12-27 · **Ultima revisione:** 2026-12-27

---

## ⏭️ Chi riparte — aggiornato al 2026-12-27

**Riparte: Tid**, col via al giro 1 (DB). Il piano è in §7.3, le decisioni sono prese; lo sviluppo non è iniziato.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ | fase 0: i due difetti della coda, scritti e provati sullo scratch | §3 | — |
| 2 | ✅ | `20261227-17` e `-18` applicati, pgTAP verdi, doc dello schema `pratiche` rigenerata (Tid, 2026-12-27) | §3 | — |
| 3 | ✅ | le domande Q-RA-1 … Q-RA-4, decise come proposte (Tid, 2026-12-27) | §5 | — |
| 4 | ✅ | la rilettura critica e le domande Q-RA-5 … Q-RA-8, decise come proposte (Tid, 2026-12-27) | §7 | — |
| 5 | DB | giro 1: struttura, riservatezza, verbi, `bersaglio`, seed | §7.3 | il via di Tid |
| 6 | Tid | `/verifica-db` in una sessione nuova, apply, pgTAP, doc rigenerata | §7.3 | 5 |
| 7 | BE/FE | giro 2: endpoint, pulsante, pannello in home | §7.3 | 6 |
| 8 | Tid | giro 3: il collaudo a video, pratiche e richiesta insieme | §7.3 | 7 |
| 9 | Tid | l'archiviazione in `work-done/` | — | 8 |

**Decisioni aperte di Tid:** nessuna. Manca il via.
**Da committare:** questa revisione del brief, e i rimandi nella roadmap, in `gestione-pratiche-come-procedere`, nell'analisi e in
`.codex/PROJECT_CONTEXT.md`.

**Brief vicini verificati (2026-12-27):**

- [analisi-gestione-operativa-attivita](analisi-gestione-operativa-attivita.md): è l'analisi da cui nasce. Resta aperta per il
  resto dell'agenda (rinvii, assenze, viste del responsabile); questo brief ne costruisce il §10.
- [gestione-pratiche-come-procedere](gestione-pratiche-come-procedere.md): il documento del motore. I due difetti della fase 0
  erano suoi (§3); il collaudo a video (§2) e la scelta della direzione (§5.4) restano lì.
- [brief-be-pratiche-perimetro-emittente-lato-python](brief-be-pratiche-perimetro-emittente-lato-python.md): differito alla
  riapertura del cantiere. Tocca il parametro emittente delle liste di pratiche, lo stesso che la coda su più aziende cambia:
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

> ⚠️ Superata il 2026-12-27: i fatti corretti sono in §7.1, il piano in §7.3.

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

## 6. Richieste al BE/FE (da consegnare dopo la fase 2)

> ⚠️ Superata il 2026-12-27 dal giro 2 di §7.3. Si riscrive, con firme e file, alla fine del giro 1.

L'elenco è provvisorio: ogni voce prende file e righe quando il lato DB è scritto.

- **Il pulsante «Chiedi all'amministratore»** accanto al rifiuto `E_MODIFICA_RISERVATA_AMMINISTRATORE`: un pezzo comune, non
  uno per schermata.
- **La coda dell'amministratore**, su tutte le aziende, e il passaggio sull'azienda della richiesta all'apertura. Va insieme
  al brief del perimetro emittente lato Python, che tocca lo stesso parametro.
- **La chiusura** coi tre esiti, e l'avviso a chi scrive una risposta a mano: la leggerà l'operatore, e non deve nominare altre
  aziende.
- **Il pannello in home**: le proprie richieste e le risposte non lette.
- **L'approvazione prezzo** legge il richiedente dalla colonna nuova.
- **La guida dei permessi**, §6.5 e §7.1, per la parte applicativa.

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

Il range proposto è `20261227-40` … `-64`: i numeri si assegnano scrivendo, con `scripts/prossimo_changeset.py`.

#### Giro 1 — DB, un solo apply

I passi sono nell'ordine di scrittura. Ognuno si prova sullo scratch prima di passare al successivo.

**Passo 1 — la struttura** (`00_schema`, `90_end`)

- [ ] `pratiche.tipi_prestazione.riservata`, booleano, di base falso: è qui che si sceglie la lettura ristretta (D-AO-6)
- [ ] `pratiche.pratiche.riservata` e `richiedente_auth_user_id`. La FK verso `django.auth_user` va in `90_end`, con `MARK_RAN`
- [ ] `pratiche.template_flussi.profilo_richiesto`, di tipo `config.tipo_profilo_accesso`; un `CHECK` ammette il solo
      `SUPER_ADMIN` (Q-RA-1). Vuoto: vale la regola di oggi
- [ ] `pratiche.richieste_amministratore`, 1:1 con la pratica: tipo dell'oggetto (FK a `config.tipi_entita`) e sua chiave come
      testo, senza FK all'oggetto (D-AO-4); codice del rifiuto, campo, modifica voluta, nota, risposta letta il

**Passo 2 — la nascita e la copia** (`20_code`)

- [ ] un trigger alla nascita della pratica copia `riservata` dal tipo e scrive il richiedente dall'utente di sessione; dopo, le
      due colonne sono ferme. Vale per ogni pratica: l'approvazione prezzo prende il richiedente senza cambiare il BE
- [ ] `pratiche.fn_copia_definizione` copia anche `profilo_richiesto`: elenca le colonne una per una, e senza la modifica il fork
      di un'azienda perderebbe la riserva in silenzio

**Passo 3 — la riservatezza** (`00_schema`, dopo la funzione di scope)

- [ ] la funzione di scope in `script`, col suo costo dichiarato
- [ ] `pratiche.pratiche`: legge chi ha chiesto o un `SUPER_ADMIN`; modifica solo un `SUPER_ADMIN`; una pratica riservata non si
      cancella
- [ ] i nove satelliti: si vede ciò che appartiene a una pratica che si vede; i flussi li modifica solo un `SUPER_ADMIN`
- [ ] `pratiche.richieste_amministratore`: la stessa regola di lettura, scrittura dai soli verbi
- [ ] le sei tabelle di `storico`: qui la chiave della pratica sta nello `snapshot`, non in una colonna. ⚠️ La regola nasconde solo
      ciò che è riservato: chiedere «la pratica esiste e la vedo» farebbe sparire la storia delle pratiche normali cancellate

**Passo 4 — i verbi e le letture** (`20_code`)

- [ ] `pratiche.fn_prendi_in_carico_flusso`: con un profilo richiesto, passa solo un `SUPER_ADMIN` che prende per sé; gli altri rami
      non cambiano
- [ ] **invia**: crea pratica, step e riga nella stessa transazione, con scadenza oggi se non indicata (D-AO-3). La stessa richiesta,
      dello stesso operatore sullo stesso oggetto e con lo stesso rifiuto, riporta a quella aperta, anche con due invii insieme
- [ ] **chiudi**: qualunque `SUPER_ADMIN`, con risposta obbligatoria e uno dei tre esiti; porta lo step a `IN_CORSO` e poi a
      `COMPLETATO`, e la pratica si chiude da sé
- [ ] **ritira**: solo chi ha chiesto, finché lo step è da eseguire; step e pratica diventano annullati
- [ ] **segna letta**: solo chi ha chiesto, a richiesta chiusa
- [ ] la lettura dell'amministratore, su tutte le aziende e con il nome di ognuna, in ordine di scadenza (D-AO-5); chi non è
      `SUPER_ADMIN` è rifiutato. Presa in carico e chiusura restano dentro l'azienda aperta
- [ ] la lettura delle proprie richieste, con stato, esito, risposta e «letta il»

**Passo 5 — il `bersaglio` nei rifiuti** (`20_code`)

- [ ] sul soggetto: cambio di natura, identificativo fiscale, spegnimento (quest'ultimo dopo l'apply di `20261227-28`)
- [ ] sul PSP: `anagrafiche.trgfn_psp_guard_enti_incasso_attivi`
- [ ] sull'istanza: conto dell'azienda, conto già presente, istanza fittizia, punto di prelievo col cliente, punto occupato
- [ ] distinta e unità di misura lo nominano già: si controlla che ci sia anche nel ramo del motivo generico, e che la conversione
      generale, senza articolo, abbia una risposta (oggi non porta oggetto)
- [ ] il `bersaglio` nomina **solo** l'oggetto che l'operatore sta modificando, mai quello dell'altra azienda (analisi §10.4)

**Passo 6 — i seed e i registri** (`80_data`, dal CSV)

- [ ] il tipo `RICHIESTA_AMMINISTRATORE`, riservato; la definizione la crea già il trigger del tipo
- [ ] lo step unico: obbligatorio, chiude la pratica, esito `DOMINIO`, profilo richiesto `SUPER_ADMIN`
- [ ] tre esiti di ramo: `ESEGUITA`, `SBLOCCATA`, `RIFIUTATA`
- [ ] `config.tipi_entita`: PSP e istanza; codici e messaggi di errore dei verbi
- [ ] i registri di `dbops` per la tabella nuova: `storico_scope_policy`, `fk_index_policy`, e quelli che i presidi chiedono.
      ⚠️ Prima si guarda se il cantiere del fornitore ha ancora modifiche aperte sugli stessi CSV

**Passo 7 — prove, doc, consegna**

- [ ] pgTAP nuovi: riservatezza (dal prototipo di §7.4, più `storico`), i quattro verbi, le due letture, la presa in carico per
      profilo, il `bersaglio` su ogni guard, il fork che conserva la riserva
- [ ] pgTAP da adeguare: i due di §7.4
- [ ] pagine `manual/` degli oggetti nuovi e cambiati
- [ ] guide: `gestione-pratiche` (richiedente, riservatezza, profilo, «Vedi anche» con la coda e la presa in carico),
      `gestione-pratiche-configurazione` (le due opzioni nuove), permessi §6.5 e §7.1 (D-AO-5, la seconda eccezione)
- [ ] §6 riscritto con firme, codici e file: è la consegna al BE/FE
- [ ] `/verifica-db` in una sessione nuova; poi apply, pgTAP e doc rigenerata (Tid)

**Garanzie che cambiano nel giro 1** (censimento DB prima del passo 3; quello applicativo apre il giro 2):

| Garanzia di oggi | Che cosa cambia |
| --- | --- |
| chi vede l'azienda vede tutte le sue pratiche | non quelle riservate: liste, contatori, dashboard, giornale |
| chi vede una pratica può modificarla | non chi ha chiesto: la scrittura diretta tocca zero righe, senza errore |
| un flusso senza reparto né competenze lo prende chiunque | non se lo step chiede un profilo |

#### Giro 2 — BE/FE, un solo giro

- [ ] il censimento dei lettori, qui sopra: se chiede qualcosa al DB, torna tutto insieme prima di cominciare
- [ ] gli endpoint dei quattro verbi e delle due letture; quelli dell'operatore non chiedono l'area `pratiche`
- [ ] il pulsante «Chiedi all'amministratore» nel toast comune, acceso da `E_MODIFICA_RISERVATA_AMMINISTRATORE` con un `bersaglio`;
      apre un dialogo con nota e scadenza
- [ ] in `frontend/src/core/bersagli.js` le destinazioni di PSP e istanza, che oggi mancano: servono all'amministratore per aprire
      l'oggetto
- [ ] il pannello in home: per l'operatore le sue richieste e le risposte non lette; per l'amministratore quelle da chiudere, col
      passaggio all'azienda della richiesta all'apertura
- [ ] la chiusura coi tre esiti, e l'avviso che la risposta la leggerà l'operatore e non deve nominare altre aziende
- [ ] via la chiave `richiedente_auth_user_id` dal `meta` dell'approvazione prezzo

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
