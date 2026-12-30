# Gestione Pratiche — Come procedere (stato attuale + roadmap)

## ⏭️ Chi riparte — aggiornato al 2026-12-29

**Riparte: Tid**, col collaudo a video (§2): il cantiere pratiche si riprende (Tid, 2026-12-28) e il passo 6 è fatto. La direzione è
decisa, in ampiezza (§5.4).

| # | Chi | Che cosa | Dove | Aspetta |
|---|---|---|---|---|
| 1 | Tid | collaudo a video delle pratiche (il giro UI reale, mai fatto), insieme a quello della richiesta all'amministratore (Tid, 2026-12-27) | §2 | il giro BE/FE della [richiesta](brief-db-richiesta-all-amministratore.md) §7.3 |
| 2 | ✅ | la direzione: **in ampiezza**, con la richiesta all'amministratore come secondo consumatore (Tid, 2026-12-27); offerta, contratto e ordine vengono dopo | §5.4 | — |
| 3 | team DB | i difetti DB della revisione `manual/`, a partire da `flussi.data_fine` | §3 | le decisioni di Tid su `data_fine` e `QUALSIASI` |
| 3-bis | ✅ | i due difetti del 2026-12-27 (riattivazione, ordine della coda): `20261227-17` e `-18` applicati, pgTAP verdi (Tid, 2026-12-27) | [brief-db-richiesta-all-amministratore](brief-db-richiesta-all-amministratore.md) §3 | — |
| 4 | team BE | estrarre l'aggancio del documento a valle da `PostSmistamentoHandler`, se il giro di OFFERTA lo ripete | §5.3 | la strada scelta per l'offerta ([brief GUIDA](brief-design-guida-rollout-multidominio.md) §7, R3) |
| 5 | doc | portare nella guida Gestione Pratiche le regole ancora valide di anello3 | §4.3 | la ripresa del cantiere |
| 6 | ✅ | il perimetro emittente letto anche lato Python (2026-12-28): 404 sui satelliti, scope del server sulla lista | [brief-be-pratiche-perimetro-emittente-lato-python](../work-done/2026/brief-be-pratiche-perimetro-emittente-lato-python.md) §6 | — |
| 7 | Tid | collaudo a video dell'editor delle definizioni: i sei tab e il rientro nell'editor (punti 3 e 4 del C-4 di PrimeVue) | §2 | la ripresa del cantiere (Tid, 2026-12-14) |
| 8 | team DB | un flusso creato su una pratica che non c'è, o fuori perimetro, risponde «pratica in stato terminale» | §3, segnalazioni | — |

**Decisioni aperte di Tid:** chi scrive `flussi.data_fine`; il significato di `QUALSIASI`; la scelta C sulla bozza
abbandonata (§3); se le convenzioni «immutabili» degli allegati diventano regole (§3).
**Deciso il 2026-12-28:** l'emittente della lista pratiche resta obbligatorio, un'azienda per volta (brief perimetro emittente, §4).
**Da committare:** la revisione del 2026-12-29 (solo doc); il passo 6 è in `7f800d0c0`.

