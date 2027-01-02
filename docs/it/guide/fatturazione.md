# Guida — Fatturazione (processo end-to-end)

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> **Destinatari**: analisti funzionali, sviluppatori backend e database
>
> **Vedi anche** — schemi DB:
>
> * [vendite.commesse](/dbzero/vendite/tabelle/commesse) · [vendite.stati_commessa](/dbzero/vendite/tabelle/stati_commessa) · [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — il livello commessa
> * [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) — il lavoro fatturabile, riga per riga
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) · [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) · [vendite.fatture_scadenze](/dbzero/vendite/tabelle/fatture_scadenze) — il documento
> * [anagrafiche.emittenti_fiscali_utilities](/dbzero/anagrafiche/tabelle/emittenti_fiscali_utilities) — le soglie della fattura minima, per azienda e utility
> * [vendite.fatture_fondi_fattura_source](/dbzero/vendite/tabelle/fatture_fondi_fattura_source) — l'atto del fondo che riporta l'importo
> * [vendite.fatturazione_pipeline](/dbzero/vendite/tabelle/fatturazione_pipeline) — gli step e i task della pipeline a lotti
> * [config.stati_doc_fiscale_transizioni](/dbzero/config/tabelle/stati_doc_fiscale_transizioni) · [config.transizioni_stati_lotto_job](/dbzero/config/tabelle/transizioni_stati_lotto_job) — i passaggi di stato del lotto, del documento e della corsa
> * [vendite.fatturazione_lotti_task_runs](/dbzero/vendite/tabelle/fatturazione_lotti_task_runs) · [vendite.fn_resolve_lotto_task_execution_mode](/dbzero/vendite/funzioni/fn_resolve_lotto_task_execution_mode) — la corsa di un task, e che cosa ne fa il giro dopo
> * [dbops.pipeline_task_registry](/dbzero/dbops/tabelle/pipeline_task_registry) — i task ammessi, e quali sono distruttivi
> * [vendite.fn_check_rollback_step_automatico](/dbzero/vendite/funzioni/fn_check_rollback_step_automatico) — se il rollback di uno step può partire da solo
> * [vendite.event_log](/dbzero/vendite/tabelle/event_log) — la timeline unificata degli eventi
>
> **Vedi anche** — funzioni e trigger DB:
>
> * [vendite.fn_emit_attivita_fatturabili_da_commessa](/dbzero/vendite/funzioni/fn_emit_attivita_fatturabili_da_commessa) — l'emissione da commessa
> * [vendite.fn_get_or_create_commessa](/dbzero/vendite/funzioni/fn_get_or_create_commessa) — match o creazione della commessa
> * [vendite.fn_assign_numero_fattura](/dbzero/vendite/funzioni/fn_assign_numero_fattura) — il punto unico in cui si assegna il progressivo
> * [vendite.fn_resolve_termini_pagamento](/dbzero/vendite/funzioni/fn_resolve_termini_pagamento) — termine e modalità di pagamento della fattura
> * [vendite.fn_genera_scadenze_fattura](/dbzero/vendite/funzioni/fn_genera_scadenze_fattura) — il piano rate della fattura
> * [vendite.fn_ricalcola_totali_fattura](/dbzero/vendite/funzioni/fn_ricalcola_totali_fattura) — i totali della fattura, e se è di minimo
> * [vendite.trgfn_fatture_righe_importo](/dbzero/vendite/funzioni/trgfn_fatture_righe_importo) — l'importo di riga, sempre ai centesimi
> * [vendite.fn_contributo_arrotondamento](/dbzero/vendite/funzioni/fn_contributo_arrotondamento) · [vendite.fatture_arrotondamenti_scope](/dbzero/vendite/tabelle/fatture_arrotondamenti_scope) — il riporto dell'arrotondamento fra fatture
> * [vendite.fn_genera_fondi_fattura_source](/dbzero/vendite/funzioni/fn_genera_fondi_fattura_source) · [vendite.fn_fondo_fattura_proponibile](/dbzero/vendite/funzioni/fn_fondo_fattura_proponibile) — la nascita dei fondi delle fatture di minimo
> * [vendite.fn_reset_fondi_fattura](/dbzero/vendite/funzioni/fn_reset_fondi_fattura) — i fondi della fattura al reset del lotto
> * [vendite.fn_annulla_lotto_da_draft](/dbzero/vendite/funzioni/fn_annulla_lotto_da_draft) — «annulla lotto»: il lotto pre-fiscale si demolisce e si chiude
> * [vendite.fn_riporta_lotto_a_draft](/dbzero/vendite/funzioni/fn_riporta_lotto_a_draft) — «riporta in lavorazione»: il lotto torna in bozza e si rifà
> * [vendite.fn_elimina_fattura_da_lotto](/dbzero/vendite/funzioni/fn_elimina_fattura_da_lotto) — «togli la fattura dal lotto»: una fattura sola, il lotto prosegue
> * [vendite.fn_escludi_documento_da_giro](/dbzero/vendite/funzioni/fn_escludi_documento_da_giro) — «escludi dal giro»: un documento rotto esce, il lotto riparte
> * [vendite.fn_cleanup_fatture_by_ids](/dbzero/vendite/funzioni/fn_cleanup_fatture_by_ids) — la pulizia comune ai verbi del reset, riservata al proprietario
> * [vendite.fn_porta_reset_lotto_aperta](/dbzero/vendite/funzioni/fn_porta_reset_lotto_aperta) — la porta del reset del lotto: la GUC e il proprietario
> * [vendite.tipi_legami_fattura](/dbzero/vendite/tabelle/tipi_legami_fattura) · [vendite.fn_fatture_legami](/dbzero/vendite/funzioni/fn_fatture_legami) — che cosa sta attaccato a una fattura, chi lo disfa e come
> * [script.fn_check_fatture_legami_fermano_pulizia](/dbzero/script/funzioni/fn_check_fatture_legami_fermano_pulizia) — i legami che fermano un'uscita dal lotto
> * [vendite.fn_recupero_fatture_punti_di_partenza](/dbzero/vendite/funzioni/fn_recupero_fatture_punti_di_partenza) · [vendite.fn_recupero_fatture_insieme](/dbzero/vendite/funzioni/fn_recupero_fatture_insieme) — recupero dei numeri: da dove si può ripartire e che cosa si libera
> * [script.fn_check_registro_recuperabile](/dbzero/script/funzioni/fn_check_registro_recuperabile) — per quali registri vale il recupero
> * [script.fn_check_fatture_recuperabili](/dbzero/script/funzioni/fn_check_fatture_recuperabili) · [script.fn_check_fatture_recupero_avvisi](/dbzero/script/funzioni/fn_check_fatture_recupero_avvisi) — che cosa ferma il recupero, e che cosa avvisa soltanto
> * [vendite.recuperi_numeri](/dbzero/vendite/tabelle/recuperi_numeri) · [vendite.recuperi_numeri_fatture](/dbzero/vendite/tabelle/recuperi_numeri_fatture) — la traccia dei recuperi: quali numeri sono stati liberati, da chi e perché; l'elenco è [vendite.vw_recuperi_numeri](/dbzero/vendite/views/vw_recuperi_numeri)
> * [vendite.vw_fatture_lista](/dbzero/vendite/views/vw_fatture_lista) — la lista delle fatture, col segno delle testate uscite dal lotto
> * [vendite.fn_apri_correzione_fattura](/dbzero/vendite/funzioni/fn_apri_correzione_fattura) · [vendite.fn_correzione_riprendi_attivita](/dbzero/vendite/funzioni/fn_correzione_riprendi_attivita) · [vendite.fn_chiudi_correzione_fattura](/dbzero/vendite/funzioni/fn_chiudi_correzione_fattura) — correggere una fattura numerata tenendo numero e data
> * [script.fn_check_fattura_correggibile](/dbzero/script/funzioni/fn_check_fattura_correggibile) — che cosa ferma una correzione
> * [vendite.correzioni_fatture](/dbzero/vendite/tabelle/correzioni_fatture) · [vendite.correzioni_fatture_attivita](/dbzero/vendite/tabelle/correzioni_fatture_attivita) — la traccia delle correzioni, e le attività riservate
> * [vendite.fn_fattura_precede](/dbzero/vendite/funzioni/fn_fattura_precede) · [vendite.fn_fatture_cliente_da_risolvere](/dbzero/vendite/funzioni/fn_fatture_cliente_da_risolvere) — quale fattura viene prima, e quali fermano la numerazione delle altre del cliente
> * [vendite.fn_applica_fondi_fattura](/dbzero/vendite/funzioni/fn_applica_fondi_fattura) — il fondo va alla fattura successiva
> * [vendite.fn_fattura_incoerenze](/dbzero/vendite/funzioni/fn_fattura_incoerenze) — le otto condizioni di coerenza, alla numerazione e alla chiusura di una correzione
> * [vendite.fatture_sdi](/dbzero/vendite/tabelle/fatture_sdi) · [config.stati_sdi](/dbzero/config/tabelle/stati_sdi) — i tentativi di invio allo SDI e i loro stati
> * [vendite.fn_fattura_partita_sdi](/dbzero/vendite/funzioni/fn_fattura_partita_sdi) · [vendite.fn_fattura_inviata_sdi](/dbzero/vendite/funzioni/fn_fattura_inviata_sdi) — la fattura è partita, la fattura è inviata
> * [vendite.trgfn_fatture_sdi_guard_fattura_numerata](/dbzero/vendite/funzioni/trgfn_fatture_sdi_guard_fattura_numerata) · [vendite.trgfn_fatture_sdi_guard_partito_non_torna](/dbzero/vendite/funzioni/trgfn_fatture_sdi_guard_partito_non_torna) — le regole sui tentativi di invio
> * [vendite.fn_guard_passaggio_lotto](/dbzero/vendite/funzioni/fn_guard_passaggio_lotto) — il permesso dell'annullo e del ritorno in bozza
> * [script.fn_guard_livello_area](/dbzero/script/funzioni/fn_guard_livello_area) — il livello `TUTTO` sull'area `vendite`, quando il passaggio non ha azione
> * [vendite.fn_check_fondo_cancellabile](/dbzero/vendite/funzioni/fn_check_fondo_cancellabile) — il criterio dei fondi che il reset non tocca
> * [script.trgfn_doc_guard_emittente_ba](/dbzero/script/funzioni/trgfn_doc_guard_emittente_ba) — la fattura è emessa dall'azienda del suo cliente, come ogni documento di vendita
> * [anagrafiche.fn_ba_ha_storia_emittente](/dbzero/anagrafiche/funzioni/fn_ba_ha_storia_emittente) — un cliente con documenti, anche in bozza, non cambia azienda
> * [vendite.fn_accredita_riga_reso](/dbzero/vendite/funzioni/fn_accredita_riga_reso) — il verbo dell'accredito: scrive le rettifiche di un reso e ne decide il prezzo
> * [vendite.fn_build_fattura_key](/dbzero/vendite/funzioni/fn_build_fattura_key) — la chiave con cui le attività finiscono sulla stessa fattura, reseller compreso
>
> **Vedi anche** — API e service backend:
>
> * [API fatturazione](/backend/vendite/manual/api_fatturazione) · [API lineage passaggi](/backend/vendite/manual/api_lineage_passaggi)
>
> **Vedi anche** — guide correlate:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — **le regole comuni a tutti i documenti**: nascita, cambio di stato, permesso sul passaggio, emissione, annullo
> * [Gestione commesse](/guide/gestione-commesse) — il livello a monte, e i presidi dell'emittente
> * [Messaggi di errore e log](/guide/Messaggi-di-Errore-e-Generazione-Log)
> * [Termini di pagamento](/guide/termini-di-pagamento) — il piano rate della fattura
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il fondo fattura visto dagli incassi
> * [Cruscotti fatturazione](/guide/cruscotti-fatturazione) — le stesse operazioni viste dall'operatore
> * [I legami della fattura e i passaggi fra documenti](/guide/legami-della-fattura) — che cosa trattiene una fattura e come si disfa, da dove viene e dove è arrivata
> * [Le righe del documento](/guide/righe-del-documento) — descrizione e note di riga dal documento alla fattura
> * [Numerazione dei documenti e codici](/guide/numerazione-documenti-e-codici) — **il motore dei registri**: la numerazione fiscale non è un meccanismo della fattura, è quello condiviso con ordini, DDT, resi e commesse
> * [Il risolutore IVA di riga](/guide/iva-risolutore-di-riga) — **la sede unica** che decide il codice IVA di una riga, e dove il plafond di un titolo si consuma davvero

---

## Introduzione

Il processo di fatturazione è stato ristrutturato.

Modello attuale:

1. Le sorgenti business NON alimentano direttamente `attivita_fatturabili`.
2. Tutte le sorgenti passano da `commesse` / `commesse_attivita`.
3. Le righe commessa idonee vengono emesse in `attivita_fatturabili` tramite funzioni dedicate.
4. La pipeline fatturazione a lotti opera poi su `attivita_fatturabili` per produrre ed emettere le fatture.

In sintesi: la commessa è il livello di governo operativo prima della fatturazione fiscale.

---

## Architettura logica

```mermaid
flowchart TD
  A[Sorgenti: preventivi ordini contratti ddt consumi] --> B[Push commesse]
  B --> C[vendite.commesse]
  C --> D[vendite.commesse_attivita]
  D --> E[Emissione da commessa]
  E --> F[vendite.attivita_fatturabili]
  F --> G[Pipeline fatturazione lotti]
  G --> H[vendite.fatture_righe]
  G --> I[vendite.fatture]
  I --> L[DEFINITIVA numerazione]
  L --> M[INVIATA SDI output]
```

### Ruolo dei layer

Il processo è suddiviso su tre layer con responsabilità distinte:

| Layer             | Responsabile                                                   | Esempi                                                                              |
| ----------------- | -------------------------------------------------------------- | ----------------------------------------------------------------------------------- |
| **PostgreSQL**    | Stato, regole di dominio, vincoli, log funzionali              | `fn_get_or_create_commessa`, `fn_lotto_proietta_stato_step`, trigger append-only    |
| **Python/Django** | Orchestrazione, sequencing, fan-out, gestione errori, API REST | `CommessaPushOrchestrator`, `LottoPipelineRunner`, `PipelineStepExecutor`           |
| **API REST**      | Esposizione endpoint, validazione input, idempotenza request   | `/api/v1/vendite/pipeline/run/`, `/api/v1/vendite/commesse/push/run/`               |

Principio generale: il database è l'autorità su stato e regole; Python orchestra il flusso e gestisce le eccezioni; l'API espone e protegge.

### Componenti Python principali

```text
apps/vendite/
  api/views.py                         # Endpoint REST
  services/
    pipeline_service.py                # Entrypoint facade (run_lotto_pipeline)
    pipeline_runner.py                 # LottoPipelineRunner — orchestratore pipeline lotti
    pipeline_step_executor.py          # PipelineStepExecutor — esecuzione singolo step
    pipeline_error_logger.py           # PipelineErrorLogger — dual-log (error_log + dominio)
    commesse_push_orchestrator.py      # CommessaPushOrchestrator — fan-out push sorgenti
    commesse_source_handlers.py        # BaseSourceHandler + handler concreti per sorgente
    lotto_segnalazioni_service.py      # Valutazione segnalazioni blocco lotto
  db/
    pipeline_repository.py             # Repository DB pipeline (stato, log, event_log)
    commesse_repository.py             # Repository DB commesse (CRUD, push log, event_log)
```

---

## Schema ER (minimale)

```mermaid
erDiagram
  COMMESSE ||--o{ COMMESSE_ATTIVITA : "commesse.id = commesse_attivita.commessa_id"
  COMMESSE ||--o{ COMMESSE_SORGENTI : "commesse.id = commesse_sorgenti.commessa_id"
  COMMESSE ||--o{ ATTIVITA_FATTURABILI : "commesse.id = attivita_fatturabili.commessa_id"
  COMMESSE_ATTIVITA ||--o{ ATTIVITA_FATTURABILI : "commesse_attivita.id = attivita_fatturabili.commessa_attivita_id"

  COMMESSE {
    bigint id PK
    bigint stato_commessa_id FK
  }
  COMMESSE_ATTIVITA {
    bigint id PK
    bigint commessa_id FK
    varchar segment_key
  }
  COMMESSE_SORGENTI {
    bigint id PK
    bigint commessa_id FK
    bigint sorgente_tipo_id
    bigint sorgente_id
    uuid sorgente_uid
    bigint sorgente_riga
  }
  ATTIVITA_FATTURABILI {
    bigint id PK
    bigint commessa_id FK
    bigint commessa_attivita_id FK "unica"
  }
```

---

## Tabelle core

### Livello commessa

* [vendite.commesse](/dbzero/vendite/tabelle/commesse)
* [vendite.stati_commessa](/dbzero/vendite/tabelle/stati_commessa)
* [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita)
* [vendite.commesse_sorgenti](/dbzero/vendite/tabelle/commesse_sorgenti)
* [vendite.commesse_push_log](/dbzero/vendite/tabelle/commesse_push_log)

### Livello fatturazione

* [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili)
* [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti)
* [vendite.fatture](/dbzero/vendite/tabelle/fatture)
* [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe)
* [vendite.fatture_riepiloghi_iva](/dbzero/vendite/tabelle/fatture_riepiloghi_iva)
* [vendite.fatture_scadenze](/dbzero/vendite/tabelle/fatture_scadenze)

---

## Fase 1 - Push sorgenti su commesse

Scopo: costruire/aggiornare le commesse e le relative righe tecniche da emettere.

### Orchestrazione push (Python)

L'ingestione è gestita da `CommessaPushOrchestrator` che:

1. Acquisisce un advisory lock PostgreSQL per evitare run concorrenti.
2. Esegue in sequenza gli handler registrati (uno per sorgente: preventivi, ordini, consumi, ...).
3. Isola gli errori per handler: un fallimento non blocca gli altri.
4. Registra il giro in `commesse_push_log`: la riga si apre all'avvio e si chiude con l'esito.

