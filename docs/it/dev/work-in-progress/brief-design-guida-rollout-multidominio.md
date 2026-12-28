# Brief Design — GUIDA roll-out multi-dominio (OFFERTA / ORDINE / CONTRATTO)

## ⏭️ Chi riparte — aggiornato al 2026-12-29

**Riparte: Tid**, col collaudo a video delle pratiche (padre §2), poi OFFERTA. Il brief è valido e **non avviato**. Le
quattro decisioni del 2026-07-07 (§5) dicono come si fa il roll-out e in che ordine (OFFERTA → CONTRATTO → ORDINE).
Il cantiere pratiche si è ripreso il 2026-12-28 e la direzione è decisa (Tid, 2026-12-27; §5.4 del padre
[gestione-pratiche-come-procedere](gestione-pratiche-come-procedere.md)): prima la richiesta all'amministratore, poi questo
roll-out. Il brief è stato riscontrato su repo e doc auto-generata il 2026-12-29: sono corretti il contratto (§4, F3), la
lettura dello stato (F4), gli handler e le due uscite dell'offerta (§4, R3).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ | La direzione: prima la richiesta all'amministratore, poi questo roll-out (Tid, 2026-12-27) | padre §5.4 | — |
| 2 | Tid | Il collaudo a video della base, insieme a quello della richiesta all'amministratore | padre §2 | — |
| 3 | Tid | Come si aggancia alla pratica il documento che nasce dall'offerta, ordine o contratto | §7, R3 | 2 |
| 4 | sessione DB, poi team BE/FE | OFFERTA, Forma S: la pratica-definizione (tipo, edizione pubblicata, step-milestone), il binding e il trigger reconcile; l'aggancio deciso al passo 3; BE/FE come al §6 | §6 | 3 |
| 5 | sessione DB | Il Passo 0 (G-est.1, avanza-su-fase; G-est.2, `flusso_id` sui COLLEGATO), prerequisito di CONTRATTO e ORDINE | §6 | 4 |
| 6 | Tid, poi sessione DB | CONTRATTO: conferma del milestone (F3); poi ORDINE con il cutover R2 | §4, §7 | 5 |

**Decisioni aperte di Tid:** l'aggancio del documento nato dall'offerta (R3); il milestone di CONTRATTO (F3, con una
proposta). Alla ripresa, da leggere contro il fermo dei temi trasversali sui documenti di vendita (PROJECT_CONTEXT; il perché al §1 di
[brief-modello-documento-vendita](../work-done/2026/brief-modello-documento-vendita.md); scelta C del 2026-10-25): il
roll-out poggia su un pezzo comune già fatto (il motore e il trigger generico), ma il binding, il trigger, la voce
FE e l'endpoint si ripetono documento per documento. **Da committare:** la revisione del 2026-12-29 (solo doc).

> **Tipo**: brief di design autorevole (modello + sequenza + decisioni → poi brief DB per dominio) · **Data**: 2026-07-07 (rev. 2026-12-09: riscontro sul catalogo; rev. 2026-12-12: pulizia, restano solo lo stato di partenza e ciò che è da fare; rev. 2026-12-29: riscontro su repo e doc auto-generata)
>
> **Owner**: Tid · **Stato**: 🟢 **DECISO (owner, 2026-07-07)**, **non avviato** — le 4 decisioni (§5) sono
> adottate; quando il roll-out parte, **si parte da OFFERTA**.
>
> **Documento padre**: [gestione-pratiche-come-procedere](gestione-pratiche-come-procedere.md), unico documento
> vivo del dominio pratiche; a chiusura si aggiorna lì la riga di questo brief (§4.1).
>
> **Da dove viene**: il pilota PREVENTIVI, chiuso ed E2E-verde
> ([brief-design-guida-avanza-esito-proiettato](../work-done/2026/brief-design-guida-avanza-esito-proiettato.md),
> [brief-db-guida-avanza-esito-proiettato](../work-done/2026/brief-db-guida-avanza-esito-proiettato.md)), e il livello
> di lettura sui quattro domini
> ([brief-db-proiezione-stato-dominio-rollout-offerte-ordini-contratti](../work-done/2026/brief-db-proiezione-stato-dominio-rollout-offerte-ordini-contratti.md)).
> Il modello (proiezione, `fase`/`esito`/`terminale`, avanzamento su esito proiettato) sta nella guida
> [Gestione Pratiche](../../guide/gestione-pratiche.md); la chiave della sorgente nella guida
> [Sorgente polimorfa](../../guide/sorgente-polimorfa.md).