> **Tipo documento**: operativo "come procedere" — **unico documento vivo del dominio pratiche** (dal 2026-12-08
> assorbe l'indice delle attività, cancellato, e le voci aperte di valutazione-stato e di anello3, archiviati).
> · **Data**: 2026-06-20 (revisione 2026-12-29: il pattern di §5 allineato a GUIDA, handler accetta/push ritirati; prima, 2026-12-08: i documenti del dominio riuniti qui, il brief BE del perimetro emittente nella mappa e fra i passi, le voci chiuse marcate, §4
> riscritto; prima, 2026-11-29: §3, il ripiego sul `tx_id` del giornale chiuso; 2026-11-08: la bozza abbandonata dal
> flusso e le segnalazioni della revisione delle pagine `manual/`) · **Stato**: 🟢 vivo.
>
> **Origine**: consolidamento dello stato pratiche dopo che il **primo consumatore
> (PREVENTIVI)** è stato validato end-to-end (anello3 §8.5, Fase E) e dopo
> l'aggiunta di coda lavoro + assegnazione flusso + pannello "Le mie attività".
> Raccoglie e mette in ordine i punti dispersi nei 6 handoff pratiche
> point-in-time (ora consolidati in un unico handoff + storia git).
>
> **Documenti collegati**: la mappa completa è in §4.1.

---

## 0. In una frase

Il motore pratiche è **validato col primo consumatore (PREVENTIVI)**. Prima di
estenderlo a **offerta / contratto / ordine**, conviene **chiudere lo smoke E2E
della base**; poi si replica lo stesso pattern (DB seed → handler BE → registry
FE), perché la dashboard e il container pratica sono già **generici per
`tipo_prestazione`**.

---

## 1. Stato attuale — cosa è fatto e collaudato

| Capacità | Stato | Dove |
|---|---|---|
| Motore pratiche v2: nascita **APERTA**, auto-chiusura, percorso da `template_flussi`, sola-lettura terminale | ✅ | workflow-v2, handoff 0614 |
| Esito flussi **configurabile** (MANUALE/AUTOMATICO/CONTESTUALE) + guard `COMPLETATO⇒esito` | ✅ committato `d16710a68` | handoff 0618 |
| Giornale di bordo `DOMINIO_*` + decode stati + giornale "parlante" | ✅ committato `98c3d3e19` | handoff 0618 |
| Aggancio **documento↔flusso** (ROOT per-flusso, non per-pratica) | ✅ committato `b027e3020` | handoff 0617 |
| **Attività-UI da flusso** (apri documento) + **completamento event-driven** (handler su evento) | ✅ committato `aa3b02c2d` | handoff 0615 |
| **Assegnazione flusso** a operatore/reparto (policy reparto-first, 4 casi) | ✅ committato `a97798d40` | handoff 0619 |
| **Coda lavoro** + pannello **"Le mie attività"** | ✅ committato `acec053c2` | (questa sessione) |
| **PREVENTIVI end-to-end**: richiesta → preventivo → accetta → CONFERMA → commessa emittibile → fattura | ✅ validato runtime (Fase E) | anello3 §8.5 |

**Catena PREVENTIVI nel dettaglio** (com'era alla validazione di giugno):

> ⚠️ **Superata nei punti 1 e 2** (annotato il 2026-12-29): i due handler sono spenti. Oggi `APPROVAZIONE_CLIENTE`
> avanza **per proiezione** dallo stato del preventivo (GUIDA) e il push passa dallo step `SMISTAMENTO`, con
> l'handler `vendita.post_smistamento` che aggancia l'ordine. Il pattern da replicare è in §5.1.

1. **Accettazione** = completamento del flusso `APPROVAZIONE_CLIENTE` con esito
   `POSITIVO` → dispatch dell'handler event-driven **`vendita.accetta_preventivo`**
   (binding in `pratiche.template_flussi_handler_eventi`), che porta il preventivo
   ROOT ad `ACCETTATO` nella stessa transazione. *(Ha sostituito il vecchio endpoint
   M2 `/approvazione-flusso/`.)*
2. **Conferma** = il flusso `CONFERMA` entra in `IN_CORSO` → dispatch dell'handler
   **`vendita.push_preventivo`** (orchestratore `CONFERMA_VENDITA`): **split per
   natura** delle righe — MERCE→ordine (`fn_push_preventivo_a_ordine`), SERVIZIO
   una-tantum→commessa (`pr_run_commesse_push_one`, politica IMMEDIATA/DIFFERITA dai
   `handler_params`), RICORRENTE bloccata a DB. Commessa→`PRONTA_FATTURAZIONE`,
   preventivo→`EVASO` (gate EVASO: solo se nessun residuo merce).
3. A valle: commessa emittibile → pipeline lotto → fattura (già collaudata).

---

## 2. Urgenze — chiudere la base PRIMA di estendere

Replicare il pattern su offerta/contratto/ordine **sopra una base non
smoke-verificata** moltiplica il rischio. Da chiudere per primi:

| Pri | Item | Dettaglio | Fonte |
|---|---|---|---|
| 🔴 | **Smoke UI E2E pratiche MAI eseguito** | esiste lo smoke BE contro DB+API reali (anello3 §8.5, Fase E, 2026-06-12); il giro UI reale (crea pratica → avanza flussi → accetta → conferma → commessa/fattura, su app+DB seedato+auth) non è mai stato fatto. È anche il residuo «collaudo a video delle pratiche» di `brief-db-istanza-nasce-col-ba` nel [registro dei residui](registro-residui-aperti.md), rimandato da Tid alla ripresa del cantiere | handoff 0609, 0615, 0618 (ricorrente) |
| 🟠 | **Editor delle definizioni: i sei tab e il rientro, mai visti a video** | Dal 2026-12-14 i figli di un'edizione sono liste configurabili (liste 121-126, R-C2 di PrimeVue). Il collaudo C-4 ha provato il cancello dell'azienda, la lista degli step e la sola lettura; il resto si prova qui, alla ripresa (Tid). **Dove**: nell'editor di un'edizione, sotto «Step del workflow», il gruppo «Dettaglio step «…»» (Canali, Handler eventi, Competenze, Prerequisiti, dello step cliccato) e il gruppo «Archi del grafo» (Formule tempo, Regole generazione, dell'edizione). **I sei tab**: le colonne mostrano codici e descrizioni, non `#id` né celle vuote; «Nuovo», modifica dal kebab, Annulla; l'interruttore «attivo» cambia stato senza aprire il form; l'eliminazione chiede conferma nominando la riga; cambiare step chiude il form aperto del tab; un rifiuto colora il campo giusto; una regola di generazione senza step di destinazione resta in lista. **Il rientro**: scelto il secondo step, si esce dall'editor e si torna: c'è «Dettaglio step «…»» con i quattro tab (scelto il primo step), non «Seleziona uno step…»; uno step aggiunto da un'altra scheda compare | [piano-migrazione-primevue-5](piano-migrazione-primevue-5.md) §«C-3 · FE» |
| ✅ | **Push→commessa→fatturazione (prev/ord/contratto)** | **CHIUSO 2026-06-29** → doc in `work-done`. Smoke verdi: §1 preventivo, §2 ordine (super admin + operatore reale), §3b contratto addebito standard. §3a contratto ricorrente rinviato (utilities). 4 bug reali risolti (DB gate EVASO commessa; BE `priorita_operativa`, `codice_interno` PDF contratto, `emittente_fiscale_id` in `create_contratto`). Resta fuori: ultimo miglio lotto→fattura (blocco DB `1→8`, handoff 0619), UX FE | [a-test-push-commesse-fatturazione.md](../work-done/2026/a-test-push-commesse-fatturazione.md) |
| ✅ | **Part B audit giornale** (append-only) | **CHIUSO 2026-06-19**: audit utente reale su `pratiche.*`, giornale e tabelle append-only col solo `user_insert` (marcato il 2026-12-08) | [brief-db-audit-user-pratiche.md](../work-done/2026/brief-db-audit-user-pratiche.md) |

---

## 3. Aperto — item residui dagli handoff pratiche (consolidato)

Oltre alle urgenze §2, item minori tracciati negli handoff (tutti su funzionalità
**già costruite**, non bloccanti):

- **Workflow flussi** (handoff 0614): codici guard `FLUSSI_TRANSIZIONE_NON_AMMESSA`
  / `FLUSSI_ESITO_OBBLIGATORIO` non mappati nel registry FE + prefisso `E_`
  disallineato; esporre `template_flussi.chiude_pratica` nella UI di config.
  ✅ La pulizia dei flussi generici legacy è chiusa dal 2026-06-15
  ([brief-db-pratiche-flussi-generici-legacy](../work-done/2026/brief-db-pratiche-flussi-generici-legacy.md)).
- **Aggancio documento↔flusso** (handoff 0617): backfill dei 13 ROOT storici non
  fatto (testare con pratiche **nuove**); gli handler accetta/push
  per-pratica sono stati ritirati (2026-12-29: vedi §5.3).
- **La bozza abbandonata dal flusso resta agganciata** (aggiunto il 2026-11-08, dal
  giro P.1 di [brief-db-sorgente-documento-e-riga](../work-done/2026/brief-db-sorgente-documento-e-riga.md),
  §8.16 BE-P.1-e). Dal passo PREVENTIVAZIONE il drawer crea la bozza del preventivo e al
  primo salvataggio automatico la aggancia al flusso come ROOT (`collegaPratica`). Se
  l'operatore la abbandona vuota, la cancellazione e' rifiutata: un documento collegato a
  una pratica non si cancella (`E_SORG_ORIGINE_REFERENZIATA`, il guard unico di
  `pratiche.pratiche_sorgenti` e' BLOCCA). La bozza vuota resta nell'elenco dei preventivi
  e riaprendo il passo si ritrova lei (un solo ROOT per flusso,
  `uq_pratiche_sorgenti_flusso_root`). Lo stesso varra' per offerta e contratto, quando
  nasceranno i loro flussi.
  - **Proposta (scelta C, Tid 2026-11-08: «va messa da qualche parte»):** la bozza vuota
    che si cancella si porta via il suo aggancio alla pratica; la pratica resta, il passo
    torna senza documento. ⚠️ E' un cambio di modello: l'azione del guard di
    `pratiche_sorgenti` (BLOCCA → CANCELLA) vale per **ogni** documento collegabile a una
    pratica, non per il solo preventivo. Si decide con la storia della decisione del giro
    P.1 davanti.
  - **Precondizione:** ogni documento collegabile a una pratica deve avere a DB la regola
    «si cancella solo la bozza vuota». Oggi ce l'hanno ordini, bolle, resi e contratti
    (giro T.4); **non** preventivi, offerte e commesse: li copre il lotto Z di
    brief-db-sorgente-documento-e-riga. Senza, CANCELLA farebbe sparire in silenzio
    l'aggancio di una commessa cancellata.
  - Fino ad allora il comportamento e' il blocco, con la sola frase del DB (il pre-check BE
    «pratiche collegate» si ritira: BE-P.1-e, scelta A).
- **Le segnalazioni della revisione delle pagine `manual/` di `pratiche`** (aggiunto il 2026-11-08, dal giro
  DOC.4 di [brief-db-sorgente-documento-e-riga](../work-done/2026/brief-db-sorgente-documento-e-riga.md); verificate sul DB, non
  provate in transazione). Le 99 pagine `pratiche/manual` sono allineate al DB; restano questi difetti, che sono
  del dominio e si chiudono qui (Tid, 2026-11-08: «tutte le segnalazioni pratiche vanno in quel brief»):
  - **Richiesta al team DB (2026-12-28, dalla `/verifica` del perimetro emittente):**
    `pratiche.trgfn_flussi_guard_pratica_terminale` scambia per terminale una pratica che non trova. Legge la pratica, e
    se la lettura non dà righe (id inesistente, o pratica nascosta dalla RLS a chi scrive) lo stato resta `NULL`, non è
    fra gli stati vivi, e risponde `E_PRATICHE_TERMINALE_NUOVO_FLUSSO_BLOCCATO` (409). Provato in transazione annullata
    con un id inesistente. Il commento «esiste sempre: FK» non regge: il trigger gira prima della FK. Chiesto: pratica
    non trovata → il codice NON_TROVATO della pratica (`E_PRATICA_NOT_FOUND`, che il BE già traduce in 404), non quello
    dello stato terminale. Nessun ripiego lato BE nell'attesa;
  - ⚠️ **`pratiche.flussi.data_fine` non la scrive nessuno** (né una funzione DB né il BE: nel BE `data_fine` è
    delle sospensioni), ma `trgfn_flussi_calcolo_tempo_completamento` la usa come `data_inizio_calcolo`, che è
    NOT NULL. Al completamento di un flusso che ha una formula di tempo attiva e il flusso d'arrivo già nella
    pratica, l'inserimento del conteggio fallirebbe. È il primo da guardare: da decidere chi scrive `data_fine`
    (la chiusura del flusso?) o da dove parte il calcolo. L'avviso è nella pagina di `calcoli_tempo`;
  - **`regole_generazione.esito_richiesto` ammette `QUALSIASI`**, che nessun flusso ha come esito: una regola con
    quel valore non scatta mai. Da decidere se vuol dire «qualunque esito» (e la generazione lo deve leggere) o
    se il valore si toglie dal CHECK;
  - **`trgfn_flussi_guard_transizione` scrive nel log il nome `'pratiche. trgfn_flussi_guard_transizione'`**, con
    uno spazio dopo il punto;
  - **`script.trgfn_lock_columns` è montato su `pratiche.tipi_prestazione`**, ma `dbops.automation_lock_columns`
    non ha righe per `pratiche`: il lucchetto non blocca niente. Il tema dei lucchetti è della sessione di
    `brief-db-revisione-dbops`, segnalato da Tid il 2026-11-08: lo decide quella sessione;
  - **convenzioni che nessun vincolo regge:** `allegati_pratiche` e `allegati_flussi` si dicono «immutabili»
    (nessun guard; l'app ha UPDATE e DELETE); `sospensioni.data_riattivazione_prevista` la scrive il BE e non la
    legge nessuno (la riattivazione automatica via pgAgent non esiste). Da decidere se diventano regole o se le
    frasi si tolgono;
  - **COMMENT stantii** (ognuno è un changeSet): i codici citati senza `E_` o col numero in
    `fn_guard_ripetibilita_flusso`, `fn_risolvi_definizione`, `fn_fork_definizione`, `fn_pubblica_definizione`,
    `fn_nuova_versione_definizione`, `trgfn_pratiche_guard_pin_immutabile`,
    `trgfn_template_flussi_default_definizione`, `trgfn_flussi_guard_definizione`, `trgfn_tfap_guard_compatibilita`,
    `trgfn_tfhe_guard_no_proiezione`, `trgfn_template_flussi_guard_immutabile`,
    `trgfn_template_flussi_figli_guard_immutabile`, `trgfn_workflow_definizioni_guard`,
    `trgfn_pratiche_guard_chiusura_flussi` (anche la sigla «D1»); `flussi.esito` e
    `template_flussi_handler_eventi.esito_richiesto` (mancano `MERCE_PRESENTE`, `SOLO_SERVIZI`);
    `trgfn_tipi_prestazione_bootstrap_definizione` (`fn_fork_nuova_versione`, che non esiste);
    `trgfn_sospensioni_set_periodo` e `trgfn_calcoli_tempo_set_periodo` («Migrazione daterange»); i COMMENT di
    tabella di `allegati_pratiche`/`allegati_flussi` («immutabili») e di `sospensioni.data_riattivazione_prevista`
    (il job pgAgent); marcatori e sigle in `fn_prendi_in_carico_flusso`, `trgfn_pratiche_guard_contesto`,
    `trgfn_flussi_autochiusura_pratica` («predicato D1»);
  - **commenti nel corpo stantii:** `trgfn_sospensioni_propaga` (lo stato precedente «salvato in meta»: non lo
    salva), `trgfn_allegati_*_giornale` («tx_id NULL»: lo assegna il BB del giornale),
    `trgfn_pratiche_default_definizione` (il guard «arriverà»: c'è già), `fn_guard_prerequisiti_flusso` (codice
    senza `E_`), `trgfn_flussi_calcolo_tempo_completamento` (il flusso senza template: `template_flusso_id` è
    NOT NULL). Il ripiego `gen_random_uuid()` dei due trigger di giornale delle sospensioni, e quello delle
    altre dieci funzioni del giornale, è chiuso il 2026-11-29 da
    [brief-db-pratiche-giornale-tx-id-senza-ripiego](../work-done/2026/brief-db-pratiche-giornale-tx-id-senza-ripiego.md).
  - ✅ Fatti nel giro finale di brief-db-sorgente-documento-e-riga (verificato il 2026-12-08: il `REVOKE` è
    `90_end/20261110-14-postura-fn-copia-definizione-riservata`, la pagina non c'è più). Il testo originale:
    restano in brief-db-sorgente-documento-e-riga, nel suo giro finale (Tid, 2026-11-08): il `REVOKE` da PUBLIC di
    `pratiche.fn_copia_definizione` (oggi eseguibile da PUBLIC, mentre `fn_fork_definizione` che la usa è
    riservata all'app) e la cancellazione della pagina `pratiche/manual/trgfn_sospensioni_giornale`, che descrive
    una funzione che nel DB non c'è.
- ✅ **Due difetti letti nel codice il 2026-12-27**, corretti lo stesso giorno: `20261227-17` (ordine della coda) e
  `20261227-18` (riattivazione), applicati. Prove e pgTAP in
  [brief-db-richiesta-all-amministratore](brief-db-richiesta-all-amministratore.md) §3. Com'erano:
  - ⚠️ **riattivare la pratica riattiva anche i flussi sospesi da soli** (classe B):
    `pratiche.trgfn_sospensioni_riattiva` riporta allo stato precedente ogni flusso `SOSPESO` della pratica, senza
    guardare se ha una sospensione sua ancora aperta. Il flusso riparte e quella sospensione resta senza fine;
  - **la coda di lavoro ordina la priorità per nome** (classe B): `pratiche.fn_coda_lavoro_operatore` usa
    `codice_interno DESC`, che dà URGENTE, NORMALE, BASSA, ALTA. La colonna giusta è
    `config.priorita_pratiche.sequenza`.
- **Split natura** (handoff 0609): manca il **dialog FE di smistamento
  riga-per-riga** (l'endpoint/fn accettano già `righe_ids`); coordinamento
  multi-sorgente alla consegna.
- **Attività-UI** (handoff 0615): per offerta/contratto servirà **1 voce di
  registry + seed** quando nasceranno i relativi flussi.

---

## 4. I documenti del dominio e le voci di prodotto

> Riscritto il 2026-12-08. Prima questa sezione elencava i punti superati di anello3 e di `gestione-pratiche-v2`:
> ora sono archiviati tutti e due, e ciascuno dice in testa che cosa vale ancora.

### 4.1 Mappa dei documenti

| Documento | Che cos'è | Stato |
|---|---|---|
| questo file | l'unico documento vivo del dominio: stato, urgenze, residui, roadmap | 🟢 vivo |
| [brief-design-guida-rollout-multidominio](brief-design-guida-rollout-multidominio.md) | GUIDA (avanzamento sullo stato proiettato del documento) su OFFERTA / ORDINE / CONTRATTO, con i residui di MOSTRA | 🟢 deciso, non avviato: è il dettaglio del ramo «in profondità» di §5 |
| [brief-be-pratiche-perimetro-emittente-lato-python](../work-done/2026/brief-be-pratiche-perimetro-emittente-lato-python.md) | lo scope emittente nel BE delle pratiche: satelliti a 404 fuori perimetro, scope del server sulla lista | ✅ chiuso il 2026-12-28, archiviato |
| [brief-fe-pratica-revisione-visualizzazione](brief-fe-pratica-revisione-visualizzazione.md) | come si mostra la pratica sotto la lista, la modalità tecnica che si blocca e chi la vede (note di Tid, 2026-12-30) | 🟢 costruita e collaudata la pratica in un posto solo (2026-12-30); resta da archiviare |
| [analisi-gestione-operativa-attivita](analisi-gestione-operativa-attivita.md) | l'anello esterno: agenda, avvisi, posticipazione, sospensione del singolo flusso, ferie e riallocazione; in §10 la richiesta all'amministratore, candidata al ramo «in ampiezza» di §5.4 | 🟡 analisi, non realizzata; aspetta D-AO-4 … D-AO-6 |
| [crm-ticketing-pratiche](crm-ticketing-pratiche.md) | lo schema `assistenza` (ticketing) come secondo consumatore del motore | 🟡 bozza di marzo: è il ramo «in ampiezza» di §5.4 |
| [Guida Gestione Pratiche](../../guide/gestione-pratiche.md), [Configurazione](../../guide/gestione-pratiche-configurazione.md) | il modello del dominio com'è oggi | guide |
| [analisi-pratiche-domini-anello3](../work-done/2026/analisi-pratiche-domini-anello3.md) | la visione dell'aggancio dei domini al motore (pattern, giornale, convenzioni) | 📦 archiviata il 2026-12-08; le regole ancora valide in §4.3 |
| [analisi-pratiche-valutazione-stato](../work-done/2026/analisi-pratiche-valutazione-stato.md) | la diagnosi di luglio (motore forte, mancano l'esperienza dell'operatore e la configurazione) e la tabella V1–V11 | 📦 archiviata il 2026-12-08; le voci aperte in §4.2 |
| [gestione-pratiche-v2](../work-done/2026/gestione-pratiche-v2.md), [analisi-pratiche-workflow-v2](../work-done/2026/analisi-pratiche-workflow-v2.md) | il piano v1→v2 e il motore workflow v2 | 📦 storia. Residui di v2 a bassa priorità: G15 (riattivazione automatica delle sospensioni via pgAgent), G16 (avvisi SLA da `calcoli_tempo`), G17/G18 (`ext_*` e registro degli handler) |

L'indice delle attività aperte del 2026-07-11 (`indice_attivita_aperte_pratiche.md`) è stato cancellato il 2026-12-08:
era ricavato dagli altri documenti e nessuno lo citava; la sua mappa è la tabella sopra.

### 4.2 Le voci di prodotto ancora aperte (dalla valutazione di luglio)

La diagnosi di [valutazione-stato](../work-done/2026/analisi-pratiche-valutazione-stato.md): il motore è la parte
forte; mancano i due strati sopra, l'esperienza dell'operatore e gli strumenti di configurazione. Chiuse V1, V2, V4
(l'editor delle definizioni, FE compreso), V6, V11; V9 è un principio già adottato; V10 continua nel brief GUIDA (§4.1).
Restano:

- **V3 — il catalogo dei preset per settore.** La meccanica è decisa (modello C: il preset è la definizione con
  emittente `NULL`, l'azienda fa il fork); manca la libreria dei preset da cui partire («preventivi utilities»,
  «preventivi generico»). Design, priorità media-alta.
- **V5 — vedere le opzioni di configurazione.** Un ispettore in sola lettura delle opzioni possibili (il §5 della
  guida Configurazione ne è la specifica). Da verificare se l'editor delle definizioni in sola lettura già la copre.
- **V7 — l'assistente AI per la configurazione**: genera il seed del workflow da una descrizione a parole, il DB scarta
  le combinazioni illegali. Visione, non ora.
- **V8 — principio di metodo**: ogni nuova manopola del motore passa prima la domanda «aiuta l'operatore o l'admin, o
  solo il motore?».

### 4.3 Le regole di anello3 da portare nella guida

[anello3](../work-done/2026/analisi-pratiche-domini-anello3.md) è archiviata, ma alcune regole sono valide e scritte
**solo lì** (verificato il 2026-12-08 contro le due guide). Vanno nella guida
[Gestione Pratiche](../../guide/gestione-pratiche.md), come sezione «Come un dominio si aggancia alle pratiche», alla
ripresa del cantiere (decisione di Tid, 2026-12-08), con `scripts/guide_coinvolte.py` e l'esito su ogni guida:

- i tre modi di aggancio (§2): sorgente (`pratiche_sorgenti`), handler, estensione `ext_*` (solo da 4 colonne in su,
  mai il doppione di un'entità di dominio);
- gli eventi `DOMINIO_*` nel giornale e cosa il giornale non è (§3.3, §3.5);
- il doppio ingresso di ogni attività (da menù e dentro la pratica) e la non retroattività (§5.8, §5.8.3);
- le convenzioni di nome di tipi, flussi, sorgenti e `handler_key` (§6.1 – §6.4) e l'idempotenza delle azioni
  cross-dominio garantita da un vincolo DB (§6.9).

Le citazioni di anello3 nei commenti dei changeSet già applicati (§6.9.3, §5.8.2) restano: i file non si modificano.

---

## 5. Prossimi sviluppi — pratiche per OFFERTA / CONTRATTO / ORDINE

È il next step **già documentato** (anello3 §8.2–8.4 "visione ampia"; handoff
0615/0617 lo flaggano due volte). La pratica è il **container di processo
trasversale**: la dashboard è generica per `tipo_prestazione`, quindi i nuovi tipi
"compaiono da soli" una volta seedati.

### 5.1 Il pattern da replicare (da PREVENTIVI) — per layer

Per **ogni** nuovo dominio-pratica servono tre cose, nessuna delle quali è logica
nuova: è cablaggio del doc-type sul motore esistente (regola del 2).

**DB (brief → team DB)**:
- `pratiche.tipi_prestazione`: il nuovo tipo (es. `CONTRATTO_STANDARD`).
- `pratiche.template_flussi` + `template_flussi_prerequisiti` (esito-aware): gli step
  del percorso, con `azione_ui_id` (apri documento) e `handler_id`/eventi dove serve.
- **accettazione = GUIDA, senza handler**: lo step-milestone dichiara il documento che aspetta
  (`template_flussi.attende_sorgente_tipo_id`), con la riga in `template_flussi_avanzamento_proiezione` e il trigger
  `trgfn_documento_reconcile_proiezione` sulla tabella del documento. Il dettaglio è nel
  [brief GUIDA](brief-design-guida-rollout-multidominio.md) §6.
- `pratiche.handler_flussi` + `template_flussi_handler_eventi`: solo per un'azione **a valle** di uno step (come
  `vendita.post_smistamento`). Sullo stesso step la proiezione e un handler su COMPLETATO si escludono.

**BE (apps/vendite/)**:
- **accettazione** → nessun handler: «Accetta/Rifiuta» dentro la pratica chiama il cambio di stato del documento
  (specchio di `ApiPreventivoStatoDaPratica`), e lo step avanza da solo;
- **azione a valle** → se serve, un handler che implementa `BaseFlussoHandler.execute(...)`, **delegando** ai
  service/fn esistenti (specchio di `post_smistamento_handler.py`; mai reimplementare il dominio);
- registrazione dell'handler in `HANDLER_MAP` via `apps/vendite/apps.py:ready()` (lazy import,
  pattern già stabilito).

**FE (`src/<dominio>/iscrizioni.js`)**:
- 1 voce iscritta con `iscriviAttivitaUi` nel registro di
  `src/pratiche/uiActivityRegistry.js` (apri il drawer di dominio dal flusso) —
  lo specchio di `HANDLER_MAP`: il motore non nomina il dominio (dal 2026-09-26) —
  + eventuali chiavi i18n; la **dashboard/percorso/coda non cambiano** (generici).

### 5.2 Specificità per dominio (cosa riusa cosa)

I "motori" di conversione documentale **esistono già** — il lavoro pratica è
avvolgerli in un percorso:

- **OFFERTA** → la conversione **offerta→ordine** è già fatta
  (`crea_ordine_da_offerta`, `fn_offerta_righe_espanse`, prezzi negoziati
  preservati, **1:1** con UNIQUE parziale). Pratica `OFFERTA_*`: richiesta →
  offerta → accettazione (per proiezione, §5.1) → genera ordine o contratto. Nota XOR:
  da un'offerta nascono **o** ordine **o** contratto, mai entrambi.
- **CONTRATTO** → è la destinazione del **SERVIZIO_RICORRENTE** (modello: il
  ricorrente non sta nel preventivo, passa per offerta→contratto). Pratica
  `CONTRATTO_*`: percorso di sottoscrizione/attivazione; il contratto lo attiva
  l'operatore con «Emetti» (`fn_cambia_stato_contratto`), e il milestone segue il suo stato
  ([brief GUIDA](brief-design-guida-rollout-multidominio.md) F3).
- **ORDINE** → la conversione **preventivo→ordine** è già nel push natura (ramo
  MERCE). Una pratica `ORDINE_*` standalone (ordine non originato da preventivo)
  avrebbe un percorso più corto: inserimento → conferma → push a commessa/DDT.
  Valutare se serve davvero un container pratica o se l'OdV si gestisce dal suo
  dominio (decisione di prodotto).

### 5.3 Generalizzazione necessaria (debito noto)

Corretto il 2026-12-29: gli handler accetta/push del preventivo non esistono più, quindi non c'è niente da
generalizzare **prima** del secondo dominio. Resta `PostSmistamentoHandler`, che risolve il preventivo ROOT e aggancia
l'ordine come `COLLEGATO`. Se il giro di OFFERTA ripete quel frammento, lo si **estrae nello stesso giro** (regola del
2). Se l'aggancio lo scrive il DB, non serve: lo decide R3 del
[brief GUIDA](brief-design-guida-rollout-multidominio.md) §7.

### 5.4 Direzione alternativa documentata

Anello3 **Fase F** = **secondo consumatore non-vendite** (assistenza/ticketing —
`crm-ticketing-pratiche.md` — acquisti o CRM). Promuove il motore a "contratto
stabile" provandolo su un dominio diverso da vendite. Da scegliere in base alle
priorità di business: estensione **in profondità** (vendite: offerta/contratto) vs
**in ampiezza** (nuovo dominio).

> ✅ **Deciso (Tid, 2026-12-27): in ampiezza.** Il secondo consumatore è la richiesta all'amministratore
> ([brief-db-richiesta-all-amministratore](brief-db-richiesta-all-amministratore.md) §5, Q-RA-3). Offerta, contratto e
> ordine restano dopo; il ticketing resta una bozza.

---

## 6. Ordine consigliato

1. **Chiudere lo smoke E2E** della base (UI pratiche + ordini conferma/push) — §2.
2. ~~**Aggiornare i 2 doc** allo stato attuale~~ ✅ 2026-12-08: i documenti del dominio sono riuniti qui (§4); resta
   da portare nella guida le regole di anello3 (§4.3).
3. **Decidere l'aggancio** del documento nato dall'offerta (§5.3; brief GUIDA §7, R3).
4. **Predisporre la prima pratica nuova** (raccomandata: **OFFERTA**, perché la
   conversione a valle è già pronta) replicando il pattern §5.1.
5. Valutare CONTRATTO e l'opportunità di una pratica ORDINE standalone (§5.2).

---

## 7. Riferimenti

- [analisi-pratiche-domini-anello3.md](../work-done/2026/analisi-pratiche-domini-anello3.md) — §2 (pattern aggancio), §5 (caso vendite), §8 (roadmap). Archiviata: vedi §4.3.
- [analisi-pratiche-workflow-v2.md](../work-done/2026/analisi-pratiche-workflow-v2.md) — motore workflow (ripetibilità, bivi, lenti contesto, guard chiusura).
- Brief PREVENTIVI (work-done): db / be / fe — il template implementativo.
- [brief-preventivi-ordini.md](../work-done/2026/brief-preventivi-ordini.md) — split per natura.
- [a-test-push-commesse-fatturazione.md](../work-done/2026/a-test-push-commesse-fatturazione.md) — smoke OdV residuo.

---

*Gestione Pratiche — come procedere — ZeroERP (2026-06-20, rev. 2026-12-29). Documento vivo:
aggiornare quando si chiude un'urgenza §2 o si avvia un nuovo dominio-pratica §5.*