Ogni handler (`BaseSourceHandler`) implementa:

* `fetch_pushable_rows()` — recupera righe sorgente da sincronizzare
* `_expand_rows()` — trasforma una riga sorgente in una o più righe commessa
* `_process_rows()` — risolve/crea commessa, linka sorgente, batch upsert righe

Che cosa c'è da mandare lo dice il database, con una funzione per sorgente: preventivi, ordini, DDT, contratti e consumi. Ognuna
decide quali righe sono pronte e salta quelle già mandate. A invio riuscito le righe appena mandate si approvano e la commessa
diventa emittibile, in un passo solo (`fn_rendi_commessa_emittibile`).

### Funzioni DB

* Le righe da mandare, per sorgente: [preventivi](/dbzero/vendite/funzioni/fn_list_preventivi_da_pushare) ·
  [ordini](/dbzero/vendite/funzioni/fn_list_ordini_da_pushare) · [DDT](/dbzero/vendite/funzioni/fn_list_ddt_da_pushare) ·
  [contratti](/dbzero/vendite/funzioni/fn_list_contratti_da_pushare) · [consumi](/dbzero/vendite/funzioni/fn_list_consumi_da_pushare)
* [vendite.fn_get_or_create_commessa](/dbzero/vendite/funzioni/fn_get_or_create_commessa)
* [vendite.fn_upsert_commessa_attivita](/dbzero/vendite/funzioni/fn_upsert_commessa_attivita)
* [vendite.fn_batch_upsert_commessa_attivita](/dbzero/vendite/funzioni/fn_batch_upsert_commessa_attivita)
* [vendite.fn_link_commessa_sorgente](/dbzero/vendite/funzioni/fn_link_commessa_sorgente)
* [vendite.fn_rendi_commessa_emittibile](/dbzero/vendite/funzioni/fn_rendi_commessa_emittibile)
* [vendite.fn_start_commessa_push_run](/dbzero/vendite/funzioni/fn_start_commessa_push_run) · [vendite.fn_close_commessa_push_run](/dbzero/vendite/funzioni/fn_close_commessa_push_run)
* [API run_commesse_push](/backend/vendite/manual/api_run_commesse_push)

### Regole principali

* match/creazione commessa su perimetro BA/utility/policy/emittente/competenza;
* idempotenza riga su `(commessa_id, segment_key)`;
* batch upsert: N righe in una singola chiamata DB per performance;
* validazioni forti su quantità, prezzo e stato commessa modificabile;
* nessun bypass diretto sorgente -> `attivita_fatturabili`.

### ⭐ L'emittente della commessa non si passa: si deriva

L'emittente della commessa **si ricava dal cliente**, sempre, e da nessun'altra
parte. Chi spinge un documento non lo dichiara: se lo dichiarasse uguale sarebbe
ridondante, se lo dichiarasse diverso verrebbe respinto — e per questo il
parametro è stato **tolto dalla firma** di `fn_get_or_create_commessa`.

⛔ **Non è un dettaglio di comodo.** Quella colonna è la chiave con cui il
sistema decide chi vede la commessa: la row security della tabella, il filtro
del cruscotto competenza e il giornale degli eventi ci si appoggiano tutti.
Con l'emittente sbagliato — o vuoto — la commessa non compariva sbagliata:
**spariva**. Il lavoro restava nel database, non lo vedeva nessuno e non veniva
mai fatturato.

⚠️ E una commessa **non può aggregare due emittenti**: è l'emittente a decidere
su quale registro la fattura verrà numerata, quindi documenti di emittenti
diversi nella stessa commessa renderebbero falsa quella scelta per una parte
delle righe. Il controllo sta sul collegamento della sorgente.

⇒ Dettaglio completo, con i tre presidi:
[gestione commesse § Di chi è una commessa](/guide/gestione-commesse).

### ⚠️ E a monte: il cliente non cambia emittente dopo il primo documento

La fattura è emessa dall'**azienda del suo cliente**: `emittente_soggetto_ruolo_id`
è quello che il billing account risolve, e una fattura scritta o corretta con
un'altra azienda è respinta (`script.trgfn_doc_guard_emittente_ba`,
`E_DOC_EMITTENTE_BA_INCOERENTE`), come ordini, DDT, commesse e gli altri
documenti di vendita. La fattura poi **congela** chi l'ha emessa
(`emittente_soggetto_ruolo_id` e `emittente_snapshot`) e non lo cambia mai.
Spostare il cliente su un altro emittente non riscriverebbe i documenti già
scritti: li lascerebbe **orfani** — visibili a chi li ha emessi, ma senza più il
cliente a cui si riferiscono.