---

## 1. Tesi in una frase

Il livello di lettura e il motore sono già generici sui quattro domini. Per **OFFERTA** il roll-out è solo
**definizione + cablaggio**: una pratica-definizione con un milestone, e il binding GUIDA con il trigger reconcile
sul documento. **CONTRATTO e ORDINE** chiedono prima il Passo 0 del §6: l'avanzamento su fase nel motore
condiviso e l'àncora `flusso_id` sui link COLLEGATO. Il collo di bottiglia comune è **definire le pratiche**:
senza uno step-milestone non c'è nulla su cui mettere il binding.

## 2. Stato di partenza (riscontro sul catalogo, 2026-12-09; su repo e doc auto-generata, 2026-12-29)

**Già fatto, su tutti e quattro i domini** (PREVENTIVI, OFFERTA, ORDINE, CONTRATTO): la riga in `config.sorgenti`
(`key_selector` `uid` per preventivo e offerta, `id` per ordine e contratto), la normalizzazione degli
`stati_doc_*` (`fase`/`esito`/`terminale`, `is_abortito`), il resolver `script.vw_stato_sorgente`, le
`fn_available_actions_*`. Il motore è generico: `pratiche.fn_stato_sorgente`, `pratiche.fn_reconcile_sorgente`,
`template_flussi_avanzamento_proiezione`, `template_flussi.attende_sorgente_tipo_id`, `pratiche.reconcile_errori`,
`pratiche_sorgenti.flusso_id`.

**Manca, su OFFERTA, ORDINE e CONTRATTO:**

| Capacità | PREV | OFF | ORD | CON |
| --- | :--: | :--: | :--: | :--: |
| **Pratica-definizione** (`tipi_prestazione` + edizione + `template_flussi`) | ✅ (9004) | ❌ | ❌ | ❌ |
| **Binding avanzamento** (`TFAP` + `attende_sorgente_tipo_id`) | ✅ | ❌ | ❌ | ❌ |
| **Trigger reconcile** sul documento | ✅ | ❌ | ❌ | ❌ |

**Premesse da rispettare:**

- **La pratica-definizione è per edizione.** `template_flussi.definizione_id` punta a
  `pratiche.workflow_definizioni` (BOZZA / PUBBLICATA / RITIRATA, globale o per emittente): uno step e il suo
  binding appartengono a un'edizione, non al tipo. Il pilota ha il binding sugli step `APPROVAZIONE_CLIENTE` delle
  due edizioni pubblicate di PREVENTIVI (9011 globale, 9668 di un emittente). Il binding va quindi su **ogni
  edizione** che porta il milestone.
- **Il trigger reconcile prende solo il codice del tipo**:
  `pratiche.trgfn_documento_reconcile_proiezione('PREVENTIVO')`, `AFTER UPDATE OF stato_doc_preventivo_id … WHEN
  (… IS DISTINCT FROM …)`. La chiave del documento la risolve il catalogo.
- **I link COLLEGATO nascono senza `flusso_id`** (fatto datato, 2026-12-09): G-est.2 non è operativo (§7, R1).
- **`vendite.fn_push_offerta_a_contratto`** ha firma `(p_offerta_id, p_pratica_id, p_chiudi_contratto_esistente
  boolean DEFAULT false)`: scrive il contratto come `COLLEGATO` **senza** `flusso_id` e non riceve il flusso.
- **`vendite.fn_genera_ordine_da_offerta(p_offerta_id)`**, l'altra uscita dell'offerta, non riceve né la pratica né il
  flusso: l'ordine che ne nasce non si aggancia a nessuna pratica (§7, R3).
- **Handler di flusso** (2026-12-29): l'unico registrato è `vendita.post_smistamento`. `vendita.accetta_preventivo` e
  `vendita.push_preventivo` sono spenti: l'accettazione avanza per proiezione, il push passa dallo SMISTAMENTO.
- **Lato applicativo** (codice del 2026-12-12): `ordini_service._completa_flusso_ordine_pratica` completa ancora
  in modo imperativo `CONFERMA_ORDINE` (dalla conferma, «Emetti») e `INVIO_COMMESSA`; l'endpoint `da-pratica`
  esiste solo per il preventivo (`ApiPreventivoStatoDaPratica`). Lato FE, le voci di `flussoCompletionRegistry`
  le iscrive ogni dominio dal suo `src/<dominio>/iscrizioni.js` (`iscriviDialogCompletamento`); per gli step con
  l'esito calcolato dal dominio c'è il registro gemello `flussoDomainCompletionRegistry`.

## 3. Le due forme — pratica standalone *vs* milestone COLLEGATO

Oggi ORDINE e CONTRATTO **non hanno una pratica propria**: nascono come documenti generati a valle della catena
PREVENTIVI (step `CONFERMA_ORDINE` 9013 → ordine, `INVIO_COMMESSA` 9014 → commessa), agganciati come
`pratiche_sorgenti` con `ruolo_link=COLLEGATO` e `flusso_id` NULL. Le forme di roll-out sono due:

- **Forma S — pratica standalone**: il dominio ha un proprio ciclo di vita-pratica (come PREVENTIVI), con un
  milestone `APPROVAZIONE_*`/`ATTIVAZIONE_*`. Richiede una nuova pratica-definizione. Àncora **ROOT con
  `flusso_id`** → nessun nodo tecnico.
- **Forma C — milestone COLLEGATO in una pratica esistente**: lo step 9013/9014 della catena PREVENTIVI
  auto-avanza quando l'ordine o la commessa collegati raggiungono un verdetto. Non serve una nuova pratica, ma
  `fn_reconcile_sorgente`, con più candidati COLLEGATO **senza** `flusso_id`, salta e logga
  `E_RECONCILE_AMBIGUO` (per design): la Forma C non funziona finché il link non porta il `flusso_id` (D-B).

## 4. Lettura per dominio — non sono simmetrici

- **OFFERTA** — *gemello di PREVENTIVI*. Verdetto cliente netto (`ACCETTATA`/`RIFIUTATA`), `key_selector=uid`.
  **Forma S** (offerta commerciale → APPROVAZIONE_CLIENTE → **contratto oppure ordine**: al più un documento vivo fra
  i due). Binding con `esito_richiesto` NULL
  (accept+reject) come il pilota. **Primo candidato.**
- **CONTRATTO** — ciclo `DRAFT → ATTIVO → CESSATO`. `ATTIVO` è un **gesto dell'operatore**: ci si arriva
  solo da «Emetti» (`vendite.fn_cambia_stato_contratto`, azione `emetti_contratto`), non per data. `CESSATO` è
  terminale e arriva per gesto (`fn_cessa_contratto`, oggi o a data futura) o per scadenza
  (`fn_cessa_contratti_scaduti`). `ATTIVO` è una **fase** (`IN_CORSO`), non un verdetto: anche con il milestone
  sull'attivazione (F3) serve G-est.1. **Forma S**. *(Corretto il 2026-12-29: prima diceva `ATTIVO` guidato da
  `valido_dal`.)*