Per questo il legame cliente → emittente si corregge solo **finché il cliente non
ha nessun documento**, di qualunque famiglia e in qualunque stato, anche una
fattura in bozza; dopo, la strada è una fornitura nuova presso l'altro
emittente. Vedi
[generazione cliente § L'emittente del cliente](/guide/generazione-cliente).

### Il reseller della fattura

La fattura porta il **reseller** del billing account a cui va: è un elemento della chiave con cui le attività
finiscono sulla stessa fattura
([`vendite.fn_build_fattura_key`](/dbzero/vendite/funzioni/fn_build_fattura_key)). Due billing account con
reseller diversi hanno fatture diverse. Padre e figli hanno lo stesso reseller, quindi la fattura del padre non
mescola reseller. Come l'azienda, il reseller del cliente non cambia dopo il primo documento: vedi
[generazione cliente § Il reseller del cliente](/guide/generazione-cliente#il-reseller-del-cliente).

---

## Fase 2 - Governo stato commessa

Le operazioni sono governate da `vendite.stati_commessa`:

* `modificabile`: abilita upsert su `commesse_attivita`;
* `emittibile`: abilita discovery per emissione verso AF;
* `chiude_commessa`: impedisce riuso della commessa.

Funzioni di supporto:

* [vendite.fn_get_commessa_stato](/dbzero/vendite/funzioni/fn_get_commessa_stato)
* [vendite.fn_list_commessa_attivita](/dbzero/vendite/funzioni/fn_list_commessa_attivita)
* [vendite.fn_list_commesse_emittibili](/dbzero/vendite/funzioni/fn_list_commesse_emittibili)

---

## Snapshot pricing su commessa e propagazione ad AF

Le righe `commesse_attivita` portano con sé lo **snapshot del prezzo** calcolato al push dal resolver v5. Questa sezione copre la parte prezzi del modello fatturazione; per il dettaglio del calcolo, dei 3 stadi (promo/contratto/categoria) e delle autorizzazioni L1/L2/L3 vedere la [guida Gestione Listini e Pricing](/guide/gestione-listini).

### Campi pricing rilevanti

Oltre a quantità, UOM e competenza, la riga `vendite.commesse_attivita` include:

Snapshot resolver (calcolato al push):

* `prezzo_snapshot` — prezzo corrente della riga
* `prezzo_base_snapshot` — prezzo base di listino prima della variazione
* `origine_prezzo` — una delle origini dell'elenco unico (`vendite.fn_origine_prezzo_ammessa`): quelle del resolver (`PROMO`, `CONTRATTO_OVERRIDE`, `CONTRATTO_AGGIUNTA`, `CONTRATTO_LISTINO`, `LISTINO_BUNDLE`, `CATEGORIA`), `MANUALE` e `COMPONENTI`
* `tipo_variazione_applicata` + `valore_variazione_applicata`
* `listino_versione_id`, `listino_riga_id` — FK alla riga di listino usata
* `promo_id`, `contratto_id`, `categoria_cliente_id_snapshot`, `classe_utenza_id_snapshot` — FK congelate al momento del calcolo

Flag operativi post-resolver:

* `prezzo_bloccato` — se `TRUE`, il prezzo non si riallinea. Lo accende un override manuale, ma anche il documento da cui la
  riga arriva: un ordine sempre, un DDT o un contratto quando la riga ha un prezzo, un preventivo insieme al flag di
  fatturazione immediata
* `prezzo_da_riallineare` — flag di segnalazione per dashboard "prezzi da riallineare"
* `pricing_mode` — predisposizione futura (`FIXED`, `FORMULA`, `SCAGLIONI`); oggi solo `FIXED` è operativo

### Ciclo di vita post-push

Una volta sulla riga commessa, il prezzo può essere **ricalcolato, bloccato o sbloccato** tramite le operazioni dedicate del servizio vendite (vedi [guida listini §7](/guide/gestione-listini#7-ciclo-di-vita-del-prezzo-sulla-riga-commessa)):

* `POST .../attivita/<id>/riallinea-prezzo/` — ricalcola dal resolver; guardia su cambio versione listino; errore se `prezzo_bloccato=TRUE`
* `POST .../attivita/<id>/variazione-prezzo-eccezionale/` — override manuale con motivo obbligatorio; imposta `prezzo_bloccato=TRUE`
* `POST .../attivita/<id>/sblocca-prezzo/` — rimuove il blocco e ricalcola dal resolver

Tutte queste operazioni sono ammesse solo su commesse `modificabile` e righe non ancora fatturate.

### Propagazione a `attivita_fatturabili`

All'emissione (`fn_emit_attivita_fatturabili_da_commessa`) i campi snapshot e `prezzo_bloccato` vengono propagati sulla riga AF. Conseguenze operative:

* i task pipeline fatturazione **rispettano** `prezzo_bloccato=TRUE`: un prezzo bloccato non viene riscritto da eventuali ricalcoli massivi in fase di lotto;
* lo snapshot resolver resta tracciabile fino a `fatture_righe`, utile per audit e contestazioni (origine prezzo, FK listino/contratto/promo, variazione applicata).

---

## Fase 3 - Emissione da commessa a attivita_fatturabili

Scopo: trasferire le righe `commesse_attivita` idonee in `attivita_fatturabili`.

### Orchestrazione emissione (Python)

L'emissione non è un job autonomo: è un **task pipeline** eseguito come primo
step del lotto (tipicamente DRAFT), gestito da `PipelineStepExecutor`:

1. Il task `pull_attivita_da_commessa_default` viene invocato dal runner.
2. L'executor chiama `commesse_repository.list_commesse_emittibili()` per scoprire
   le commesse pronte nel perimetro del lotto (competenza, utility, BA, emittente).
3. Per ogni commessa trovata chiama `commesse_repository.emit_attivita_fatturabili()`.
4. La funzione SQL sottostante trasferisce le righe e restituisce contatori
   (`inserted_rows`, `updated_rows`, `skipped_rows`).

Componenti Python:

| Componente   | File                                                                   | Ruolo                                              |
| ------------ | ---------------------------------------------------------------------- | -------------------------------------------------- |
| Task handler | `pipeline_step_executor.py` (`_handle_pull_attivita_da_commessa_task`) | Orchestrazione discovery + emit per lotto          |
| Discovery    | `commesse_repository.py` (`list_commesse_emittibili`)                  | Trova commesse pronte per emissione                |
| Emit wrapper | `commesse_repository.py` (`emit_attivita_fatturabili`)                 | Wrappa la fn SQL, restituisce `CommessaEmitResult` |

### Funzioni DB emissione

* [vendite.fn_emit_attivita_fatturabili_da_commessa](/dbzero/vendite/funzioni/fn_emit_attivita_fatturabili_da_commessa)
* [vendite.fn_list_commesse_emittibili](/dbzero/vendite/funzioni/fn_list_commesse_emittibili)

### Regole emissione

* ogni AF nasce da **una** riga di commessa e la punta con una FK vera (`commessa_attivita_id`):
  la provenienza dell'AF è quella della riga di commessa, e l'AF non ha colonne di sorgente sue;
* idempotenza sulla riga di commessa: una riga di commessa produce al più un'AF
  (`uq_attivita_fatturabili_commessa_attivita`);
* blocco aggiornamento se la riga AF risulta già fatturata;
* aggiornamento stato righe commessa emesse (`stato_emissione = EMESSA`);
* ogni AF porta il **marchio del giro** che l'ha prelevata (`emit_batch_id`, uguale al marchio del lotto): la selezione del
  lotto prende le sole AF col suo marchio, e un rilancio riprende le proprie;
* una riga trattenuta da un **altro** lotto ancora in gioco non si preleva; quella trattenuta soltanto dal lotto che sta girando sì;
* se il giro è **mirato** ai gruppi fatturabili scelti dall'operatore, si prelevano solo le righe di quei gruppi (vedi
  *Fatturare un documento preciso*);
* supporto `dry_run` e filtro `only_approved` sulla funzione SQL.

---

## Fase 4 - Pipeline fatturazione a lotti

Dopo la fase commesse, la fatturazione resta governata dal dominio lotti.

### Orchestrazione pipeline (Python)

Il flusso è orchestrato da `LottoPipelineRunner`:

1. Risolve o crea il lotto (`get_or_create_lotto`).
2. Verifica precondizioni: lotto non già in esecuzione, nessuna segnalazione critica attiva.
3. Imposta stato `IN_ESECUZIONE` e emette `PIPELINE_STARTED` su `event_log`.
4. Esegue un singolo step per run (modalità operativa: avanzamento incrementale).
5. Per ogni step: aggiorna stato doc, logga fase, delega a `PipelineStepExecutor`, emette `STEP_COMPLETED`.
6. Se tutti gli step completano: stato `COMPLETATO`, emette `PIPELINE_COMPLETED`.
7. In caso di errore: stato `ERRORE`, dual-log (`error_log` tecnico + `event_log` di dominio), emette `PIPELINE_ERROR`.

Componenti:

* `LottoPipelineRunner` — orchestra il flusso, gestisce retry/rerun su lotti in errore.
* `PipelineStepExecutor` — esegue il singolo step con risoluzione task da registry.
* `PipelineErrorLogger` — dual-log: errore tecnico su `dbops.error_log` + log funzionale su tabelle dominio.
* `LottoSegnalazioniService` — valuta se il lotto ha segnalazioni bloccanti prima dell'avanzamento.

### Modello lotti (visione sintetica)

1. Un lotto (`fatturazione_lotti`) definisce perimetro operativo (competenza, utility, tipo documento, BA/emittente).
2. Gli step sono configurati in `fatturazione_pipeline` e risolti con fallback su `tipo_lotto`, `utility_id`, `tipo_doc_fiscale_id`.
3. Il runner esegue i task di step e traccia i tentativi in `fatturazione_lotti_task_runs`.
4. Le fatture generate sono collegate al lotto tramite `fatturazione_lotti_fatture`.

### Schema ER (pipeline lotti)

> ℹ️ Le attività fatturabili non hanno un lotto proprio: il raggruppamento avviene
> solo a livello `fatturazione_lotti`.

```mermaid
erDiagram
  ATTIVITA_FATTURABILI }o--|| COMMESSE_ATTIVITA : "commessa_attivita_id"
  FATTURAZIONE_LOTTI ||--o{ FATTURAZIONE_LOTTI_FATTURE : "lotto_id"
  FATTURE ||--o{ FATTURAZIONE_LOTTI_FATTURE : "fattura_id"
  FATTURAZIONE_PIPELINE ||--o{ FATTURAZIONE_LOTTI_TASK_RUNS : "pipeline_id"
  FATTURAZIONE_LOTTI ||--o{ FATTURAZIONE_LOTTI_TASK_RUNS : "lotto_id"

  COMMESSE_ATTIVITA {
    bigint id PK
    bigint commessa_id FK
    varchar segment_key
    varchar stato_emissione
  }
  ATTIVITA_FATTURABILI {
    bigint id PK
    bigint commessa_id FK
    bigint commessa_attivita_id FK
    bigint fattura_riga_id FK
    varchar stato_esecuzione
  }
  FATTURAZIONE_LOTTI {
    bigint id PK
    varchar tipo_lotto
    bigint stato_doc_fiscale_id FK
    varchar stato_lotto
  }
  FATTURAZIONE_PIPELINE {
    bigint id PK
    varchar tipo_lotto
    bigint stato_doc_fiscale_id FK
    jsonb processi
    jsonb rollback
  }
  FATTURAZIONE_LOTTI_TASK_RUNS {
    bigint id PK
    bigint lotto_id FK
    bigint pipeline_id FK
    varchar task_code
    smallint tentativo
    varchar task_stato
  }
  FATTURAZIONE_LOTTI_FATTURE {
    bigint id PK
    bigint lotto_id FK
    bigint fattura_id FK
  }
  FATTURE {
    bigint id PK
  }
```

### Tabelle core del modello lotti

* [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti)
* [vendite.fatturazione_pipeline](/dbzero/vendite/tabelle/fatturazione_pipeline)
* [vendite.fatturazione_lotti_task_runs](/dbzero/vendite/tabelle/fatturazione_lotti_task_runs)
* [vendite.fatturazione_pipeline_task_policy](/dbzero/vendite/tabelle/fatturazione_pipeline_task_policy)
* [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture)
* [vendite.fatturazione_lotti_gruppi](/dbzero/vendite/tabelle/fatturazione_lotti_gruppi) — il **perimetro** di un giro mirato: quali
  documenti il lotto deve lavorare. Nessuna riga vuol dire nessuna restrizione
* [vendite.fatturazione_lotti_esiti](/dbzero/vendite/tabelle/fatturazione_lotti_esiti) — **com'è andato** ogni documento nel lotto. Lo
  stato `ESCLUSO` dice che il documento è uscito dal giro, con chi, quando e perché
* [vendite.fatturazione_lotti_log](/dbzero/vendite/tabelle/fatturazione_lotti_log) — le segnalazioni del lotto: quelle critiche lo fermano

### Funzioni chiave pipeline lotti

* [vendite.fn_resolve_fatturazione_pipeline_step](/dbzero/vendite/funzioni/fn_resolve_fatturazione_pipeline_step)
* [vendite.fn_list_fatturazione_pipeline_steps](/dbzero/vendite/funzioni/fn_list_fatturazione_pipeline_steps)
* [vendite.fn_lotto_proietta_stato_step](/dbzero/vendite/funzioni/fn_lotto_proietta_stato_step)
* [vendite.fn_cambia_stato_lotto](/dbzero/vendite/funzioni/fn_cambia_stato_lotto)
* [vendite.fn_fattura_proietta_stato](/dbzero/vendite/funzioni/fn_fattura_proietta_stato)
* [backend.execute_pipeline_step](/backend/vendite/funzioni/fn_execute_pipeline_step)
* [backend.run_lotto_pipeline](/backend/vendite/funzioni/run_lotto_pipeline)
* [vendite.fn_start_lotto_task_run](/dbzero/vendite/funzioni/fn_start_lotto_task_run)
* [vendite.fn_complete_lotto_task_run](/dbzero/vendite/funzioni/fn_complete_lotto_task_run)
* [vendite.fn_fail_lotto_task_run](/dbzero/vendite/funzioni/fn_fail_lotto_task_run)
* [vendite.fn_cancel_lotto_task_run](/dbzero/vendite/funzioni/fn_cancel_lotto_task_run)
* [vendite.fn_list_lotto_task_runs](/dbzero/vendite/funzioni/fn_list_lotto_task_runs)

### Step operativi tipici (massivo)

1. DRAFT: selezione/preparazione delle attività da fatturare.
2. EMESSA: generazione documento e task pre-fiscali.
3. DEFINITIVA: numerazione documento.
4. INVIATA: preparazione/invio su canale esterno (es. SDI).

### Stato documentale della fattura: segue lo step (invariante)

⭐ Le regole comuni a tutti i documenti — in che stato si nasce, chi cambia lo stato, quale permesso chiede un passaggio, l'emissione, l'annullo — stanno nel [modello del documento di vendita](/guide/modello-documento-di-vendita), che al §10 dice anche a che punto è la fattura rispetto al modello. Qui ci sono gli stati e i passaggi che sono suoi.

Lotto **e** fatture condividono `config.stati_doc_fiscale` ma con **macchine a stati
distinte** (`config.stati_doc_fiscale_transizioni`, colonne `solo_lotto` / `solo_fattura`).
Lo stato della **fattura** segue lo `stato_doc_fiscale_id` dello **step** di pipeline: a ogni
avanzamento di step le fatture del lotto vengono allineate (`fn_sync_lotto_fatture_stato`).

**Invariante (imposto dalla matrice + `trgfn_fatture_guard_stato`)**: la fattura deve passare
per **EMESSA(2) prima di DEFINITIVA(8)** — `1→2→8`, **mai** `1→8`. Semantica: non si assegna
un numero fiscale (DEFINITIVA) a una fattura di cui non si è certificata l'IVA (EMESSA).

**Entrando in EMESSA la fattura passa un cancello**, da qualunque strada ci arrivi (il verbo della
fattura o l'allineamento del lotto): i motivi di
[script.fn_check_fattura_emettibile](/dbzero/script/funzioni/fn_check_fattura_emettibile), e il primo
ferma il passaggio. Oggi sono due, in quest'ordine: il cliente è un soggetto **da verificare**, nato da
un'iscrizione e non ancora guardato da un operatore (`E_FATTURA_SOGGETTO_DA_VERIFICARE`, vedi
[Soggetti e ruoli](/guide/soggetti-e-ruoli-anagrafici#il-soggetto-da-verificare)); una riga non ha
l'aliquota IVA (`E_FATTURA_RIGA_IVA_MANCANTE`). Il primo motivo il cruscotto della competenza lo
annuncia già sulla riga da emettere ([Cruscotti fatturazione](/guide/cruscotti-fatturazione), «Quando
qualcosa si ferma»); la riga senza IVA no, perché lì le righe della fattura non ci sono ancora. La
bozza resta libera. ⚠️ Sul lotto il rifiuto di una
sola fattura ferma l'allineamento dello step.

* **MASSIVO**: la fattura fa `1→2→8→3`. Lo step EMESSA prepara il documento pre-fiscale,
  che finché non è numerato si può rifare («riporta in lavorazione») o annullare; poi
  DEFINITIVA numera.
* **GIORNALIERO**: stessa sequenza `1→2→8→3` a livello sia di lotto sia di fattura, **con gli
  stessi task** della corsia massiva. Nessuna delle due corsie ha un rollback di pipeline
  (dal 2026-11-24, ritiro di `reset_lotto_draft`).

> ⚠️ **Le due corsie EMESSA devono restare allineate, ed è un invariante presidiato.** Lo step EMESSA
> non può essere vuoto su una corsia: nessun trigger ricalcola IVA e totali dopo la nascita del
> documento, quindi una corsia attiva senza `processi` emetterebbe documenti numerati, stampati e
> inviati allo SDI **senza riepilogo IVA né totali**. Non sarebbe una corsia che calcola meno: sarebbe
> una corsia che emette documenti invalidi. Il presidio è
> `test-pipeline-processi-invariante-v1.sql`: fallisce se una tappa qualsiasi ha corsie con
> `processi` divergenti, o se una corsia attiva resta vuota.

> ⛔ **Mettere un task nei `processi` di una pipeline vuole tre sedi nello stesso giro**: il JSON
> `processi`, il registro (`dbops.pipeline_task_registry` e `pipeline_task_registry_impl`) e la
> policy ([vendite.fatturazione_pipeline_task_policy](/dbzero/vendite/tabelle/fatturazione_pipeline_task_policy)).
> `processi` è un JSON, e nessuna chiave esterna lo lega alle altre due: senza registro lo step muore
> al primo task, senza policy il task gira **senza il suo `task_run`** e nessuno solleva. Nella policy
> `annullabile` risponde a «annullare il `task_run` disfa davvero l'effetto?» e `resume_mode` a «basta
> rilanciare il task o va rifatta la sequenza?». Lo stesso presidio verifica registro e policy.

### I task dello step DRAFT (entrambe le corsie)

| #   | Task                        | Cosa fa                                                                                                                                                                                      |
| --- | --------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1   | `pull_attivita_da_commessa` | porta sulle attività fatturabili il lavoro maturato sulle commesse                                                                                                                           |
| 2   | `select_attivita`           | seleziona e **blocca** le attività che finiranno nel lotto                                                                                                                                   |
| 3   | `generate_fatture_righe`    | crea testate e righe delle fatture                                                                                                                                                           |
| 4   | `snapshot_indirizzi_lotto`  | **congela** sulla fattura ciò che il documento stamperà: gli indirizzi (`vendite.fatture_indirizzi`) e l'**intestazione fiscale** delle due parti (`emittente_snapshot`, `cliente_snapshot`) |

Sul quarto task vale la pena fermarsi, perché è ciò che rende la **ristampa
conforme**: da lì in avanti la fattura non legge più l'anagrafica: porta la
fotografia dei dati com'erano quando è nata. Cambiare l'indirizzo di un cliente
non cambia i documenti già emessi, e ristampare un PDF vecchio produce lo stesso
PDF. Il dettaglio della catena di risoluzione è in
[Gestione degli indirizzi — Gli indirizzi congelati sui documenti](/guide/gestione-degli-indirizzi).

⚠️ **Il congelamento è anche un cancello**: `trgfn_fatture_guard_uscita_draft`
impedisce a una fattura di lasciare lo stato DRAFT se le manca un indirizzo
dichiarato obbligatorio per l'ambito `FATTURA` (oggi `FATT`) o l'intestazione
fiscale di una delle due parti. Una fattura incompleta **non avanza**, invece di
arrivare alla numerazione con dei trattini al posto dell'intestazione.

⚠️ **Il task non fa fallire il lotto per una fattura difettosa**: le altre
ricevono il loro lavoro per intero, la fattura in errore resta marcata e il lotto
**non avanza** allo step successivo. Le vie d'uscita sono correggere a monte e
**rilanciare lo stesso step**, oppure togliere il documento dal lotto — vedi
*Rollback di step* più avanti in questa pagina.

### I task dello step EMESSA (entrambe le corsie)

| #   | Task                        | Cosa fa                                                                                                                                                                                                                    |
| --- | --------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1   | `genera_fondi_source_lotto` | genera i source di fondi/minimi                                                                                                                                                                                            |
| 2   | `applica_fondi_lotto`       | applica i fondi alle fatture del lotto                                                                                                                                                                                     |
| 3   | `ricalcola_iva_lotto`       | ricalcola riepiloghi IVA e totali — **produce `totale_a_pagare`**                                                                                                                                                          |
| 4   | `genera_scadenze_lotto`     | genera il **piano rate** di ogni fattura (`vendite.fatture_scadenze`), applicando il termine risolto dalla catena documento → commessa → cliente → *unica rata* — vedi [Termini di pagamento](/guide/termini-di-pagamento) |

⚠️ **L'ordine 3 → 4 non è negoziabile**: la base di ripartizione delle rate è `totale_a_pagare`,
che prima del ricalcolo non esiste. Invertirli farebbe sollevare `E_SCADENZE_BASE_NON_PRONTA` su
**ogni** fattura del lotto — un giro interamente rosso che sembra un difetto dei dati mentre è
una riga di configurazione girata. L'ordine è sorvegliato due volte: da
`_TASK_ORDER_DEPENDENCIES` in `pipeline_step_executor.py` (che rifiuta la sequenza invertita
prima che il primo task scriva) e dal pgTAP sull'invariante (che impedisce al seed sbagliato di
nascere).

Il passo 4 rifà il piano da capo. Se una rata è già citata da un incasso, registrato o ancora in una
distinta, il piano di quella fattura non si può rifare (`E_SCADENZE_RATE_IMPEGNATE`): l'errore resta nel
suo registro, e il giro prosegue con le altre. Che cosa fare è in
[Termini di pagamento](/guide/termini-di-pagamento).

**Il piano si rifà una seconda volta se il plafond non basta.** Lo step DEFINITIVA, prima di numerare, consuma il
plafond dei titoli IVA. Se una riga passa così all'aliquota ordinaria, lo stesso passo rifà riepilogo IVA, totali e
rate di quella fattura. Qui una rata già citata da un incasso **ferma il lotto**, e il plafond non risulta consumato.
Vedi [Il risolutore IVA di riga](/guide/iva-risolutore-di-riga).

> Rollback: ammesso solo da stati **pre-fiscali** (DRAFT/EMESSA). `fn_annulla_lotto_da_draft`
> **cancella** le fatture pre-fiscali del lotto (non numerate); le fiscali (DEFINITIVA in poi)
> sono rifiutate. Fa eccezione la fattura passata da un recupero dei numeri e già stampata: esce
> dal lotto, vuota, e non si cancella.

### La fattura minima: le soglie, e il fondo che la riporta

Una fattura di pochi euro costa più incassarla che aspettare la prossima. Per questo ogni azienda può
fissare, per ciascuna utility, **due soglie** (`minimo_soglia_min` e `minimo_soglia_max`). Sono i due capi di
un intervallo, estremi compresi, che di solito **contiene lo zero**. Per esempio da −500 a +10 euro:

| Totale a pagare | Che cosa succede |
| --- | --- |
| sopra la soglia massima (per esempio 80) | si incassa normalmente |
| fra zero e la massima (per esempio 6) | troppo poco per incassarlo da solo: passa alla fattura successiva, **a debito** del cliente |
| fra la minima e zero (per esempio −30) | credito troppo piccolo per un rimborso: passa alla fattura successiva, **a credito** |
| sotto la minima (per esempio −700) | credito da rimborsare: non nasce nessun fondo, e il rimborso si registra dalla distinta, sulla rata negativa |

* Le soglie si scrivono **tutte e due o nessuna**, e non c'è un valore di sistema. Senza soglie l'azienda
  non ha fattura minima per quell'utility.
* Se una fattura è «di minimo» si decide a ogni ricalcolo dei totali, sul totale a pagare di quel momento.
* Il fondo nasce solo da una fattura **definitiva**, e una volta nato non insegue più il totale. Lo applica
  alla fattura successiva lo step EMESSA, coi suoi primi due task.

⚠️ **Che cosa oggi non copre.** Nessun elenco mostra i crediti sotto la soglia minima ancora da rimborsare:
l'elenco delle eccedenze contiene solo i documenti incassati, o rimborsati, più del dovuto.

Il resto della vita del fondo è in [Gestione dei pagamenti](/guide/gestione-dei-pagamenti); che cosa ne fa il
ritorno del lotto in bozza è nel capitolo qui sotto.

Per chi sviluppa: le soglie stanno in
[anagrafiche.emittenti_fiscali_utilities](/dbzero/anagrafiche/tabelle/emittenti_fiscali_utilities), il flag
`minimo` lo scrive [vendite.fn_ricalcola_totali_fattura](/dbzero/vendite/funzioni/fn_ricalcola_totali_fattura),
e la regola di che cosa diventa fondo sta in
[vendite.fn_fondo_fattura_proponibile](/dbzero/vendite/funzioni/fn_fondo_fattura_proponibile).

### Rollback di step (`fatturazione_pipeline.rollback`)

Ogni riga di `fatturazione_pipeline` ha due array JSONB paralleli:

* **`processi`** — task da eseguire in avanzamento (forward);
* **`rollback`** — task da eseguire quando il lotto torna a questo step (cleanup).

La fn SQL `fn_resolve_fatturazione_pipeline_step(p_rollback => true)` restituisce
i task di rollback al posto di quelli forward. Il `PipelineStepExecutor` chiama
`get_step_processes(rollback=True)` e li esegue con lo stesso meccanismo dei task normali.

**Quando scatta il rollback:**

Il rollback automatico gira solo su un rerun dopo un errore, e solo se la funzione
`vendite.fn_check_rollback_step_automatico` lo ammette per quello step. Lo ammette quando
valgono tre cose:

* la corsia lo accende: la colonna `auto_step_rollback` della pipeline è vera. È una
  proprietà della corsia, non della singola richiesta di run, e la chiave omonima nel
  `meta` è rifiutata;
* il rollback ha almeno un task;
* ogni suo task è registrato e attivo in `dbops.pipeline_task_registry` e **non è
  distruttivo**. Un task distruttivo (`distruttivo`, sul registro: cancella o annulla dati
  che un rilancio non ricostruisce) non parte mai da solo. Un task spento o che il registro
  non conosce chiude il rollback automatico allo stesso modo: «non so che cosa fa» non vuol
  dire «innocuo».

Altrimenti il rollback resta eseguibile solo su richiesta esplicita. Non scatta mai
spontaneamente su errore: un errore lascia il lotto in stato `ERRORE` e serve un rerun
esplicito. Le uscite dell'operatore non passano dal rollback della pipeline: sono verbi
chiamati dall'endpoint (sotto).

**Il seed di oggi (corsia MASSIVO):**

| Step   | `processi`                                                                                           | `rollback`     |
| ------ | ---------------------------------------------------------------------------------------------------- | -------------- |
| DRAFT  | `pull_attivita_da_commessa`, `select_attivita`, `generate_fatture_righe`, `snapshot_indirizzi_lotto` | `[]` (nessuno) |
| EMESSA | `genera_fondi_source_lotto`, `applica_fondi_lotto`, `ricalcola_iva_lotto`, `genera_scadenze_lotto`   | `[]` (nessuno) |

Nessuna pipeline del seed ha oggi un rollback. Il task `reset_lotto_draft`, che era il
rollback di EMESSA sulla corsia massiva, è stato **ritirato il 2026-11-24**: nessun
percorso lo eseguiva, perché l'auto-rollback lo escludeva per nome. Un task nominato nel
`rollback` deve essere registrato e avere la sua policy, come quelli dei `processi`: lo
verifica `test-pipeline-processi-invariante-v1.sql` (test 8 e 9).

Se un lotto pre-fiscale va abbandonato, l'operatore lo **annulla** col verbo
`vendite.fn_annulla_lotto_da_draft` (`POST /lotti/<id>/reset-draft/`). Il verbo
ripristina i fondi delle fatture sorgente, cancella le righe IVA e i totali dello step
forward, **e poi cancella le fatture e chiude il lotto**. Non è un rollback reversibile:
è una demolizione.

> ⚠️ **L'annullo non riporta il lotto a DRAFT: lo ANNULLA.**
> L'URL (`reset-draft`) inganna. Cosa fa davvero, nell'ordine:
>
> 1. **pretende il lotto già in DRAFT** (guard *«rollback solo se DRAFT»*): il ritorno
>    EMESSA→DRAFT lo fa il rerun dello step, *prima*; il task non lo esegue.
> 2. **ripristina i fondi** delle fatture sorgente (`fn_reset_fondi_fattura`) — vedi
>    il caveat sotto.
> 3. **cancella fisicamente** riepiloghi IVA, righe, log, note e **le fatture stesse**.
>    Una sola eccezione, la fattura **recuperata e già stampata**: vedi sotto,
>    «La fattura recuperata esce dal lotto».
> 4. **sblocca le righe** di `attivita_fatturabili` (`fattura_riga_id` → NULL,
>    `fatturato` → false, lock rimosso): sopravvivono e restano pronte.
> 5. **chiude il lotto**: `stato_doc_fiscale` = ANNULLATA (dal verbo del lotto,
>    `fn_cambia_stato_lotto`), `stato_operativo` = CHIUSO. ⛔ **`stato_lotto` non si
>    tocca**: è lo stato del job e racconta **com'è andata la corsa**, non dov'è il
>    documento. Un lotto andato in ERRORE e poi annullato resta ERRORE *e* ANNULLATA:
>    due fatti veri, non una contraddizione. Scrivergli COMPLETATO direbbe «la corsa è
>    andata bene» di un giro fallito o interrotto, e la matrice del job
>    (`config.transizioni_stati_lotto_job`) quel passaggio da ERRORE non lo ammette.
>
> **Quel lotto è morto.** Per rifatturare serve un **lotto nuovo**, che ripescherà le
> stesse righe `attivita_fatturabili` rimaste libere. Con **questo** verbo il lotto non
> si "riapre e si corregge": si demolisce e si rifà — per riaprirlo c'è la sorella
> descritta qui sotto.
>
> ⚠️ **E il «ripristino» dei fondi non è integrale — né è un ripristino.**
> `fn_reset_fondi_fattura` **cancella** l'atto di fondo che non è stato eseguito,
> invece di riaprirlo: un atto mai eseguito è una *proposta*, e il giro successivo
> ne fa una nuova, letta sul residuo di adesso.
> Restano fuori **quattro** casi. Il ripristino li segnala e prosegue, ma
> il fondo resta attaccato alla fattura: quando la pulizia arriva a
> **cancellare la fattura**, il database lo rifiuta e l'intera uscita dal
> lotto torna indietro. ⚠️ L'errore è quello tecnico del vincolo, non una
> frase per l'operatore; e gli avvisi qui sotto, scritti nel diario della
> fattura (`vendite.fatture_log`), non restano, perché il diario va via con
> lei o torna indietro col resto. Fa eccezione l'ultimo caso: il fondo nato da una
> sistemazione lo ferma prima il controllo dei legami, con una frase sua
> (`E_FATTURE_LEGAMI_FERMANO`).
>
> | Che cosa trova | Che cosa fa il ripristino | Avviso |
> | --- | --- | --- |
> | il trasferimento è **già stato registrato** (l'atto è `ESEGUITO`) | non lo tocca | `W_FONDO_ESEGUITO_NON_RESETTABILE` |
> | la riga sta in una distinta contabile **chiusa** (denaro mai registrato) | marca l'atto `ANNULLATO` con la ragione sul dato | `W_FONDO_MINIMO_NON_RIPRISTINABILE` |
> | ⭐ la fattura che ha **ricevuto** il fondo ha superato la soglia di congelamento fiscale | non lo tocca: cancellarlo cambierebbe un documento ormai definitivo | `W_FONDO_FIGLIA_CONGELATA` |
> | ⭐ l'atto è nato da una **sistemazione**, che lo trattiene | lo salta: si disfa annullando quella sistemazione, non da qui | `W_FONDO_TRATTENUTO_DA_SISTEMAZIONE` |
>
> ⭐ **E i quattro motivi non sono scritti dentro il reset**: stanno in
> `vendite.fn_check_fondo_cancellabile`, il predicato che il reset e il gesto
> manuale dell'operatore **condividono**. È il motivo per cui le due strade non
> possono divergere: *un fondo che il reset non tocca è lo stesso fondo che una
> persona non può cancellare, e per la stessa ragione.*
>
> ⚠️ **I primi due messaggi non dicono la stessa cosa**: il primo che il
> trasferimento è già registrato, il secondo che la distinta contabile è
> chiusa, cioè che il denaro *non* è stato registrato.
>
> ⭐ **La sorella che il nome vecchio prometteva** è `fn_riporta_lotto_a_draft`
> (verbo «Riporta in lavorazione»). Fa la stessa
> demolizione delle fatture pre-fiscali, ma **non chiude il lotto**: lo riporta a
> DRAFT con `stato_operativo` APERTO e `riaperto_il` valorizzato, e al giro
> successivo le fatture si **rigenerano** nello stesso lotto. Vale per MASSIVO
> **e** GIORNALIERO, su lotti DRAFT o EMESSA, e rifiuta se anche una sola fattura
> è già numerata.
>
> ⚠️ **Chiude ad ANNULLATO tutti i task-run attivi del lotto**, e non è un
> dettaglio di pulizia: `fn_resolve_lotto_task_execution_mode` legge l'ultimo
> task-run e su COMPLETATO risponde SKIP — senza quel passo il lotto riaperto
> rilancerebbe **a vuoto**, senza errori e senza corse nuove. Le corse non si
> cancellano: si chiudono con esito, e il giro nuovo apre `tentativo = MAX+1`.
>
> **Le tre vie d'uscita, in una riga**: *riporta in lavorazione* (il lotto resta e
> si rifà), *annulla lotto* (il lotto muore, serve un lotto nuovo), *elimina
> fattura dal lotto* (una sola fattura, il lotto prosegue). Lato operatore:
> [Cruscotti fatturazione §7.6](/guide/cruscotti-fatturazione).

**La fattura recuperata esce dal lotto.** Una fattura passata da un [recupero dei numeri](#recuperare-i-numeri-di-fatture-non-inviate)
tiene i PDF già stampati, segnati come superati: sono la traccia di un documento che può essere già uscito, e finché ci
sono la fattura non si cancella. Annullando il lotto, quella fattura si **svuota ed esce dal lotto**: resta in bozza,
senza numero, fuori da ogni lotto, e le sue attività tornano libere. Le altre fatture si cancellano come sempre, e il
lotto annullato resta vuoto. Nel giornale del lotto c'è `LOTTO_TESTATE_SGANCIATE`.

Vale solo se il PDF superato è **l'unica** cosa che la ferma. Un incasso, un consumo di plafond, o una stampa nuova fatta
dopo il recupero fermano l'annullo come prima.

Le altre due vie seguono la stessa regola, ognuna a modo suo. **Riporta in lavorazione** svuota quella fattura e la
**lascia nel lotto**, perché il lotto resta vivo: la rigenerazione la riempie di nuovo. **Togli la fattura dal lotto** la
svuota e la fa **uscire**, come l'annullo; se però nel lotto c'è una sua nota di credito, si ferma. **Escludi il
documento dal giro** toglie le bozze del documento con lo stesso gesto, e quindi con la stessa regola: il suo esito dice
quante si sono cancellate e quante sono uscite vuote.

**Vincoli:**

* L'annullo pretende il lotto già in **DRAFT**; le **fatture** del lotto possono
  essere DRAFT o EMESSA (pre-fiscali), altrimenti la fn rifiuta.
  ⚠️ Il vincolo **vale per entrambe le corsie**: anche un giro GIORNALIERO
  interrotto deve poter tornare indietro. Chi trova documentazione che lo dà per
  vivo solo sul MASSIVO sta leggendo una versione precedente.
* Dopo la DEFINITIVA (numerazione fiscale) il rollback globale non è più possibile;
  il sistema usa resume per fattura.
* Una **fattura non torna a DRAFT** per mano dell'operatore: si può solo **cancellare**, dal
  reset. Ce la riportano, mentre lavorano, il recupero dei numeri e le tre vie d'uscita quando
  una fattura recuperata si svuota. Le loro righe della matrice `config.stati_doc_fiscale_transizioni`
  non hanno un pulsante.
* L'annullo non gira mai da solo, perché è distruttivo: serve una richiesta esplicita
  (`POST /lotti/<id>/reset-draft/`). Fino al 2026-11-24 era anche il task di rollback
  `reset_lotto_draft`, che l'auto-rollback escludeva per nome; il task è ritirato.
* Per una singola fattura esiste l'alternativa che **non** annulla il lotto:
  `fn_elimina_fattura_da_lotto`. Il perimetro è **pre-fiscale su
  entrambi i fronti**: sia il lotto sia la fattura devono essere in DRAFT o
  EMESSA, cioè non ancora numerati. Pretendere il lotto in **bozza** sarebbe di
  troppo: il caso che motiva l'azione è proprio la fattura difettosa dentro un
  lotto **emesso**.
  ⚠️ Togliere una fattura vuol dire **cancellarla**, testata compresa, e dopo non
  si può riprendere: della testata resta l'ultima versione nello storico delle
  fatture, del suo posto nel lotto non resta niente. È la stessa cosa che il ritorno in bozza fa su tutte le
  fatture del lotto insieme — qui la si fa su una sola.
* Se `rollback` è `[]` (array vuoto), lo step non prevede operazioni di pulizia.

### Chi può uscire da un lotto, e la porta del reset

Le uscite dell'operatore sono quattro verbi del database («riporta in lavorazione» ha due righe, perché il permesso cambia con lo stato del lotto): girano come proprietario, e quindi
permesso e perimetro li controllano loro, all'ingresso, prima di toccare qualunque cosa. Il
permesso è quello dell'endpoint: chi arriva dall'interfaccia non riceve un rifiuto nuovo.

| Uscita | Verbo | Permesso |
| --- | --- | --- |
| **annulla lotto** | `fn_annulla_lotto_da_draft` | la riga `DRAFT → ANNULLATA` non ha azione: il livello `TUTTO` sull'area `vendite` |
| **riporta in lavorazione** da EMESSA | `fn_riporta_lotto_a_draft` | l'azione della riga `EMESSA → DRAFT`, `numera_fatture_lotti` |
| **riporta in lavorazione** di un lotto già in DRAFT | `fn_riporta_lotto_a_draft` | non c'è passaggio, si fa la sola pulizia: il livello `TUTTO` sull'area `vendite` |
| **togli la fattura dal lotto** | `fn_elimina_fattura_da_lotto` | l'azione `reset_lotto_fattura_draft` |
| **escludi il documento dal giro** | `fn_escludi_documento_da_giro` | l'azione `reset_lotto_fattura_draft` |

Senza il permesso il verbo risponde `E_PERMESSO_NEGATO`. Per l'annullo e il ritorno in bozza il
permesso dipende dallo stato del lotto, quindi il verbo prima legge il lotto e poi chiede il
permesso, sempre **prima** della pulizia.

**Il perimetro.** Il lotto dev'essere di un'azienda di chi agisce, e così le fatture che il verbo
tocca: tutte quelle del lotto per l'annullo e il ritorno in bozza, quella indicata per «togli».
Il controllo è doppio perché il modello non lega la fattura all'azienda del lotto. Fuori dal
perimetro la risposta è quella di un oggetto che non esiste: `E_LOTTO_NON_TROVATO`, e per la
fattura di «togli» `E_FATTURA_NON_TROVATA`.

**La porta del reset.** La pulizia comune ai verbi, `fn_cleanup_fatture_by_ids`, scrive su tabelle
che i loro guard proteggono: attività già fatturate, quantità emesse, satelliti della fattura, stato
del lotto, log. Per farlo accende la GUC `zeroerp.maintenance_reset_lotto_draft`, e i guard la
lasciano passare solo se chi scrive è anche il proprietario della tabella
(`fn_porta_reset_lotto_aperta`).

* La porta si apre **solo mentre si svuota o si cancella una fattura**. La aprono due funzioni: la pulizia, e il nucleo che svuota
  le fatture (`fn_svuota_fatture_by_ids`), che la pulizia chiama e che serve anche il recupero dei numeri e l'apertura di una
  correzione. Ognuna la accende prima di cominciare e la spegne prima di uscire. Lo stato del lotto che il verbo scrive dopo lo
  giudica di nuovo il guard di transizione del lotto.
* Le due funzioni sono **riservate al proprietario**: l'applicazione non le può chiamare, ci arriva solo
  dai verbi.
* ⛔ Per l'applicazione la porta è sempre chiusa: accendere la GUC da sé e scrivere diretta su una
  di quelle tabelle non apre niente.
* ⚠️ La GUC è un **interruttore**, non l'id di una riga come nelle altre porte. È un'eccezione
  voluta: la porta la tiene il proprietario dentro funzioni riservate, per la sola durata del loro lavoro.

⭐ **Il criterio dei fondi non ha porte.** `fn_check_fondo_cancellabile` vale identico per il reset e
per il gesto «cancella il fondo»: nessuna GUC salta il controllo della fattura figlia congelata. Nel
reset la figlia è una fattura pre-fiscale per costruzione, quindi quel motivo non scatta; se un
giorno scattasse, il fondo resterebbe, e fermerebbe la cancellazione della fattura come gli altri casi.

**Che cosa ferma un'uscita: i legami della fattura.** Tutto ciò che può stare attaccato a una fattura
ha un tipo nel vocabolario `vendite.tipi_legami_fattura`, e ogni tipo dice chi lo disfa: va via con la
fattura, lo toglie la pulizia, lo toglie solo la procedura di recupero, lo disfa la fattura dall'altra
parte, oppure non si disfa da qui. Un'uscita dal lotto si ferma quando la fattura ha un legame che la
pulizia non toglie. I motivi sono tre, uguali per tutte le uscite: una riga già rettificata
(`E_FATTURE_RIGHE_RETTIFICATE`), il plafond IVA già consumato (`E_FATTURE_PLAFOND_CONSUMATO`), e un
motivo generico per tutti gli altri legami (`E_FATTURE_LEGAMI_FERMANO`), che porta l'elenco dei
legami e, per ognuno, come si disfa.

* La regola si legge su un **gruppo** di fatture: la nota di credito che sta nello stesso lotto della
  fattura che rettifica non ferma, perché le due si disfano insieme; se sta fuori ferma.
* Chi aggiunge un collegamento nuovo verso la fattura aggiunge il suo tipo: il vocabolario è l'unico
  posto in cui sta scritto come si disfa.

La regola per intero, con che cosa fare legame per legame, è nella guida
[I legami della fattura](/guide/legami-della-fattura); l'elenco dei tipi nella scheda di
[vendite.tipi_legami_fattura](/dbzero/vendite/tabelle/tipi_legami_fattura). Per una fattura sola si leggono a video
nella sua scheda «Legami»: prima ciò che la trattiene, poi il resto, e per ognuno come si disfa.

### Recuperare i numeri di fatture non inviate

Una fattura numerata non esce più dal lotto coi verbi ordinari: il numero è un atto fiscale. Finché non è partita
per lo SDI, però, quel numero lo conosce solo l'azienda, e si può liberare per rifare il lavoro. Lo fa una procedura
a parte, il **recupero**.

Il recupero ha due momenti: la **domanda** (che cosa si può liberare, e perché no) e il **gesto** che libera
davvero (`vendite.fn_recupera_numeri_fatture`).

Si parte dalla scheda del registro di numerazione: nella tabella dei contatori, chi ha il permesso trova «Recupera
numeri» accanto a ogni contatore. Il pulsante c'è solo sui registri di fatture, gli unici per cui la procedura vale: lo
dice `script.fn_check_registro_recuperabile`, la stessa regola con cui la procedura rifiuta gli altri.

La domanda si fa su un contatore (registro, anno, serie) e segue tre regole.

* **Si libera una coda.** Dal numero scelto fino all'ultimo consegnato: mai un numero in mezzo, che lascerebbe un
  buco.
* **Si liberano lotti interi.** È il lotto che torna in bozza, con tutte le sue fatture, anche quelle rimaste senza
  numero. Per questo i punti da cui si può ripartire sono i confini fra i lotti, e li propone il database
  (`fn_recupero_fatture_punti_di_partenza`).
* **Un lotto può trascinarne altri.** Un lotto numera su più registri e serie: per liberarlo intero i suoi numeri
  devono essere in fondo a ognuno dei suoi contatori. Se sopra ci sono i numeri di un altro lotto, entra anche
  quello. `fn_recupero_fatture_insieme` calcola l'insieme completo e dice dove scenderebbe ogni contatore.

**Che cosa ferma.** Una fattura partita per lo SDI, una fattura che il lotto non governa più (registrata in
contabilità), un fondo già passato in contabilità, e i legami che il recupero non scioglie: incasso, distinta,
riporto, nota di credito o fondo verso una fattura che resta fuori. Per i legami vale il vocabolario, con una regola
più corta di quella delle uscite ordinarie: numero, PDF, tentativo SDI ancora da inviare e consumo di plafond qui
non fermano, perché è il recupero a disfarli.

Ferma anche la sequenza che non si legge per intero: se chi chiede non vede tutte le fatture della coda, la
risposta è no. Non si decide su ciò che non si vede.

**Che cosa avvisa e non ferma.** Il plafond che, tolti i movimenti delle fatture, resterebbe sopra il tetto. Lo legge
l'operatore prima di confermare.

**Il PDF già uscito chiede una dichiarazione.** Un numero la cui fattura è in mano a un cliente non si può riusare. Se
un PDF è stato scaricato o spedito per posta, chi conferma dichiara che nessun cliente ne ha più una copia: non è stata
consegnata, oppure è stata eliminata. Senza la dichiarazione il recupero è rifiutato
(`E_RECUPERO_COPIA_NON_DICHIARATA`); se non si può dichiarare, i numeri non si recuperano. Una copia di cui si è già
risposto in un recupero precedente non si chiede di nuovo.

Quando il registro ha cambiato politica di azzeramento, un contatore libera solo i numeri che ha dato lui: quelli
sotto il suo punto di ripartenza appartengono alla numerazione di prima.

**Una fattura sta in un lotto solo.** Lo garantisce un vincolo sul legame fra lotto e fattura. «Lotti interi» conta
su questo: il lotto di una fattura è uno, e riportarlo in bozza la riporta tutta.

**Chi può lanciarlo.** Il recupero ha un permesso suo, `recupera_numeri_fatture`. Non lo riceve nessun profilo alla
nascita: lo assegna chi amministra, a chi deve poterlo fare. Avere il permesso di numerare non basta.

**Che cosa resta scritto.** Ogni recupero lascia un atto in `vendite.recuperi_numeri`, con le fatture liberate in
`vendite.recuperi_numeri_fatture`: da dove si è partiti, chi, perché, e i contatori prima e dopo. È un registro in
sola aggiunta e senza scadenza, a differenza dei diari del lotto. Nomina fattura e lotto senza un legame, perché il
lotto liberato si rigenera e la fattura può non esistere più: i valori che servono stanno copiati nella riga.

I recuperi fatti si leggono in un elenco, uno per riga: registro e contatore, la coda liberata, quante fatture e quanti
lotti, il motivo, chi e quando (`vendite.vw_recuperi_numeri`, lista `vendite.recuperi_numeri`). L'elenco è il tab
«Recuperi di numeri» di **Tool fatturazione**, nel menu delle vendite: si cerca per registro, motivo o utente, si
ordina e si esporta. Le righe sono di sola lettura, e chi vede più aziende ne sceglie una. Da qui il pulsante
«Recupera numeri» apre la procedura facendo scegliere registro di fatture e contatore.

#### Il gesto: che cosa fa il recupero

Chi conferma manda il contatore, il numero di partenza, il **motivo** (obbligatorio), l'**elenco delle fatture
che ha visto** nella domanda e, se un PDF è uscito, la dichiarazione sulle copie. Il database rifà la domanda a righe bloccate, ed è quella risposta che vale.

* **Se nel frattempo l'insieme è cambiato, non si fa niente.** Fra la domanda e la conferma un altro lotto può
  aver numerato sullo stesso registro: la coda si è allungata. Il recupero rifiuta («le fatture da liberare sono
  cambiate») e l'operatore rilegge. Non si liberano fatture che nessuno ha visto.
* **Tutto o niente.** Il recupero è un'operazione sola: se un passo non riesce non resta niente a metà.

Quando riesce:

1. scrive la traccia, con la dichiarazione e i movimenti di plafond copiati per intero;
2. segna **superato** il PDF di ogni fattura liberata, una volta sola. Il PDF resta, con la sua storia: porta un
   numero che non è più di quella fattura;
3. cancella i tentativi SDI ancora da inviare, che portano nel tracciato il numero vecchio;
4. cancella i movimenti di plafond delle fatture liberate, toglie il numero, e fa scendere i contatori al numero
   prima della soglia, con la data dell'ultima fattura che resta numerata;
5. riporta le fatture in bozza e le **svuota**: righe, riepiloghi, scadenze, indirizzi, atti e importi. Le attività
   fatturate tornano libere, i fondi tornano com'erano. La **testata resta nel suo lotto**: la rigenerazione la
   ritrova e la riempie, e la fattura tiene il suo PDF superato e la sua storia;
6. riapre i lotti in bozza. Nel giornale del lotto resta l'evento `LOTTO_NUMERI_RECUPERATI`.

Da lì il lotto si lavora come un lotto in bozza: si rigenera e si numera di nuovo, e i numeri liberati tornano
ai primi documenti che li chiedono.

**La testata che la rigenerazione non ritrova.** Può capitare che il documento che aveva dato origine a una fattura
non sia più da fatturare. La sua testata resta vuota, e una fattura senza righe non si numera: fermerebbe il lotto.
Quando il lotto lascia la bozza, le testate rimaste vuote **escono dal lotto** da sole
(`LOTTO_TESTATE_SGANCIATE` nel giornale). Lo stesso succede alla fattura già stampata quando il
lotto recuperato si annulla, o quando la si toglie dal lotto. Restano fatture in bozza, vuote, fuori da ogni lotto, e la loro scheda lo
dice in testa, col numero che portavano e il giorno del recupero. Nessuno le chiude: sono la traccia di un documento
che può essere già uscito. La lista delle fatture di norma le nasconde e dice quante sono; l'interruttore «Mostra uscite dal lotto»
le riporta a video col segno «Uscita dal lotto», così si distinguono da una bozza da finire. Vale solo per i
lotti passati da un recupero: in un lotto qualunque una testata vuota è un difetto, e ferma la numerazione.

**Le porte.** Togliere un numero, far scendere un contatore e cancellare un movimento di plafond sono tre cose
che il database rifiuta a chiunque. Il recupero le fa attraverso una porta sola
(`vendite.fn_porta_recupero_numeri_aperta`), che si apre solo dall'interno del verbo. Anche a porta aperta una
fattura numerata non si cancella, un contatore non scende sotto il suo punto di ripartenza, e una forzatura di
plafond non si cancella.

**I due pezzi in comune.** Lo svuotamento delle fatture e la riapertura del lotto non sono scritti due volte:
`vendite.fn_svuota_fatture_by_ids` serve la pulizia ordinaria (che poi cancella la testata) e il recupero (che la
tiene); `vendite.fn_lotto_riapri_in_bozza` serve «riporta in lavorazione» e il recupero. Nessuno dei due chiede un
permesso: li eseguono solo i verbi.

### Correggere una fattura numerata, tenendo numero e data

Il recupero libera una coda di numeri. Ci sono fatture sbagliate il cui numero va invece **tenuto**:

* la fattura sta **sotto** una già inviata di un altro cliente;
* nel suo lotto c'è una fattura **già partita**, e il recupero libera solo lotti interi;
* la fattura è stata **scartata dallo SDI**: si rimanda corretta, con lo stesso numero e la stessa data.

In questi casi la fattura si **corregge**. Non si scrive sulle sue righe: si corregge il documento da cui viene, e la
fattura si rigenera. Sono due momenti, e in mezzo lavora una persona.

**1. Si apre** (`vendite.fn_apri_correzione_fattura`), scrivendo il motivo. La fattura si svuota e torna in bozza, nel
suo lotto, col suo numero, la sua data e le note di testata scritte a mano. Com'era prima resta copiato nella traccia
(`vendite.correzioni_fatture`). Il PDF resta, segnato superato. Il tentativo SDI ancora da inviare si cancella, quello
scartato resta. Il plafond consumato torna al titolo.

**2. Si corregge la sorgente.** Le attività della fattura tornano modificabili. Restano però **riservate** a lei, con le
altre dello stesso documento che non superano la sua competenza: nessun altro lotto le prende.

**3. Si chiude.** Le attività tornano sulla fattura (`vendite.fn_correzione_riprendi_attivita`), il backend rifà righe,
fondi, IVA, rate e plafond, e `vendite.fn_chiudi_correzione_fattura` la riporta allo stato del suo lotto. Se il lotto è
già INVIATA nasce un tentativo SDI nuovo, per quella fattura sola. I passi del terzo momento riescono o falliscono
insieme: se uno si ferma, la correzione resta aperta.

⛔ **Una successiva del cliente la chiude.** Appena lo stesso cliente ha una fattura numerata successiva, nello stesso
registro, quella prima non si corregge più: si fa una nota di credito. Successiva vuol dire con data maggiore, oppure
dello stesso giorno con un numero più alto nella stessa serie. Una successiva ancora senza numero non conta, e nemmeno
quelle di altri clienti.

La **scartata dallo SDI** è la sola eccezione: per il fisco non è emessa, e si corregge anche se il cliente ha già una
successiva, finché non è rispedita.

**Che cosa ferma l'apertura** (`script.fn_check_fattura_correggibile`): una fattura in invio, inviata o consegnata; una
registrata in contabilità; una numerata in un lotto ancora fermo a metà; un fondo già contabilizzato; un incasso, una
distinta, un riporto, una nota di credito o un fondo verso un'altra fattura. Un incasso si disfa prima.

**Che cosa ferma la chiusura:**

* **la testata cambierebbe**: un altro cliente, azienda, utility, registro o tipo, oppure una fattura che diventa nota di
  credito. Lì servono una nota di credito e una fattura nuova. Le condizioni di pagamento invece possono cambiare, e le
  rate si rifanno;
* **un'attività riservata non è pronta**, per esempio da approvare. Se non va più fatturata si annulla: così l'assenza è
  una scelta e non una dimenticanza;
* **i conti non tornano**: valgono le stesse otto condizioni della numerazione.

⭐ **Il plafond che non basta non ferma niente.** La capienza può essere stata usata da fatture successive: la parte
scoperta passa all'aliquota ordinaria, come in ogni fatturazione.

**Mentre è aperta** il lotto va avanti con le altre fatture; quella in correzione non si stampa, non si invia, non si
recupera e non riceve riporti. Non c'è un «annulla la correzione»: chi ha aperto per sbaglio chiude senza cambiare niente, e la fattura si
rigenera.

**I fondi guardano il tempo.** Alla chiusura la fattura riceve solo il fondo di una fattura che la precede: quello di una
successiva resta disponibile per la prossima.

#### Il cliente con una fattura da risolvere

Finché un cliente ha una fattura **scartata dallo SDI**, o **in correzione** nello stesso registro, le sue fatture nuove
si generano ma **non si numerano** (`E_FATTURA_CLIENTE_DA_RISOLVERE`). La bozza lo dice subito, con un avviso che porta
alla fattura da sistemare. Gli altri clienti vanno avanti. Un lotto però si numera insieme: o si risolve quella fattura, o
si toglie dal lotto quella del cliente.

Il blocco cade da solo quando la correzione si chiude, e l'avviso si ritira quando la fattura prende il numero. Se anche il nuovo invio è scartato, torna.

⚠️ **Che cosa oggi non copre.** Nessuna funzione registra ancora gli scarti e le consegne dello SDI, quindi la parte
sulla scartata scatterà quando ci sarà. L'invio, invece, l'operatore lo può dichiarare a mano («Dichiarare inviata
una fattura», più sotto). Manca anche un modo per dichiarare risolta una scartata che non si può correggere, per esempio
perché intestata al cliente sbagliato.

Per chi sviluppa: l'ordine fra due fatture lo dice
[vendite.fn_fattura_precede](/dbzero/vendite/funzioni/fn_fattura_precede), l'elenco di ciò che ferma
[vendite.fn_fatture_cliente_da_risolvere](/dbzero/vendite/funzioni/fn_fatture_cliente_da_risolvere). L'apertura di una
correzione e la numerazione prendono la stessa fila, quella della sequenza (registro e serie), prima di guardarsi;
l'apertura la prende per ogni serie in cui il cliente ha una fattura.

**Chi può correggere.** Il permesso è `correggi_fattura_numerata`. Non lo riceve nessun profilo alla nascita.

#### I tentativi di invio allo SDI: partita, inviata

Che una fattura sia uscita dall'azienda si legge dai suoi **tentativi di invio** (`vendite.fatture_sdi`). Ogni
tentativo ha uno stato (`config.stati_sdi`):

| Stato | Vuol dire | Partita | Inviata |
| --- | --- | --- | --- |
| da inviare | il file è preparato, non è uscito niente | no | no |
| in invio | l'invio è cominciato, l'esito non è ancora scritto | sì | no |
| inviata | lo SDI ha ricevuto il file | sì | sì |
| consegnata | lo SDI lo ha consegnato | sì | sì |
| scartata | lo SDI lo ha rifiutato | sì | no |

Sono due domande diverse, e nel dubbio rispondono in modo opposto.

* **Partita** (`vendite.fn_fattura_partita_sdi`): basta un tentativo che non sia più «da inviare». Una fattura
  partita **non si recupera**. Uno stato che non si riesce a leggere conta come partito.
* **Inviata** (`vendite.fn_fattura_inviata_sdi`): l'**ultimo** tentativo è inviato o consegnato. Solo una fattura
  inviata **si spedisce per email** al cliente: finché il numero si può liberare, il PDF che lo porta non esce
  dall'azienda (vedi [Documenti e stampe](/guide/documenti-e-stampe#61-spedire-un-documento-generato)). Uno stato
  che non si riesce a leggere non conta come inviato.

In mezzo c'è la fattura partita e non inviata, per esempio scartata: il suo numero resta suo, e il suo PDF aspetta
l'invio riuscito.

**Lo stato «in invio».** Chi invia lo scrive, e lo conferma, **prima** di chiamare lo SDI. Così una chiamata rimasta
senza risposta lascia la fattura partita, e nessuno ne libera il numero mentre il file forse è già arrivato.

**Tre regole che il database tiene sui tentativi**, perché da loro dipende un numero fiscale:

1. **Un tentativo parte solo da una fattura numerata.** In uno stato diverso da «da inviare» chiede che la fattura
   abbia il numero. Se il recupero sta togliendo il numero proprio in quel momento, il tentativo che nasce aspetta e
   viene rifiutato; il tentativo che esisteva già non c'è più, e chi invia non trova niente da aggiornare: la
   fattura è stata recuperata, il file non si spedisce.
2. **Un tentativo partito non torna indietro.** Non si cancella e non torna «da inviare». Dopo uno scarto si apre un
   tentativo nuovo, col numero successivo.
3. **La fattura e il numero di un tentativo non cambiano.** Sono la sua identità.

#### Dichiarare inviata una fattura

Una fattura può uscire dall'azienda per una strada che il programma non vede: l'invio allo SDI fatto fuori dal
programma, o un'azienda non italiana che lo SDI non l'ha. In questi casi l'operatore la **dichiara inviata**: una
fattura per volta
([vendite.fn_dichiara_fatture_inviate](/dbzero/vendite/funzioni/fn_dichiara_fatture_inviate)), oppure dal lotto
(più sotto).

Da quel momento la fattura è inviata a tutti gli effetti: il numero non si libera più, il PDF esce, la si può
spedire per email, e il cliente la legge nella sua area.

* **Che cosa scrive.** Porta a «inviata» l'ultimo tentativo, se è «da inviare»; se la fattura non ha tentativi ne
  apre uno già inviato. Sul tentativo resta scritto che è una dichiarazione a mano, di chi e quando: non è una
  risposta dello SDI.
* **Che cosa rifiuta.** La fattura senza numero; quella con una correzione aperta; quella già inviata o consegnata;
  quella in invio, il cui esito lo scrive chi sta inviando; quella scartata, che si corregge e non si dichiara
  risolta. I motivi li dà [script.fn_check_fattura_dichiarabile_inviata](/dbzero/script/funzioni/fn_check_fattura_dichiarabile_inviata),
  anche prima del gesto.
* **Tutte o nessuna.** Se una sola fattura dell'elenco è rifiutata, non ne viene dichiarata nessuna.
* **Non si torna indietro.** È la seconda regola dei tentativi. Una dichiarazione sbagliata si chiude con una nota
  di credito.

**Dal lotto.** «Dichiara inviate» sul lotto
([vendite.fn_dichiara_lotto_inviato](/dbzero/vendite/funzioni/fn_dichiara_lotto_inviato)) dichiara le fatture del
lotto che si possono ancora dichiarare. Quali sono lo sceglie il database, non chi chiama.

* **Le già inviate si saltano.** «Già inviata» è lo stato a cui il gesto vuole arrivare: sul lotto non è un rifiuto.
  Così il lotto si dichiara anche dopo che una sua fattura è stata dichiarata da sola, o è partita verso lo SDI.
* **Ogni altro motivo ferma tutto il lotto.** Una fattura senza numero, in correzione, scartata o con l'invio in
  corso ferma il gesto, con la frase di quella fattura, e non ne viene dichiarata nessuna.
* **Niente da dichiarare.** Il lotto senza fatture, o con le fatture già tutte inviate, ferma il gesto col suo
  motivo.

I motivi li dà [script.fn_check_lotto_dichiarabile_inviato](/dbzero/script/funzioni/fn_check_lotto_dichiarabile_inviato),
che per ogni fattura chiede alla check della fattura: la leggono il verbo e le azioni del lotto
([script.fn_available_actions_lotto](/dbzero/script/funzioni/fn_available_actions_lotto)), che a chi ha il permesso
mostrano «Dichiara inviate» accesa oppure spenta con quel motivo.

**Chi può dichiarare.** Il permesso è `dichiara_fatture_inviate`, per la fattura e per il lotto. Non lo riceve nessun
profilo alla nascita; a chi non lo ha, l'azione sul lotto non compare.

### Regole operative del modello lotti

1. Lo step effettivo viene risolto con fallback configurativo (`utility + tipo_doc`, `utility`, `tipo_doc`, globale).
2. Lo stato del job del lotto (`IN_ESECUZIONE`, `COMPLETATO`, `ERRORE`) ha i passaggi nella matrice `config.transizioni_stati_lotto_job`, applicata dal suo guard a ogni scrittura; lo stato fiscale del lotto lo scrivono i suoi verbi (il giro della pipeline, «riporta in bozza», l'annullo), e quello della fattura il verbo della fattura. Il modello sta nella [guida del modello del documento di vendita](/guide/modello-documento-di-vendita).
3. Ogni task-run deve essere tracciato con `tentativo` ed esito (`IN_ESECUZIONE`, `COMPLETATO`, `ERRORE`, `ANNULLATO`).
4. Le policy runtime task (resume/reset/annullabilità) sono esterne alla sequenza step e risiedono in `fatturazione_pipeline_task_policy`.
5. I task devono lavorare con input centrato sul `lotto_id`, recuperando il resto dal contesto lotto.
6. **Un lotto fermo non diventa definitivo.** Se una fattura del lotto è in errore, nessun'altra
   passa a uno stato definitivo: prima le fatture non conformi si correggono (e si rilancia lo
   step) o si tolgono dal lotto. Il verdetto «fermo» ha una sede sola,
   [`vendite.vw_lotti_segnalazioni_summary`](/dbzero/vendite/views/vw_lotti_segnalazioni_summary),
   letta dal runner prima di avanzare e dal
   [guard dello stato del lotto](/dbzero/vendite/manual/trgfn_fatturazione_lotti_guard_stato), che
   rifiuta con `E_PIPELINE_LOTTO_CRITICAL` (lo stesso codice del runner); l'annullo del lotto resta
   ammesso. Per la stessa ragione una fattura non è mai congelata davanti al suo lotto: l'invariante
   lotto ↔ fatture sta in [`vendite.vw_lotti_fatture_incoerenti`](/dbzero/vendite/views/vw_lotti_fatture_incoerenti),
   e solo una fattura in errore può restare **indietro**.
7. **Un documento rotto può uscire dal giro** senza annullare il lotto: «escludi il documento dal giro»
   ([`vendite.fn_escludi_documento_da_giro`](/dbzero/vendite/funzioni/fn_escludi_documento_da_giro)) toglie le sue bozze e porta il suo
   esito a `ESCLUSO`, con il motivo. Le segnalazioni che lo nominano smettono di fermare il lotto, che può ripartire. Vale finché il lotto è
   pre-fiscale. Anche l'annullo porta a `ESCLUSO` ogni documento del lotto.

### Gli stati del lotto e delle sue corse, in diagramma

Il lotto ha **tre stati**, e ognuno risponde a una domanda diversa. Non vanno letti come uno
stato solo: un lotto può essere `ERRORE` come corsa e `ANNULLATA` come documento, e sono due fatti
veri.

| Colonna | Domanda | Chi decide i passaggi |
| --- | --- | --- |
| `stato_doc_fiscale_id` | a che punto è il **documento**? | la matrice `config.stati_doc_fiscale_transizioni`, righe non `solo_fattura` |
| `stato_lotto` | com'è andata l'ultima **corsa** della pipeline? | la matrice `config.transizioni_stati_lotto_job` |
| `stato_operativo` | il lotto ha ancora **lavoro da fare**? | i verbi che lo chiudono o lo riaprono |

**Lo stato del documento.** Il lotto nasce in bozza. Le frecce senza etichetta le muove la
pipeline, a ogni step; le altre sono gesti dell'operatore.

```mermaid
stateDiagram-v2
  [*] --> DRAFT
  DRAFT --> EMESSA : step EMESSA
  DRAFT --> DRAFT : riporta in lavorazione (solo pulizia)
  EMESSA --> DRAFT : riporta in lavorazione
  EMESSA --> DEFINITIVA : numera
  DEFINITIVA --> INVIATA : step INVIATA
  DRAFT --> ANNULLATA : annulla lotto
  INVIATA --> [*]
  ANNULLATA --> [*]
```

* Da EMESSA si torna in bozza, si numera, oppure si resta; **dopo la DEFINITIVA il lotto
  non torna indietro da sé**: le sue fatture si riprendono solo col recupero dei numeri o con la
  correzione. «Riporta in lavorazione» e «numera» chiedono l'azione `numera_fatture_lotti`;
  l'annullo e la pulizia di un lotto già in bozza il livello `TUTTO` sull'area `vendite` (tabella
  in *Chi può uscire da un lotto*, sopra).
* Il salto DRAFT → DEFINITIVA è scritto nella matrice come **non ammesso** sulla corsia
  GIORNALIERO: anche il giornaliero passa per EMESSA, come le sue fatture.
* Un lotto **fermo** non entra in DEFINITIVA né in INVIATA (regola 6 qui sopra). L'annullo resta
  sempre possibile.
* Lo stato REGISTRATA è della sola fattura: il lotto non ci arriva.

**Lo stato della corsa.** Nasce `IN_ESECUZIONE`. Non ha uno stato finale: ogni run riparte da
quello in cui il lotto si trova, e la chiusura la dice lo stato del documento.

```mermaid
stateDiagram-v2
  [*] --> IN_ESECUZIONE
  IN_ESECUZIONE --> COMPLETATO
  IN_ESECUZIONE --> ERRORE
  COMPLETATO --> IN_ESECUZIONE : run dello step dopo
  COMPLETATO --> ERRORE
  ERRORE --> IN_ESECUZIONE : rerun esplicito
```

* Da ERRORE non si va diretti a COMPLETATO: si passa da un rerun.
* COMPLETATO si scrive solo su un lotto che non è fermo e non è annullato
  (`E_LOTTO_COMPLETATO_NON_GUADAGNATO`). Per questo un lotto andato in errore e poi annullato
  resta ERRORE.
* Un lotto `IN_ESECUZIONE` rifiuta un secondo avvio (`E_PIPELINE_LOTTO_IN_ESECUZIONE`).

**Lo stato operativo.** `APERTO` alla nascita, `CHIUSO` quando il lotto ha finito il suo lavoro:
all'annullo, quando la pipeline completa lo step di uno stato che chiude il lotto (`chiude_lotto`,
oggi DEFINITIVA) e, sul giornaliero, anche all'arrivo in INVIATA. «Riporta in lavorazione» lo rimette
`APERTO` e scrive `riaperto_il`.

**La corsa di un task (`fatturazione_lotti_task_runs`).** Ogni volta che la pipeline esegue un
task si apre una riga nuova, numerata col tentativo successivo per lotto, task e stato del
documento. Una riga non si riapre: chiude con un esito.

```mermaid
stateDiagram-v2
  [*] --> IN_ESECUZIONE : avvio (tentativo successivo)
  IN_ESECUZIONE --> COMPLETATO : completato
  IN_ESECUZIONE --> ERRORE : fallito
  IN_ESECUZIONE --> ANNULLATO : annullato
  COMPLETATO --> ANNULLATO : riporta in lavorazione, annulla lotto
  ERRORE --> ANNULLATO : riporta in lavorazione, annulla lotto
  ANNULLATO --> [*]
```

I due verbi di uscita del lotto chiudono ad ANNULLATO **tutte** le corse non ancora annullate, di
tutti gli step, anche quelle completate: il lavoro che avevano prodotto è stato cancellato, e non
devono più avere voce sul giro dopo.

Al giro successivo la pipeline decide che cosa fare di un task guardando la sua **ultima** corsa
(`fn_resolve_lotto_task_execution_mode`):

| Ultima corsa | Che cosa fa la pipeline |
| --- | --- |
| nessuna, oppure `ANNULLATO` | lo esegue, con un tentativo nuovo |
| `COMPLETATO` | lo salta |
| `IN_ESECUZIONE` o `ERRORE` | lo riprende, se la policy del task dice `RESUME_TASK`; altrimenti chiede un reset |

⚠️ I passaggi della corsa di un task **non hanno una matrice**: li fanno le quattro funzioni
([avvio](/dbzero/vendite/funzioni/fn_start_lotto_task_run),
[completato](/dbzero/vendite/funzioni/fn_complete_lotto_task_run),
[fallito](/dbzero/vendite/funzioni/fn_fail_lotto_task_run),
[annullato](/dbzero/vendite/funzioni/fn_cancel_lotto_task_run)), e nessun guard rifiuta un
passaggio diverso da quelli del diagramma. Il diagramma dice come le usano i chiamanti di oggi.

### Naming runtime (Python)

Per evitare ambiguità tra SQL legacy e runtime applicativo:

* nel runtime Python usare naming senza prefissi DB (`run_lotto_pipeline`, `execute_pipeline_step`, `run_commesse_push`);

* la semantica operativa corrente è governata dai service Django.

---

## La riga di fattura: aggregazione, importo, esposizione

### Tre livelli, non due

| Livello          | Tabella                            | Cosa contiene                                                                |
| ---------------- | ---------------------------------- | ---------------------------------------------------------------------------- |
| Dettaglio        | `vendite.attivita_fatturabili`     | il lavoro fatturabile, riga per riga: quantità, prezzo, competenza, sorgente |
| Sintesi          | `vendite.fatture_righe`            | **una riga per gruppo**: aggrega 1..n attività                               |
| Rappresentazione | `vendite.vw_fattura_righe_esposte` | come il documento va **mostrato**: PDF, XML SDI, portale                     |

Il legame fra i primi due è `attivita_fatturabili.fattura_riga_id`. Non esiste
una tabella di dettaglio *sotto* la riga di fattura: **il dettaglio sono le
attività**.

⭐ **La riga di fattura non ha una provenienza propria.** Aggrega attività che
possono venire da documenti diversi, quindi «da dove viene» non è una sola cosa:
si legge dalle sue attività, ognuna con la sua riga di commessa, che dice il
documento e la riga d'origine. È la strada di `vendite.fn_fattura_origini`, la
catena delle origini stampata in fattura. La riga di fattura resta invece
**bersaglio** di una provenienza: una nota di credito può dire «vengo dalla riga
5 di questa fattura».

⭐ **Le note di riga della fattura vengono dalle attività.** Quando un'attività si
lega a una riga (`fattura_riga_id` da vuoto a valorizzato) il database copia sulla
riga le note dell'attività (`vendite.note_attivita_fatturabili`), col loro flag di
stampa e la loro posizione; una nota che la riga ha già, stessa posizione e stesso
testo, non si ripete. La pipeline non le scrive, e a mano non si scrivono in nessuno
stato (`E_FATTURA_NOTA_RIGA_SOLO_DALLA_GENERAZIONE`): una nota sulla fattura scritta
a mano è una nota di testata. ⚠️ Una nota di testata scritta a mano su una fattura in bozza
si perde se il lotto si rigenera: la fattura si ricrea, e la nota con lei. Va scritta dopo
l'ultima rigenerazione ([Le righe del documento](/guide/righe-del-documento), §6).

Le note dell'attività le scrive l'**emissione dalla commessa**: sono le note di riga
della riga di documento che l'attività è, copiate al momento dell'emissione (il pezzo di
un kit non le prende come sue: porta quelle della riga del kit con l'ancora `KIT`, e vanno sulla
testa del kit, vedi *Come si espone un kit*). La
**descrizione** fa la stessa strada un passo prima: la riga di commessa la prende dalla
riga di documento quando nasce, e l'attività dalla riga di commessa
([Commesse](/guide/gestione-commesse), §2 e §6).

### Come si aggrega

L'aggregazione la fa il **backend**, non il database: il servizio
`FattureRigheService` (`apps/vendite/services/fatture_righe_service.py`),
invocato dal task `generate_fatture_righe` della pipeline. Raggruppa le attività
del lotto per la chiave che costruisce `_build_group_key`:

> articolo · billing account destinatario · unità di misura · **prezzo unitario**
> · IVA · competenza dal/al · **istanza di kit**

a cui si aggiungono la **descrizione** e le **note di riga** dell'attività: due attività con
descrizioni o note diverse non si fondono, perché la riga dice una descrizione sola e porta le note
che il database copia dalle sue attività
([Le righe del documento](/guide/righe-del-documento), §6). Sul pezzo di un kit conta anche il
**nome del kit** che l'attività porta: due nomi diversi non si fondono. E produce **una riga per gruppo**, con
`qta` = somma **esatta** delle quantità. La riga prende la descrizione dell'attività, cioè quella
della riga di documento, non quella dell'articolo.

Le righe escono in ordine di **codice articolo**, poi di descrizione, poi per periodo, prezzo,
unità di misura, kit, riga rettificata e contratto; a parità di tutto, nell'ordine in cui le
attività sono nate. L'ordine non dipende da come le attività arrivano alla generazione: due
rigenerazioni dello stesso lotto danno lo stesso `riga_nr`.

Il fatto che il **prezzo stia nella chiave** non è un dettaglio: rende
`Σ(qᵢ × p) = p × Σqᵢ` un'identità, quindi la riga aggregata rappresenta
esattamente la somma dei suoi dettagli. Se un giorno il prezzo uscisse dalla
chiave, quella proprietà cadrebbe.

⚠️ Sulle righe aggregate le colonne `sorgente_*` sono **NULL**: con *n* attività
di sorgenti diverse non esiste una sorgente singola. La tracciabilità è il
puntatore delle attività.

#### La rettifica non si aggrega con nient'altro

`fattura_riga_rettificata_id` **fa parte della chiave di gruppo**. Ne segue che
una riga di rettifica sta da sola: due accrediti che rettificano righe di
fattura diverse non si fondono mai, nemmeno con articolo, prezzo e competenza
identici. È la condizione per cui il legame riga↔riga resta 1:1 e la nota di
credito può dire *quale* riga corregge.

E su una rettifica **niente si ricalcola**: una nota di credito non può differire
da quanto è stato fatturato.

* **Sconto, IVA e periodo** si leggono dalla **riga di fattura rettificata**.
* Il **prezzo** è quello dell'**attività**: lo ha copiato dal documento il verbo
  dell'accredito, e da lì non si cambia più. È il prezzo della riga quando la riga è
  resa per intero; quando è resa in parte, e il plafond ne aveva corretto il prezzo, è
  quello concordato ([il risolutore IVA di riga](/guide/iva-risolutore-di-riga)). Quanta
  riga si rende lo sa solo il verbo.

Il cartellino `tipo_movimento = RETTIFICA` e il puntatore
`fattura_riga_rettificata_id` sono una **coppia**, e il guard in
`FattureRigheService` è simmetrico sui due versi: cartellino senza puntatore →
la riga nascerebbe gemella di nessuna, senza lo sconto e l'IVA del documento che
corregge; puntatore senza cartellino → sconto e IVA verrebbero copiati dal
documento su una riga che si dichiara normale, e nessuno saprebbe da dove arrivano.

### Come si calcola l'importo

Lo calcola il **database**, con un trigger, a ogni scrittura:

```text
imponibile_riga = qta × prezzo × (1 − sconto/100), ai centesimi
```

L'importo di riga è **sempre a 2 decimali**, col metodo commerciale (`HALF_UP`): né i parametri
dell'azienda né le regole dell'articolo lo cambiano. Lo stesso vale per imponibile e imposta del
riepilogo IVA e per il totale del documento. L'arrotondamento lo applica `script.fn_arrotonda_importo`,
unico punto in cui vive la regola (i metodi sono `UP`, `DOWN`, `HALF_UP`, `HALF_DOWN`; un metodo
sconosciuto è un errore).

**Due arrotondamenti diversi, da non confondere**:

| Cosa                | Configurazione                                        | Chi lo applica                                                   |
| ------------------- | ----------------------------------------------------- | ---------------------------------------------------------------- |
| Importo di **riga** | nessuna: 2 decimali, `HALF_UP`                        | trigger sulla riga                                               |
| **Totale a pagare** | i parametri dell'azienda per l'utility, da 0 a 2 decimali | `fn_ricalcola_totali_fattura`, con lo scarto riportato fra documenti |

#### Il riporto dell'arrotondamento

Quando l'azienda chiede importi tondi, ogni fattura chiede un po' più o un po' meno del dovuto. Lo scarto
non si perde e non si accumula: passa alla fattura successiva dello stesso **ambito**, cioè stesso conto,
utility, tipo di documento, azienda, valuta e condizioni di pagamento.

* ciò che le altre fatture hanno chiesto **in meno** si aggiunge, ciò che hanno chiesto **in più** si toglie:
  è l'arrotondamento **precedente**;
* il risultato si arrotonda, e la differenza è l'arrotondamento **attuale**;
* la somma dei due è il **contributo** della fattura al saldo dell'ambito.

Esempio, a 0 decimali, tre fatture da 10,30:

| Fattura | Precedente | Attuale | Totale a pagare | Saldo dell'ambito |
| --- | --- | --- | --- | --- |
| prima | 0,00 | −0,30 | 10 | −0,30 |
| seconda | +0,30 | +0,40 | 11 | +0,40 |
| terza | −0,40 | +0,10 | 10 | +0,10 |

Dopo ogni fattura lo scarto resta entro mezza unità coi metodi `HALF_UP` e `HALF_DOWN`, sotto una unità con
`UP` e `DOWN`.

⚠️ Il riporto può portare **sotto zero** il totale a pagare di una fattura molto piccola. Cambia solo ciò che
il cliente deve: il totale del documento resta com'è, e il documento resta una fattura. Il piano rate è
quello di un credito, una rata sola.

Una fattura che si svuota (pulizia, recupero, correzione) toglie dal saldo il suo contributo.

⚠️ `arrotondamento_quantita_dec` si applica alla quantità della **singola
attività**, mai alla quantità aggregata di una riga: arrotondare la somma
perderebbe precisione a monte dell'importo, dove nessuno la cerca.

### Come si espone un kit

Un articolo composito **non arriva in fattura come riga unica**: il push lo
espande e in commessa entrano **solo i componenti**, mai il padre. È il modello
unificato dei componenti BoM, ed è voluto.

Come si vede ogni componente lo decide la **distinta base** dell'articolo, per
singolo componente: è l'**esposizione in fattura**, una scelta fra tre modi.
Viene congelata sulla riga di fattura alla generazione, insieme all'identità del
kit e all'articolo padre, e la applica la vista di rappresentazione
`vw_fattura_righe_esposte`. In fattura il cliente vede **la riga del kit** e,
sotto, i componenti secondo il loro modo:

| Modo | Cosa vede il cliente | Dove sta il valore del componente |
| --- | --- | --- |
| **Nascosto** | niente: il componente non compare | dentro il prezzo del kit |
| **Descrittivo** | una riga sotto il kit, con descrizione e quantità ma **senza prezzo né importo** | dentro il prezzo del kit |
| **Valorizzato** | una riga sotto il kit **con quantità, prezzo e importo suoi** | sulla sua riga, **fuori** dal prezzo del kit |

Un esempio: una postazione d'ufficio composta da scrivania e sedia
(valorizzate) e da una lampada (nascosta).

```text
Postazione ufficio ............ 100 €   ← il valore della lampada
  Scrivania ................... 600 €   ← valorizzata, resta sotto il kit
  Sedia ....................... 300 €   ← valorizzata, resta sotto il kit
                        totale  1.000 €
```

* Un componente resta **sempre legato al suo kit**, anche quando è valorizzato:
  compare sotto la riga del kit, mai come un articolo venduto da solo.
* Se **tutti** i componenti sono valorizzati, la riga del kit resta come
  intestazione **senza importo** (vuoto, non zero: zero direbbe «omaggio»). Il
  cliente ha comprato il kit, e la fattura continua a dirlo.
* **Il totale del documento non cambia mai al variare dell'esposizione**: ogni
  componente è contato una volta sola, o nel prezzo del kit o sulla sua riga.
* **Il nome e le note del kit** sono quelli della riga del kit sul documento. La riga del
  kit in fattura è composta dalla rappresentazione, non è una riga di `fatture_righe`:
  il nome arriva coi pezzi (`attivita_fatturabili.kit_descrizione`, che la generazione
  congela in `kit_descrizione_padre`; un pezzo senza nome del kit ferma la generazione, e
  non ripiega sull'articolo; se i pezzi ne portano due diversi la riga del kit resta una, col nome del
  primo), e le note si agganciano alla `kit_key` dei pezzi (`anchor_tipo = KIT`,
  `target_kit_key`). Il database le scrive una volta sola quando il primo pezzo si lega
  alla sua riga; se il kit si espone su due periodi o due aliquote, escono su ogni riga
  del kit ([Le righe del documento](/guide/righe-del-documento), §4, §5 e §6).

ℹ️ Fino al 2026-10-01 i modi erano due (il flag «esposto in fattura»: spento =
nascosto, acceso = descrittivo); il modo valorizzato è nato quel giorno. Il
dettaglio tecnico è nella pagina della vista
[vendite.vw_fattura_righe_esposte](/dbzero/vendite/views/vw_fattura_righe_esposte).

⚠️ **Non è "la vista di stampa"**: PDF, XML SDI e portale devono leggere **la
stessa** rappresentazione. Altrimenti si producono due uscite dello stesso
documento con dettagli diversi — totali uguali, quindi nulla di irregolare, ma
una divergenza che nessuno ha deciso.

### Quando il documento si congela

Superata la soglia `DRAFT`/`EMESSA`, sulle righe non si può più fare **nulla**:
né `UPDATE`, né `DELETE`, né `INSERT` di righe nuove. Il presidio agisce sugli
**input** (quantità, prezzo, sconto, IVA) e non sull'importo: congelare il solo
importo lascerebbe passare una riga con `qta=999` e `imponibile=500`, incoerente
e indistinguibile da un dato buono.

Ne segue, senza bisogno di altri meccanismi, che **una fattura emessa non cambia
aspetto nel tempo**: cambiare la distinta o le regole dell'articolo non tocca i
documenti già emessi. Rigenerare una fattura passa invece dal reset del lotto, o
da una correzione se la fattura è numerata: tutti e due riscrivono le righe
leggendo le regole correnti.

### Non si numera un documento incoerente

`fn_assign_numero_fattura` è il **punto unico** in cui il progressivo viene
assegnato — `fn_numera_fattura_opz_emessa` delega qui — quindi i controlli messi
lì valgono per qualunque percorso, senza doverli enumerare.

> ⭐ **«Punto unico» vale per i controlli, non per il meccanismo.** Il progressivo
> lo produce il **motore dei registri** (`vendite.registri_fatturazione`), che è lo
> stesso di ordini, DDT, resi e commesse: la fattura non ha una numerazione sua, ha
> il *proprio registro* su un motore condiviso — con la progressione per azienda
> emittente, il reset annuale e la forma del numero prese da lì. Il meccanismo, e
> il criterio per distinguerlo dal catalogo dei formati usato per i codici cliente,
> sta nella guida
> [Numerazione dei documenti e codici](/guide/numerazione-documenti-e-codici).

Rifiuta in tre casi, tutti **prima** di consumare il progressivo:

| Codice                                          | Quando                                                  |
| ----------------------------------------------- | ------------------------------------------------------- |
| `E_FATTURA_SENZA_RIGHE`                         | il documento non ha righe                               |
| `E_FATTURA_CLIENTE_DA_RISOLVERE` | il cliente ha un'altra fattura scartata dallo SDI o in correzione |
| `E_FATTURA_NON_NUMERABILE_INCOERENTE` (**574**) | il documento è incoerente — otto condizioni, qui sotto |

A questi si aggiunge un quarto rifiuto che **non** vive in
`fn_assign_numero_fattura` ma un gradino sopra, in
`fn_numera_fattura_opz_emessa` — e la differenza di sede è voluta. Il primo e il
terzo guardano il documento *in sé*, il secondo le **altre fatture del cliente**;
questo guarda il **rapporto con il documento che si rettifica**.

| Codice                                         | Quando                                                                      |
| ---------------------------------------------- | --------------------------------------------------------------------------- |
| `E_FATTURA_RETTIFICATA_SENZA_NUMERO` (**937**) | il documento rettifica righe di una fattura che **non ha ancora un numero** |

Una nota di credito deve citare numero e data del documento corretto nel blocco
`DatiFattureCollegate` della **TD04**: con il padre senza numero quel blocco non
è compilabile, e la nota nascerebbe già inadatta a partire verso lo SDI. Non è
quindi una questione di ordine cronologico, è una condizione di validità.

Tre proprietà non ovvie del guard:

* **il predicato non guarda la natura, guarda le RIGHE.** Una nota di *debito*
  che rettifica ha lo stesso identico problema e con un predicato sulla natura
  passerebbe; una fattura ordinaria non ha righe con `riga_rettificata_id` e
  quindi non viene mai bloccata. È anche **per riga**: una nota può rettificare
  righe di fatture diverse, e ne basta una senza numero;
* **non usa `vendite.fatture_rettifiche`.** Quel ponte documentale lo popola un
  task della fase DEFINITIVA, che gira *dopo* la numerazione: qui sarebbe sempre
  vuoto. Il legame di riga invece esiste dalla generazione delle righe;
* ⛔ **è fail-closed sulla visibilità.** `fatture` e `fatture_righe` hanno la RLS
  e la funzione è `SECURITY INVOKER`: i JOIN sono `LEFT` e una riga il cui padre
  non è **visibile** conta come bloccante. Il predicato è «non posso dimostrare
  che sia numerata», non «risulta non numerata» — con dei JOIN interni uno zero
  avrebbe voluto dire «via libera» proprio nel caso in cui non si sa.

> ⚠️ **La guardia è il solo presidio di questo caso.** La nota di credito ha il
> suo piano rate (una rata di credito), quindi la coerenza del documento non la
> ferma: senza questa guardia una nota che rettifica una fattura senza numero
> prenderebbe il suo.

**Il lotto numera in id crescente**, e da questo guard in poi non è più una
comodità: il giro è fail-fast, quindi una nota incontrata prima della sua
fattura fermerebbe l'intero step. L'id crescente *è* l'ordine di dipendenza —
perché un accredito sia possibile la merce dev'essere già stata fatturata — ed è
ora esplicito nel task (`sorted()` in `_handle_numera_fatture_task`), non
ereditato dall'`ORDER BY` del repository. ⛔ Il caso **cross-lotto** invece deve
fermarsi: è la ragione per cui la guardia esiste.

Le otto condizioni del documento incoerente non sono un elenco
di controlli scelti a gusto: verificano una **catena continua**, senza anelli
scoperti, fra ciò che il documento dichiara e ciò che lo compone.

```text
righe ──(8)──► riepiloghi IVA ──(5)──► totale_doc ──(6)──► totale_a_pagare ──(3/4)──► rate
                                            │
                                           (7)──► natura del documento
```

1. `totale_a_pagare` è `NULL` — i totali non sono mai stati calcolati;
2. ci sono righe ma **nessun riepilogo IVA**;
3. `totale_a_pagare` diverso da zero e **nessuna rata**, oppure Σ rate ≠
   `totale_a_pagare`, col segno (vale anche per la nota di credito, che ha una
   rata di credito);
4. `totale_a_pagare` uguale a zero ma **esistono rate** (un documento a zero non
   si rateizza);
5. i riepiloghi IVA **non quadrano** con i totali di testata;
6. `totale_a_pagare` **non è la somma dei suoi addendi**
   (`totale_doc` + fondi + arrotondamenti);
7. **il segno contraddice la natura**: una nota di credito con `totale_doc`
   positivo, oppure un altro documento con `totale_doc` negativo. Lo zero è
   ammesso da entrambe le parti. Si guarda il totale del **documento** e non il
   totale a pagare: un credito riportato più grande della fattura porta sotto zero
   ciò che il cliente deve, e il documento resta una fattura
   ([Le eccedenze](/guide/gestione-dei-pagamenti));
8. il riepilogo IVA **non torna con le righe**, codice IVA per codice IVA: una riga
   ha cambiato IVA o importo dopo il ricalcolo. Le altre condizioni non se ne
   accorgono, perché confrontano riepilogo, testata e rate fra loro.

L'errore arriva con **tutti** i motivi insieme, non uno per volta: un solo
rilancio dice all'operatore tutto ciò che manca al documento.

> ⚠️ **Perché prima del progressivo — e una motivazione da non ripetere.** La
> spiegazione comoda è «`nextval` non fa rollback, fallire dopo lascerebbe un buco
> nella numerazione». **In questo modello non è vero**:
> `fn_get_next_progressivo` non usa alcuna sequence — è
> `pg_advisory_xact_lock` + `UPDATE last_numero` su
> `registri_fatturazione_progressivi` — quindi è transazionale e il numero fa
> rollback insieme al documento.
>
> Le ragioni vere sono altre: non si scrive prima di aver validato; un documento
> già rotto non deve entrare in contesa sull'advisory lock del registro; e non si
> dipende dal fatto che il chiamante ripulisca.
>
> **Il danno che il guard evita è l'opposto, ed è irreversibile**: un numero
> fiscale valido su un documento invalido. Una volta numerato il documento è
> DEFINITIVA, i satelliti sono congelati, e **le rate mancanti non si possono più
> aggiungere** a mano: si ripara con una correzione se la fattura non è ancora
> arrivata allo SDI, con una nota di variazione se ci è arrivata. Un salto nella
> sequenza è un'anomalia di registro che si spiega; una fattura sbagliata no.

---

## Il documento che torna indietro: la nota di credito

Il flusso dell'andata è sorgente → commessa → fattura → SDI. La nota di credito è
il **ritorno del valore**, e sta al valore come il reso sta alla merce.

### Natura e canale sono due assi, non uno

La nota di credito **non è un tipo documento fiscale nuovo**: è una **natura**.

| Asse   | Tabella                     | Dice                                                              |
| ------ | --------------------------- | ----------------------------------------------------------------- |
| Canale | `vendite.tipi_doc_fiscale`  | come il documento viaggia (immediata, differita, …)               |
| Natura | `config.nature_doc_fiscale` | cosa il documento **è**: `FATTURA`, `NOTA_CREDITO`, `NOTA_DEBITO` |

Metterla in `tipi_doc_fiscale` avrebbe moltiplicato le righe (ogni canale × ogni
natura) su una colonna che il canale già lo tiene. La fattura porta quindi
`natura_doc_id`, e **il tipo sorgente resta `FATTURA` per entrambe**: è la
ragione per cui, dove le due compaiono insieme, serve la natura per
distinguerle.

⛔ **E non esistono stati `RETTIFICATA`/`NOTA_CREDITO_EMESSA`** sulla fattura
originale: sarebbero una seconda verità accanto al legame di riga, che è il
fatto. La fattura corretta resta nel suo stato.

### La natura la dà il segno del documento

**Un documento che somma negativo è una nota di credito**, comunque siano nate le
sue righe e da qualunque sorgente vengano. Il caso tipico è lo storno di un canone
anticipato già fatturato, quando il contratto cessa a metà periodo
([guida dei contratti §4-bis.4](/guide/gestione-contratti#4-bis4-la-cessazione-e-gli-storni)).

* Il segno si guarda sul **documento**, cioè sul gruppo di attività che diventa una
  testata, non sulla commessa: una commessa può dare più documenti.
* Le attività di natura `FATTURA` di un gruppo a totale negativo diventano
  `NOTA_CREDITO`, e la testata nasce nota di credito con il suo registro e la sua
  serie. Il **documento misto** a totale negativo (uno storno di −300 e una una
  tantum di +50) è **una** nota di credito da −250, con dentro la riga positiva. A
  totale zero o positivo resta una fattura, con la riga negativa.
* Le attività nate già `NOTA_CREDITO` (l'accredito di un reso) restano un gruppo a
  sé: una nota di credito che cita la riga che rettifica, mai compensata in una
  fattura.
* La decisione si prende **una volta per lotto**, prima delle testate, ed è
  reversibile: l'attività battezzata dal segno porta la marca `natura_dal_segno`, e
  quando torna libera (lotto annullato o riportato in bozza, fattura ripulita)
  riprende la natura `FATTURA`. La composizione successiva decide di nuovo.

La nota di credito nata dal segno **cita le fatture** dei periodi che storna:
dallo storno si risale al pezzo addebitato, alla sua riga di fattura e alla fattura,
e da lì esce `DatiFattureCollegate`. Le righe dello storno restano righe normali, non
rettifiche di riga. Se il pezzo stornato non era ancora fatturato, lo storno si
compensa nella stessa fattura e non c'è niente da citare.

La regola sta in
[vendite.fn_lotto_natura_dal_segno](/dbzero/vendite/manual/fn_lotto_natura_dal_segno),
che il giro del backend chiama fra «in lavorazione» e la creazione delle testate; la
citazione in [vendite.fn_popola_fatture_rettifiche](/dbzero/vendite/manual/fn_popola_fatture_rettifiche).

### Il legame è di riga, e l'indice documentale è una proiezione

| Dove                                | Cosa                                      | Quando esiste                                                     |
| ----------------------------------- | ----------------------------------------- | ----------------------------------------------------------------- |
| `fatture_righe.riga_rettificata_id` | il **fatto**: questa riga corregge quella | dalla generazione delle righe                                     |
| `vendite.fatture_rettifiche`        | l'**indice** documento↔documento          | dopo la numerazione, scritto dal task `popola_fatture_rettifiche` |

Non sono due verità: la seconda è la proiezione della prima, idempotente e mai
distruttiva. La differenza che conta è **quando** sono disponibili — ed è il
motivo per cui chi ha bisogno del legame *prima* della numerazione (il guard
`E_FATTURA_RETTIFICATA_SENZA_NUMERO`, il grafo dei passaggi) legge le righe e
non il ponte.

### Nel grafo dei passaggi è un ramo di ritorno

L'**arco N** (fattura rettificata → nota di credito) sta accanto all'arco R
(DDT → Reso) e come quello porta `is_ramo_inverso = true`: compare nel pannello
«Passaggi», ed è **escluso dal grafo forward** che alimenta le liste.

> Nel reso torna la merce, qui torna il valore. Nessuno dei due è un
> avanzamento del flusso.

⛔ **Se fosse entrato nel forward**: la regola della frontiera sceglie l'attivo
più profondo, quindi la nota avrebbe vinto sulla fattura stessa e **ogni riga di
lista avrebbe cambiato frontiera** — senza errori e senza log, solo con un
valore diverso.

La nota che accredita un reso ha anche un secondo genitore: l'**arco S** (reso →
nota di credito), letto dalle righe accreditate del reso
(`resi_righe_accrediti` → attività fatturabile → riga della nota). N e S sono a
grana di **riga**: la nota discende dalla fattura e dal reso che corregge, non
dalla commessa intera.

Per lo stesso motivo la nota **cita** come origini la fattura che corregge e il
reso, e risalendo dal reso la sua bolla e il suo ordine: la regola delle origini,
una per tutte le fatture, sta nella
[guida del modello del documento di vendita](/guide/modello-documento-di-vendita) §7.

⚠️ **La nota di credito può però essere legittimamente la frontiera** di un
ordine o di una commessa: ci si arriva con l'arco **G** (commessa → documento),
che ramo di ritorno non è. È l'ultimo documento nato da quel lavoro. Per questo
il pannello e le celle-lista portano la **natura** della frontiera, non solo il
tipo: senza, etichetterebbero «Fattura» un accredito.

📌 Dettagli d'API: [api_lineage_passaggi.md](../backend/vendite/manual/api_lineage_passaggi.md).

### Le strade, complementari

La nota di credito copre ciò che è già **uscito**. Prima valgono le altre:

* ciò che **non è ancora numerato** torna in bozza col suo lotto
  (`fn_riporta_lotto_a_draft`, §«Rollback di step»);
* ciò che è **numerato e non arrivato allo SDI** si recupera, liberando il numero, o
  si corregge, tenendolo (§«Recuperare i numeri» e §«Correggere una fattura
  numerata»).

⚠️ **Il solo prezzo sbagliato su una fattura inviata oggi non ha una strada.** Una nota di credito nasce dal
reso di merce o da un documento che somma negativo, come lo storno di un canone: non c'è un gesto che
restituisca la differenza di prezzo.

---

## Dashboard operative

> Guida operativa per l'utente finale:
> [Cruscotti fatturazione](/guide/cruscotti-fatturazione) — §7 per i verbi.

### Le superfici

| Rotta                           | Cosa                                                                                                 | Read/Write                 |
| ------------------------------- | ---------------------------------------------------------------------------------------------------- | -------------------------- |
| `/vendite/situazione-aperta`    | Serbatoio **pre-commessa** per fase (preventivi, offerte, ordini, contratti)                         | sola lettura               |
| `/vendite/dashboard-competenza` | **Lente 1** — funnel commessa → fattura per mese di competenza. È il **cockpit**: qui vivono i verbi | lettura + **azioni**       |
| `/vendite/dashboard-backlog`    | **Lente 2** — solo il non-verde, per anzianità                                                       | sola lettura               |
| `/vendite/lotti`                | Registro lotti + drawer diagnostico (fatture, task-run, segnalazioni, stampa/ristampa)               | lettura + azioni per-lotto |
| `/strumenti/code-lavoro`        | Code asincrone: lavori generici e outbox stampa                                                      | lettura + governo job      |

Il read-side delle tre lenti poggia sulle viste `vendite.vw_dash_*` esposte da
endpoint GET sottili: nessuna logica di dominio nel frontend.

### I verbi del cockpit (Lente 1)

Tre azioni, sulle card del funnel, ciascuna con permesso dedicato. **Non esistono
implementazioni «da interfaccia»**: chiamano lo stesso core del batch notturno.

| Verbo                | Endpoint                                         | Permesso                    | Semantica                                                                               |
| -------------------- | ------------------------------------------------ | --------------------------- | --------------------------------------------------------------------------------------- |
| **Approva**          | `POST /vendite/fatturazione/approva-competenza/` | `approva_attivita_commessa` | approva le attività `DA_APPROVARE` del mese (all-or-nothing, idempotente)               |
| **Fattura adesso**   | `POST /vendite/fatturazione/run/`                | `genera_fatture_lotti`      | giro on-demand, corsia differita, **cumulativo su competenza ≤ M**, si ferma a `EMESSA` |
| **Rendi definitive** | `POST /vendite/fatturazione/numera/`             | `numera_fatture_lotti`      | step `DEFINITIVA` sui lotti `EMESSA` del mese: numera **e** accoda la stampa            |

Esiste anche la variante per-lotto `POST /vendite/fatturazione/lotti/<id>/numera/`
(dal drawer lotto) e la ristampa massiva `.../<id>/ristampa/`, ammessa quando le
fatture del lotto sono numerate: lotto definitivo o inviato.

⚠️ **L'invio SDI non è esposto dalla dashboard**: il percorso coperto è
approvazione → fattura → numerazione → stampa.

### Gate fiscale: perché fatturazione e numerazione sono separate

Invariante I-7 del cockpit. `EMESSA` è uno stato **reversibile** (importi
calcolati, nessun numero); `DEFINITIVA` assegna il progressivo dal registro ed è
**irreversibile**. I due verbi hanno quindi **endpoint e permessi distinti**: chi
prepara le fatture non è necessariamente chi si assume la numerazione. Un solo
comando «fattura e numera» eliminerebbe il punto di controllo dove serve.

Corollario sul modello: lo stato della **fattura segue lo stato del lotto**
(`DRAFT → EMESSA → DEFINITIVA`); il salto `DRAFT → DEFINITIVA` **non esiste** per la
fattura nella matrice transizioni. Un constraint trigger DEFERRED
impedisce che lotto e fatture restino disallineati a fine transazione
(`E_LOTTO_FATTURE_STATO_INCOERENTE`).

### Esecuzione asincrona

I verbi di perimetro **non eseguono in-request**: accodano un job in
`dbops.coda_lavori` e rispondono con l'handle. Criterio (invariante I-3):
**1 documento → sincrono, 2+ → background**. La pagina non resta mai bloccata.

| Processo                 | Cadenza     | Ruolo                                                                    |
| ------------------------ | ----------- | ------------------------------------------------------------------------ |
| `run_fatturazione_batch` | notturno    | giro automatico; la corsia **GIORNALIERO** arriva fino alla `DEFINITIVA` |
| `draina_coda_lavori`     | ogni minuto | esegue i job accodati dalla UI, con l'identità dell'operatore (RLS)      |
| `draina_coda_stampa`     | ogni minuto | renderizza i PDF **fuori** dalla transazione fiscale (invariante I-4b)   |

I verbi della dashboard **non sostituiscono** il batch notturno: lo anticipano, e
coprono ciò che il batch lascia all'umano — in primo luogo la numerazione della
fatturazione massiva.

### Su quale corsia finisce il lavoro: `fatturazione_immediata`

Ogni documento porta un flag che decide su quale delle due corsie viene
instradato il lavoro che ne deriva:

| Flag                | Corsia    | `tipo_lotto`  | Arriva a                                             |
| ------------------- | --------- | ------------- | ---------------------------------------------------- |
| `true`              | immediata | `GIORNALIERO` | **`DEFINITIVA`** — numera da sola                    |
| `false` *(default)* | differita | `MASSIVO`     | **`EMESSA`** — la numerazione resta un atto separato |

**Dove si trova** *(dal 27-07-2026)*: `vendite.preventivi`, `vendite.ordini`,
`vendite.contratti`, `vendite.ddt`. Prima esisteva **solo sui preventivi**: le
altre sorgenti esponevano il campo ma con valore costante `false`, quindi solo
un preventivo poteva essere fatturato subito — non per una scelta di dominio,
ma per un buco di modello.

**I consumi non hanno il flag**, ed è deliberato: un consumo è una *misura*,
non un accordo commerciale. La corsia la decide il **contratto** che governa la
fornitura; un flag sulla singola lettura creerebbe lo stesso interruttore in
due posti.

#### Si decide prima del push, e poi non si cambia

Il flag viene letto **una sola volta**, quando il documento entra in commessa, e
propagato alla commessa dove è **parte della chiave di dedup**: è così che le
due corsie restano fisicamente separate (commesse distinte → lotti distinti).

Dopo il push il valore è **inerte** — cambiarlo non sposta il lavoro già
pushato, e il documento è legato a una sola commessa per sempre. Per questo la
modifica è **respinta** dal DB (`E_FATT_IMMEDIATA_NON_MODIFICABILE`): un campo
editabile che non produce effetti sarebbe peggio di un campo bloccato, perché
sembra funzionare.

> **«E se cambio idea dopo?»** Non serve il flag: si usa l'**emissione mirata
> per gruppo fatturabile**, che fattura esattamente le righe di quel documento
> senza toccare il resto della commessa. Due strumenti distinti — il flag è
> *instradamento automatico* deciso a monte, l'emissione mirata è un *atto
> puntuale* dell'operatore, usabile in qualsiasi momento.

⚠️ Il flag **non governa il blocco del prezzo**. L'accoppiamento
`prezzo_bloccato = fatturazione_immediata` esiste **solo sui preventivi**: sulle
altre sorgenti i due valori sono indipendenti.

### Fatturare un documento preciso: l'emissione mirata

Il giro di fatturazione, schedulato o lanciato a mano, pesca **tutto**
l'emittibile di un perimetro. Serviva poter dire: «fattura **questo** preventivo,
adesso, senza trascinare dentro il resto».

#### L'unità di decisione: il gruppo fatturabile

Non è la commessa e non è sempre un documento:

* **non la commessa**, perché è multi-sorgente. Un preventivo e un contratto
  dello stesso cliente, stesso mese, stesso perimetro commerciale finiscono
  nella **stessa** commessa: selezionarla non isola niente;
* **non sempre un documento**, perché le righe della *porta oneri* sono senza
  documento per costruzione.

Un **gruppo fatturabile** è quindi *un documento sorgente* **oppure** *gli oneri
di una commessa*:

```text
Card «Da emettere» (29 attività)
 ├─ PRV-0012              Rossi    5 righe   1.000 €   [Fattura]
 ├─ CTR-0007              Rossi    3 righe     500 €   [Fattura]
 ├─ ORD-0033              Bianchi  8 righe   2.300 €   [Fattura]
 └─ Oneri · commessa #42  Rossi    1 riga      500 €   [Fattura]
```

La seconda forma non è un dettaglio: senza, gli oneri sarebbero **contati** nel
numero della card ma irraggiungibili da qualunque azione mirata — lavoro
invisibile, recuperabile solo dal giro schedulato.

⚠️ **Gli oneri di commessa sono solo quelli senza documento.** Un onere scritto su un
ordine o su una bolla (il trasporto di quell'ordine: vedi
[Gestione Ordini](/guide/gestione-ordini) §3.6 e [Gestione DDT](/guide/gestione-ddt) §3.6)
arriva in commessa **con il suo documento**, ed è nel gruppo di quel documento:
fatturando `ORD-0033` si fattura anche il suo trasporto. Il gruppo «Oneri · commessa»
raccoglie gli addebiti aggiunti dalla commessa, che non riguardano nessun documento.

#### Cosa garantisce

|                                               |                                                                  |
| --------------------------------------------- | ---------------------------------------------------------------- |
| Si fattura **solo** ciò che si è chiesto      | anche se la commessa contiene altro lavoro idoneo                |
| Ciò che non si è chiesto **resta come prima** | stesso stato, ancora fatturabile: nessun effetto collaterale     |
| Si può ripetere                               | prima il preventivo, domani il contratto: due giri che convivono |
| Si ferma a **EMESSA**                         | la numerazione resta l'atto separato «Rendi definitive»          |

#### Il rapporto col flag di corsia

Sono due strumenti distinti, e non vanno sovrapposti:

| Serve a                                         | Strumento                     | Quando                                                          |
| ----------------------------------------------- | ----------------------------- | --------------------------------------------------------------- |
| «questo cliente va **sempre** fatturato subito» | flag `fatturazione_immediata` | **prima** del push, alla creazione o accettazione del documento |
| «fattura **questo**, adesso»                    | emissione mirata              | in qualsiasi momento, anche a lavoro già in commessa            |

Il flag è *instradamento automatico*, deciso a monte e poi immutabile.
L'emissione mirata è un *atto puntuale dell'operatore*. Il caso «cambio idea
dopo» è coperto interamente dalla seconda: nessun intervento sul modello della
commessa.

#### Un documento può produrre più fatture

Il tipo di documento fiscale sta sulla **riga**, non sulla testata: un gruppo con
righe di tipo diverso finisce in **lotti diversi**, quindi in fatture diverse. È
corretto e voluto — l'esito dell'operazione restituisce l'elenco dei lotti
prodotti, non uno solo.

> **Dettaglio tecnico**: il perimetro scelto è **persistito sul lotto**
> (`vendite.fatturazione_lotti_gruppi`), non passato come parametro. È ciò che
> garantisce che un *Rerun* o un *Avanza step* dal drawer del lotto non allarghi
> silenziosamente il perimetro. Nessuna riga per un lotto = nessuna restrizione =
> comportamento del giro schedulato.

### Monitoraggio

* **Badge top bar**: conteggio dei processi vivi dell'operatore + liveness dei
  worker (rosso = drainer fermi). Apre un drawer di riepilogo.
* **Strumenti → Code di lavoro**: due schede — coda lavori (scope per **utente**)
  e coda stampa (scope per **emittente**, via JOIN a `fatture`). Da qui si annulla
  un job `PENDING` o si rimette in coda un job in `ERRORE`/bloccato.
* **Pannello errori della Lente 1**: errori vivi del mese, col codice lotto
  cliccabile che porta al lotto interessato (stesso aggancio dal drill-down).
* Livelli di log: vedi §«Gestione errori e osservabilità».

---

## Gestione errori e osservabilità

Obiettivo: garantire diagnosi rapida e riesecuzione sicura senza perdita di coerenza.

### Tre livelli di log

Il sistema utilizza tre livelli di logging complementari, ciascuno con finalità distinta:

| Log                | Scopo                                    | Risponde a                           | Tabella                                                      |
| ------------------ | ---------------------------------------- | ------------------------------------ | ------------------------------------------------------------ |
| **Error log**      | Eccezioni tecniche con catalogo messaggi | "Cosa non ha funzionato"             | `dbops.error_log`                                            |
| **Event log**      | Timeline eventi di dominio per entità    | "Cosa è successo al lotto/commessa?" | `vendite.event_log`                                          |
| **Log funzionali** | Dettaglio operativo fase/fattura/push    | "Come sta andando questa fase?"      | `fatturazione_lotti_log`, `fatture_log`, `commesse_push_log` |

### vendite.event_log — timeline unificata

Registro in sola aggiunta degli eventi di dominio: una riga non si modifica mai, e si cancella solo quando è **scaduta**, cioè
quando ha superato il suo termine di conservazione (a parte la manutenzione straordinaria del migratore).

* **Evento**: il codice, preso dal catalogo [config.eventi_dominio](/dbzero/config/tabelle/eventi_dominio). Il **dominio**
  (`PIPELINE`, `COMMESSE`) è una proprietà del codice, non della riga
* **Entità**: `LOTTO`, `FATTURA`, `COMMESSA`. Le corse dei task non entrano qui: hanno la loro tabella
* **Di chi è e chi l'ha scritta**: l'azienda e l'utente li ricava il database, non li passa chi chiama. Una riga di cui non si sa
  dire l'azienda è rifiutata
* **Severità**: `INFO`, `WARN`, `ERROR`
* **Correlazione**: `correlation_id` (UUID) lega gli eventi della stessa corsa

### Come funziona il correlation_id

Il `correlation_id` consente di ricostruire la timeline completa di un singolo
run pipeline, collegando tutti gli eventi (start, step, completamento, errore)
in un'unica traccia.

**Ciclo di vita:**

1. `LottoPipelineRunner` ne genera uno nuovo a ogni corsa.
2. Lo scrive su tutti gli eventi di quella corsa, con `fn_log_event()`, e sulle corse dei task che esegue.
3. Il push delle commesse fa lo stesso, per conto suo, sulla riga del giro in `commesse_push_log`.
4. Un evento che non nasce da una corsa, come «riporta in lavorazione», lo lascia `NULL`.

⚠️ **Non è il marchio del lotto** (`lock_batch_id`): quello nasce col lotto e non cambia mai, quindi due corse dello stesso lotto
lo condividono. Quando il runner incatena più passate in un gesto solo, ognuna ha il suo.

**Query di debug:** la timeline si ricostruisce tutta da `correlation_id`
([esempio](#area-tecnica-esempi)).

Eventi emessi dal backend:

| Dominio  | event_code           | Emesso da                  | Quando                                    |
| -------- | -------------------- | -------------------------- | ----------------------------------------- |
| PIPELINE | `PIPELINE_STARTED`   | `LottoPipelineRunner`      | Avvio pipeline lotto                      |
| PIPELINE | `STEP_COMPLETED`     | `LottoPipelineRunner`      | Completamento singolo step                |
| PIPELINE | `PIPELINE_COMPLETED` | `LottoPipelineRunner`      | Pipeline lotto completata                 |
| PIPELINE | `PIPELINE_ERROR`     | `LottoPipelineRunner`      | Errore pipeline (severity ERROR)          |
| COMMESSE | `EMITTIBILITA_FALLITA` | servizio delle commesse  | Dopo il push una commessa non è diventata emittibile (severity WARN) |

Avvio ed esito del push delle commesse non sono eventi: stanno nella riga del giro, in `commesse_push_log`.

Funzione DB: `vendite.fn_log_event()` — interfaccia unificata chiamata dai repository Python.

### Regole operative

1. Le funzioni DB devono alzare errori strutturati tramite `script.fn_log_and_raise_error`.
2. Gli errori di validazione input devono essere distinti da errori runtime/transazionali.
3. Ogni run push/emissione deve produrre log di esito con contatori (`created`, `updated`, `skipped`, `errors`).
4. I servizi backend devono propagare un envelope errore coerente verso API.
5. I servizi Python emettono eventi di dominio su `event_log` nei punti chiave di inizio/fine/errore.

### Riferimenti

* [vendite.event_log](/dbzero/vendite/tabelle/event_log)
* [vendite.fn_log_event](/dbzero/vendite/funzioni/fn_log_event)
* [Messaggi di errore e log](/guide/Messaggi-di-Errore-e-Generazione-Log)
* [vendite.commesse_push_log](/dbzero/vendite/tabelle/commesse_push_log)
* [API run_commesse_push](/backend/vendite/manual/api_run_commesse_push)

---

## Concorrenza e idempotenza

Obiettivo: evitare duplicazioni o race condition su push ed emissione.

Regole tecniche:

1. Creazione/riuso commessa serializzata con advisory lock in `fn_get_or_create_commessa`.
2. Upsert righe commessa idempotente su `(commessa_id, segment_key)`.
3. Emissione verso AF idempotente sulla riga di commessa (`commessa_attivita_id`, unica).
4. Se una riga AF risulta già fatturata, l'update deve essere bloccato.
5. Endpoint di orchestrazione protetti da `Idempotency-Key`.

---

## Scheduling e orchestrazione

Il flusso è pensato per esecuzione schedulata e on-demand.

L'orchestrazione runtime è applicativa (Python/Django): il database mantiene stato, regole e log di dominio.

### Job e classi orchestranti

| Job                   | Classe Python                                                     | Protezione concorrenza              | Frequenza tipica            |
| --------------------- | ----------------------------------------------------------------- | ----------------------------------- | --------------------------- |
| Push commesse         | `CommessaPushOrchestrator`                                        | Advisory lock PostgreSQL            | Alta (minuti)               |
| Emissione da commesse | `PipelineStepExecutor` (task `pull_attivita_da_commessa_default`) | Stato lotto `IN_ESECUZIONE` + guard | Integrata in pipeline lotto |
| Pipeline lotti        | `LottoPipelineRunner`                                             | Stato lotto `IN_ESECUZIONE` + guard | Batch controllato           |

### Guardrail operativi

* evitare sovrapposizione di job sullo stesso perimetro BA/utility/competenza;
* `CommessaPushOrchestrator`: advisory lock impedisce run concorrenti (stato `SKIPPED` se lock non acquisito);
* `LottoPipelineRunner`: lotto in `IN_ESECUZIONE` rifiuta nuovo avvio (`E_PIPELINE_LOTTO_IN_ESECUZIONE`);
* prevedere retry controllato solo su step idempotenti;
* mantenere la policy di retry/backoff nel layer orchestratore Python (non nelle funzioni SQL);
* monitorare timeline `event_log` per identificare run bloccati o anomali.

---

## Volumetrie e performance

Per ambienti ad alto volume, adottare queste linee guida:

1. Eseguire push/emissione in chunk (`limit/offset` o finestre per ID).
2. Limitare il perimetro per competenza, BA, utility, emittente.
3. Monitorare tempi medi per fase e cardinalità righe processate.
4. Verificare periodicamente piani query e indici su tabelle `commesse_*` e `attivita_fatturabili`.
5. Definire soglie operative per split automatico dei lotti massivi.

KPI minimi:

* righe push/minuto
* righe emesse/minuto
* percentuale scarti/errori
* tempo medio run per fase

---

## Checklist pre-esecuzione

1. Sorgenti attive e coerenti in `config.sorgenti` (ambito push commessa).
2. Funzioni commessa installate/allineate:
   * `fn_get_or_create_commessa`
   * `fn_upsert_commessa_attivita`
   * `fn_list_commesse_emittibili`
   * `fn_emit_attivita_fatturabili_da_commessa`
3. Seed/lookup stati commessa coerente (`vendite.stati_commessa`).
4. Pipeline lotti fatturazione configurata (`vendite.fatturazione_pipeline`).
5. Transizioni stati documento configurate in `config.stati_doc_fiscale_transizioni`.
6. Task registry DBOps coerente con i task fatturazione effettivamente abilitati.

---

## Area tecnica — esempi

**La timeline di un run pipeline** — un solo `correlation_id` tiene insieme
start, step, completamento ed errore. Si legge da una riga qualunque della corsa, per esempio dal suo `PIPELINE_STARTED`:

```sql
SELECT event_time, event_code, severity, entity_type, entity_id, payload
FROM vendite.event_log
WHERE correlation_id = '<uuid-della-corsa>'
ORDER BY event_time;
```

**Le tre domande di controllo prima di un giro** — cosa è emettibile nel mese, cosa è rimasto non
emesso su una commessa, e com'è fatta la pipeline di una corsia:

```sql
-- Commesse emittibili nel mese
SELECT *
FROM vendite.fn_list_commesse_emittibili(
  p_competenza_mese => DATE '2026-02-01',
  p_limit => 100
);

-- Righe di una commessa non ancora emesse
SELECT *
FROM vendite.fn_list_commessa_attivita(
  p_commessa_id => 12345,
  p_stato_emissione => 'NON_EMESSA',
  p_limit => 200,
  p_offset => 0
);

-- Step pipeline lotto per tipo MASSIVO
SELECT stato_doc_fiscale_id, descrizione, ordine
FROM vendite.fn_list_fatturazione_pipeline_steps('MASSIVO', 1, 20);
```

---

## Risultato atteso

Il processo risulta separato in due livelli chiari:

* livello business-operativo: sorgenti -> commesse -> commesse_attivita;
* livello fiscale-documentale: attivita_fatturabili -> lotti -> fatture.

Questa separazione migliora controllo, idempotenza e tracciabilità dei flussi.

---
{% include-markdown "signature-core.md" %}