- **ORDINE** — tre grane: (a) **niente verdetto-cliente**: un ordine nasce già da un'accettazione a monte; i suoi
  esiti utili sono di **evasione** (`EVASO`/`FATTURATO` = POSITIVO terminale, `ANNULLATO` = NEGATIVO); (b) è
  **COLLEGATO senza `flusso_id`** nella catena PREVENTIVI → **Forma C**, da affrontare dopo G-est.2; (c) ⚠️ **il
  milestone avanza già in modo imperativo**
  ([ordini_service.py](../../../../backend/apps/vendite/services/ordini_service.py), §2). La reconcile dichiarativa
  quindi **converte imperativo→dichiarativo** (il valore aggiunto: i versi mancanti, `ANNULLATO`=NEGATIVO, e i
  cambi di stato fuori dall'azione-pratica). Serve un **cutover esplicito** (R2): il guard di mutua esclusione
  D-B10 **non** intercetta la spinta imperativa (è codice BE, non un `handler_eventi COMPLETATO`).

## 5. Decisioni adottate (owner, 2026-07-07)

- **D-A — OFFERTA e CONTRATTO → Forma S.** Ognuno ha una pratica propria con uno step-milestone che aspetta il
  documento; àncora ROOT con `flusso_id`.
- **D-B — Àncora dei COLLEGATO → valorizzare `flusso_id` alla generazione.** Lo step che genera il documento a
  valle scrive il proprio `flusso_id` sul link. `fn_reconcile_sorgente` risolve il traguardo senza ambiguità, senza
  modifiche al motore (legge già `flusso_id` come restrizione); allinea anche MOSTRA sui passi a valle. Sblocca
  ORDINE (Forma C). Ribalta la proposta del pilota (§6(b): «non forzare `flusso_id`, usare la mappa step→sorgente»).
- **D-C — CONTRATTO e ORDINE → avanzamento su FASE, non solo su esito.** Un traguardo avanza quando il documento
  raggiunge una **fase** (`IN_CORSO` = attivato/confermato) o diventa **terminale**, oltre che su un **verdetto**.
  Il motore diventa «avanza-su-descrittore».
- **D-D — Ordine di attacco → OFFERTA → CONTRATTO → ORDINE.** Dal più pulito al più carico.

## 6. Sequenza e deliverable

**Passo 0 — base condivisa (una volta sola)**, brief DB per la sessione DB su `dev/db-tid`:

- **G-est.1 (da D-C)** — `template_flussi_avanzamento_proiezione` ha oggi **solo** `esito_richiesto`: va
  generalizzata, con `fn_reconcile_sorgente`, perché un traguardo avanzi su **fase**/**terminale** oltre che su
  **esito**. Modifica di schema e logica, retro-compatibile col binding del pilota.
- **G-est.2 (da D-B)** — `pratiche_sorgenti.flusso_id` sui link **COLLEGATO** alla generazione a valle. Non è
  cablaggio di due righe: la via giusta è al §7, R1.

Entrambe additive e non regressive sul pilota PREVENTIVI.

**Passo N — per ogni dominio** (OFFERTA → CONTRATTO → ORDINE). OFFERTA **non dipende dal Passo 0** e può
partire in parallelo; CONTRATTO e ORDINE sì. Per ogni dominio:

1. **Pratica-definizione** (Forma S): `tipi_prestazione` + un'edizione pubblicata con i `template_flussi` e lo
   step-milestone, da seed Liquibase (come PREVENTIVI) o dall'editor. I *contenuti* del workflow (step, SLA,
   prerequisiti) non li decide questo brief.
2. **Brief DB**: in ogni edizione che porta il milestone, `attende_sorgente_tipo_id` (G1) e la riga in
   `template_flussi_avanzamento_proiezione` (G2: `esito_richiesto` NULL per accept+reject, valorizzato per un solo
   verso); trigger `AFTER UPDATE OF <colonna di stato> … WHEN (… IS DISTINCT FROM …)` sulla tabella documento →
   `trgfn_documento_reconcile_proiezione('<codice del tipo>')`. La metà BE/FE entra nel brief come richiesta al
   team.
3. **BE**: endpoint `POST /vendite/<dominio>/da-pratica/<pratica_id>/stato/` (mirror di
   `ApiPreventivoStatoDaPratica`) — **solo se** c'è un «Accetta/Rifiuta» in-pratica.
4. **FE**: voce `flussoCompletionRegistry` per il tipo-step del dominio, iscritta da `src/<dominio>/iscrizioni.js`.
   Il gate `FlussoDrawer` è già data-driven su `template_attende_sorgente_tipo_id`.
5. **Smoke E2E** (mirror di `smoke-test-guida-inversione-preventivi.sh`): accept **e** reject → milestone avanza,
   **come ruolo app**.
6. Solo per **ORDINE**: il cutover R2.

**Vincoli**: il motore non nomina stati di dominio; senza binding e trigger il milestone resta manuale;
`completa_step_pratica` è no-op sui flussi terminali (reconcile ripetuti innocui); un errore lato pratiche non
annulla il cambio di stato del documento; non si copiano gli stati del documento nei flussi.

## 7. Aperto — da sciogliere prima dei brief DB per dominio

- **F3 — CONTRATTO: quale transizione è il milestone.** Proposta (2026-12-29, da confermare da Tid):
  l'**attivazione**, `DRAFT → ATTIVO`. È il gesto con cui l'operatore mette in vigore il contratto, e avanza su fase
  (`IN_CORSO`), quindi dopo G-est.1. La cessazione chiude la vita del contratto, non il percorso che lo fa nascere.
  «DECISO» vale per le 4 decisioni trasversali, non per la prontezza di CONTRATTO.
- **F4 — MOSTRA lato BE/FE su offerta, ordine, contratto: il codice è generico, manca la prova a video**
  (2026-12-29). Il BE espone i campi `doc_*` da `script.vw_flusso_doc_sorgente` per qualunque tipo
  (`_doc_sorgente_flusso` in `pratiche_repository.py`) e `PraticaPercorso.vue` li mostra senza guardare il dominio.
  La card resta vuota per i `COLLEGATO` senza `flusso_id` (§8, voce 2). Si prova a video con ogni dominio.
- **R1 — G-est.2, il `flusso_id` sui COLLEGATO.** `fn_push_preventivo_a_ordine` riceve già `p_flusso_id`, ma è
  dormiente due volte:
  - sul percorso pratica `crea_ordine_da_preventivo` la chiama con `pratica_id=None`, e il link lo scrive
    `PostSmistamentoHandler` → `PraticheRepository.upsert_pratica_sorgente` (che accetta già `flusso_id`);
  - l'handler ha il flusso di **SMISTAMENTO (9012)**, non di **CONFERMA_ORDINE (9013)**: cablarlo così accenderebbe
    il documento sulla card sbagliata. La via corretta è il **pinning per step, con una mappa step→sorgente
    condivisa con GUIDA** (la stessa della voce D4 del §8): design, non due righe.
  - 🔴 **OFFERTA**: nessuna delle due uscite riceve il flusso: si decide con R3.
- **R2 — ORDINE: cutover imperativo→dichiarativo.** Si neutralizza `_completa_flusso_ordine_pratica` (mirror del
  pilota, che ha disattivato l'handler `accetta_preventivo`). Senza, binding e spinta imperativa scattano entrambi
  sullo **stesso** step 9013/9014, e il guard D-B10 non lo vede.
- **R3 — OFFERTA: l'aggancio del documento che ne nasce** (2026-12-29). `fn_push_offerta_a_contratto` riceve la pratica
  ma non il flusso; `fn_genera_ordine_da_offerta` nessuno dei due. Due strade: **(a)** le due funzioni ricevono pratica e
  flusso e scrivono loro il link; **(b)** il link lo scrive il BE con `PraticheRepository.upsert_pratica_sorgente`, come
  fa oggi `PostSmistamentoHandler` per l'ordine del preventivo. La strada è **una sola per contratto e ordine**, e si
  decide prima del brief DB di OFFERTA: una firma aggiunta dopo costa una seconda modifica.

## 8. Residui di MOSTRA ereditati dal brief-padre

Dal [brief-design-proiezione-stato-dominio](../work-done/2026/brief-design-proiezione-stato-dominio.md), archiviato
il 2026-11-20:

1. **Validazione E2E in-app di MOSTRA su PREVENTIVI**: il Tag dello stato del documento sulla card ADESSO e sui
   fatti, provato nell'app dall'operatore. Non risulta fatta.
2. **D4: il documento di un passo per i `COLLEGATO` senza flusso.** `script.vw_flusso_doc_sorgente` sceglie solo fra
   i link che portano quel `flusso_id`: un `COLLEGATO` nato senza flusso (l'ordine generato dopo lo SMISTAMENTO)
   compare nel dettaglio della pratica ma non sulla card di CONFERMA_ORDINE. Serve la mappa step→sorgente di R1.
3. **Le «azioni» nel descrittore** (§10.3 del padre): la prossima azione suggerita sul documento, dalla capability
   `script.fn_available_actions_*` di ogni dominio. Mai progettata.

*Brief vivo: a chiusura per dominio, aggiornare la tabella del §2 e la riga di questo brief in
[gestione-pratiche-come-procedere](gestione-pratiche-come-procedere.md) §4.1.*
