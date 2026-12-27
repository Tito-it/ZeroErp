# ZeroERP — Gestione privacy (GDPR)

> Documento di sviluppo generale — **bozza da approfondire sul DB reale**
> Stato: da progettare · Creato: 05-12-2026 · Rivisto: 27-12-2026 (il posto nella roadmap)
> **Il posto nell'ordine degli sviluppi** (Tid, 27-12-2026): la privacy è il **passo 3** della [roadmap](a-roadmap-2026.md), l'ultimo come costruzione. Si possono anticipare l'analisi sul DB reale (§8) e il lotto 1 (§6); i lotti sui clienti devono esserci prima che il negozio dell'area clienti apra a clienti privati veri.
> I nomi di tabelle, schemi e funzioni sono **proposte**: vanno verificati e adattati allo schema effettivo (vedi §8, piano di analisi per Codex).

---

## 1. Scopo e perimetro

ZeroERP non "è conforme" al GDPR in sé: gli obblighi ricadono su chi tratta i dati, cioè l'azienda che usa ZeroERP (titolare) e chi lo ospita o gestisce (responsabile). Il gestionale deve però **mettere a disposizione gli strumenti** per rispettarli (privacy by design, art. 25).

In perimetro:
- dati personali di persone fisiche: clienti e fornitori persone fisiche, ditte individuali, professionisti, referenti di aziende, utenti del sistema, dipendenti (`risorse_umane`);
- dati derivati: audit, storico, righe temporali, log, export, allegati;
- dati inviati all'AI.

Fuori perimetro:
- i dati di persone giuridiche (P.IVA di società, ragione sociale), che non sono dati personali, salvo i referenti collegati;
- la consulenza legale, perché le regole di conservazione vanno validate con un consulente privacy o fiscale.

---

## 2. Riferimenti normativi (da validare)

| Riferimento             | Contenuto                                                | Impatto su ZeroERP                              |
| ----------------------- | -------------------------------------------------------- | ----------------------------------------------- |
| GDPR art. 5             | Minimizzazione, limitazione della conservazione          | Regole di conservazione per categoria           |
| GDPR art. 12.3          | Risposta all'interessato entro 1 mese                    | Registro richieste con scadenza                 |
| GDPR art. 15 / 20       | Accesso e portabilità                                    | Export dati del soggetto                        |
| GDPR art. 17            | Cancellazione (con eccezioni per obbligo legale, 17.3.b) | Anonimizzazione + blocchi legali                |
| GDPR art. 18 / 21       | Limitazione e opposizione                                | Flag di limitazione/opposizione                 |
| GDPR art. 25            | Privacy by design / by default                           | Tutto il documento                              |
| GDPR art. 28            | Responsabile: a fine contratto cancella o restituisce    | Deprovisioning istanza                          |
| GDPR art. 30            | Registro dei trattamenti                                 | Supporto documentale                            |
| GDPR art. 32            | Sicurezza del trattamento                                | Permessi, mascheramento, log                    |
| Codice Civile art. 2220 | Conservazione 10 anni delle scritture contabili          | Blocco legale su soggetti con documenti fiscali |

---

## 3. Principi di progetto

1. **Coerenza con lo Sviluppo Concentrico**: la logica privacy vive in PostgreSQL (schema dedicato, funzioni, trigger). Backend e frontend la invocano soltanto.
2. **Catalogo prima di tutto**: nessuna funzione privacy conosce le colonne "a mano". Tutto passa da un catalogo dei dati personali (come `ui.lista_colonna` per le liste).
3. **Nessuna cancellazione automatica silenziosa**: i job individuano e propongono, un utente autorizzato conferma.
4. **Anonimizzare, non cancellare**: nei gestionali le righe sono legate da FK e documenti. Si sostituiscono i valori personali, la riga resta.
5. **Lo storico è dato personale**: audit, `storico` e versioni temporali vanno trattati come le tabelle vive.
6. **Ogni funzione privacy ha test pgTAP**, in particolare quelli che verificano che nessun dato personale sopravviva dopo l'anonimizzazione.

---

## 4. Componenti

### P-1 · Catalogo dei dati personali

Schema proposto: `privacy`.

```sql
-- Categorie di dato personale
CREATE TABLE privacy.categoria_dato (
    codice          text PRIMARY KEY,      -- 'IDENTIFICATIVO', 'CONTATTO', 'FISCALE', 'BANCARIO', 'TECNICO_LOG', ...
    descrizione     text NOT NULL,
    sensibile_art9  boolean NOT NULL DEFAULT false  -- dati particolari (salute ecc.): presumibilmente assenti
);

-- Mappa colonna → categoria → strategia di anonimizzazione
CREATE TABLE privacy.colonna_personale (
    schema_nome       text NOT NULL,
    tabella_nome      text NOT NULL,
    colonna_nome      text NOT NULL,
    categoria         text NOT NULL REFERENCES privacy.categoria_dato,
    strategia_anonim  text NOT NULL,       -- 'NULL', 'VALORE_FISSO', 'HASH', 'GENERALIZZA', 'NESSUNA'
    valore_fisso      text,
    note              text,
    PRIMARY KEY (schema_nome, tabella_nome, colonna_nome)
);
```

Da prevedere:
- un test pgTAP che fallisce se una colonna con nome "sospetto" (`codice_fiscale`, `email`, `telefono`, `cognome`, `iban`, `indirizzo`…) non è catalogata. È una rete di sicurezza contro le colonne nuove dimenticate;
- un collegamento a Liquibase: ogni changeset che aggiunge colonne personali aggiorna il catalogo.

### P-2 · Identificazione del soggetto interessato

Va definito **chi è una persona fisica** in `anagrafiche`:
- un flag o una natura giuridica che distingue persona fisica, ditta individuale e persona giuridica;
- i referenti delle aziende come soggetti a sé stanti;
- gli utenti e i dipendenti tramite `risorse_umane_auth_user`.

Serve una funzione che, dato un soggetto, restituisca **tutte le righe collegate** in tutti gli schemi (navigazione delle FK guidata dal catalogo). È la base per P-3 e P-5.

### P-3 · Anonimizzazione (incluso lo storico)

```sql
privacy.anonimizza_soggetto(p_soggetto_id bigint, p_motivo text, p_richiesta_id bigint DEFAULT NULL)
```

Comportamento:
1. verifica dei **blocchi legali** (P-4); se attivi, rifiuta o anonimizza solo le colonne non vincolate;
2. applica la strategia di ogni colonna catalogata, sulle tabelle vive;
3. applica la stessa trasformazione a:
   - **tabelle di audit** alimentate dai trigger (`app.jwt_user`),
   - schema **`storico`**,
   - **righe temporali** (`WITHOUT OVERLAPS`): tutte le versioni del periodo, non solo quella corrente;
4. registra l'**evento** di anonimizzazione (chi, quando, perché, quale richiesta) **senza i valori originali**;
5. impedisce che i trigger di audit ricopino i valori originali durante l'operazione (GUC di contesto dedicato, ad es. `app.privacy_op = 'anonimizzazione'`).

Punti delicati:
- vincoli `UNIQUE` sulle colonne anonimizzate: un valore fisso uguale per tutti può violarli; valutare un hash o un valore con suffisso;
- vincoli temporali: aggiornare le righe storiche non deve violare `WITHOUT OVERLAPS`;
- dati denormalizzati sui documenti (nome cliente copiato in testata): **sui documenti fiscali vanno conservati** (vedi P-4);
- allegati e file su disco collegati al soggetto.

### P-4 · Conservazione e blocchi legali

```sql
CREATE TABLE privacy.regola_conservazione (
    categoria         text REFERENCES privacy.categoria_dato,
    contesto          text NOT NULL,        -- 'DOCUMENTO_FISCALE', 'CONTATTO_COMMERCIALE', 'MARKETING', 'LOG_ACCESSI', ...
    durata            interval NOT NULL,
    base_giuridica    text NOT NULL,        -- es. 'art. 2220 c.c.', 'consenso', 'legittimo interesse'
    azione_scadenza   text NOT NULL         -- 'ANONIMIZZA', 'SEGNALA', 'NESSUNA'
);
```

- **Blocco legale**: un soggetto con documenti fiscali (fatture, DDT, ordini fatturati) non è anonimizzabile su quei dati prima di 10 anni dalla data del documento. Il blocco va calcolato, non flaggato a mano.
- **Job periodico** (pg_cron o un job applicativo): individua i soggetti con dati scaduti e li mette in una **coda di approvazione**, senza eseguire nulla da solo.
- Dati senza vincoli (prospect mai diventati clienti, contatti marketing, log oltre la soglia): anonimizzabili alla scadenza.

### P-14 · Cessazione del trattamento per emittente

**Contesto ZeroERP.** L'anagrafica del soggetto (dati principali, P.IVA, codice fiscale di persona o ditta) è **comune** a tutte le società emittenti. I **ruoli** (cliente, fornitore e gli altri ruoli di sistema) sono invece **per emittente** e separati tramite RLS. Ogni emittente è un titolare distinto, con tempi di conservazione propri: per l'emittente A i termini possono essere scaduti, per B no.

> ⚠️ (2026-12-21) Oggi i ruoli **non** sono tutti per emittente. Il ruolo sul soggetto è uno per tipo e vale per tutte le aziende; hanno un'azienda il cliente, attraverso il billing account, e il reseller, che ha una riga per azienda ([brief-db-reseller](../work-done/2026/brief-db-reseller.md) §7.6). Fornitore, venditore e distributore lo diventeranno ([brief-db-fornitore-per-azienda](../work-done/2026/brief-db-fornitore-per-azienda.md) e [brief-db-venditore-distributore-per-azienda](brief-db-venditore-distributore-per-azienda.md), due brief dal 2026-12-27: il primo è chiuso, il fornitore ha una riga per azienda, il secondo non è iniziato); vettore, PSP e istituto di credito no.

**Principio.** Il soggetto non si cancella finché almeno un emittente ha una base giuridica per trattarlo. Per l'emittente i cui termini sono scaduti si **chiude il trattamento**: perde la relazione, non il soggetto.

```sql
privacy.cessa_trattamento(
    p_soggetto_id  bigint,
    p_emittente_id bigint,
    p_motivo       text,
    p_richiesta_id bigint DEFAULT NULL
)
```

Comportamento:
1. **Verifica dei blocchi legali dell'emittente** (P-4): documenti fiscali di quell'emittente entro i termini di conservazione. I dati vincolati restano; si procede solo su quelli liberi.
2. **Chiusura dei ruoli** dell'emittente sul soggetto, con uno stato dedicato (es. `CESSATO_PRIVACY`), data e riferimento a richiesta o regola.
3. **Anonimizzazione o cancellazione dei dati propri del ruolo**: referenti, contatti, note, condizioni commerciali, consensi, allegati. Si applica anche ad audit, `storico` e versioni temporali di quelle righe (stessa logica di P-3).
4. **Revoca della visibilità via RLS**: l'emittente non vede più il soggetto in liste, ricerche e lookup, e non può collegarlo a nuovi documenti.
5. **Evento registrato** in modo analogo a P-3 (chi, quando, perché, per quale emittente), senza valori personali.

**Ultimo emittente.** Si mantiene (o si calcola) il numero di emittenti con un ruolo attivo **o** con un blocco legale ancora valido sul soggetto. Quando arriva a zero, il soggetto entra nella coda di approvazione per l'**anonimizzazione completa dell'anagrafica comune** (P-3).

**Ricerca anti-duplicati "cieca".** La visibilità comune dell'anagrafica serve a evitare i doppioni, ma non deve aggirare la cessazione:
- un emittente **senza ruolo attivo** sul soggetto non può sfogliarlo né cercarlo liberamente;
- può solo **verificare un identificativo esatto** (CF o P.IVA) tramite una funzione `SECURITY DEFINER` che restituisce esistenza e id da collegare, senza esporre gli altri dati;
- un nuovo rapporto dell'emittente con quel soggetto genera un **ruolo nuovo** con una nuova base giuridica. I dati del ruolo cessato **non vengono recuperati**.

**Schizzo RLS (da adattare):**

```sql
-- Visibilità dell'anagrafica comune: solo se l'emittente corrente ha un ruolo non cessato
CREATE POLICY soggetto_visibile_emittente ON anagrafiche.soggetto
    FOR SELECT
    USING (
        EXISTS (
            SELECT 1
            FROM anagrafiche.ruolo r                      -- nome tabella da verificare
            WHERE r.soggetto_id  = soggetto.id
              AND r.emittente_id = current_setting('app.emittente_id')::bigint  -- GUC da verificare
              AND r.stato       <> 'CESSATO_PRIVACY'
        )
    );

-- Verifica cieca per il collegamento
CREATE FUNCTION anagrafiche.verifica_identificativo(p_cf text, p_piva text)
RETURNS bigint                -- id del soggetto o NULL, nessun altro dato
LANGUAGE sql SECURITY DEFINER ...;
```

**Premessa giuridica (da validare).** La condivisione dell'anagrafica tra le società del gruppo è a sua volta un trattamento e richiede una base giuridica documentata: contitolarità (art. 26 GDPR) o legittimo interesse infragruppo. È la premessa che rende difendibile l'intero schema.

### P-5 · Accesso e portabilità

```sql
privacy.esporta_soggetto(p_soggetto_id bigint) RETURNS jsonb
```

- Usa il catalogo (P-1) e la navigazione del soggetto (P-2).
- Output strutturato per schema e tabella, leggibile ed esportabile in JSON o CSV.
- L'export stesso viene registrato (P-8).

### P-6 · Limitazione e opposizione

- Flag sul soggetto: `limitazione_trattamento`, `opposizione_marketing`, con data e riferimento alla richiesta.
- Effetti: esclusione da liste marketing ed esportazioni commerciali, blocco dell'invio all'AI esterna, e sola lettura sui dati in limitazione dove sensato.

### P-7 · Consensi (rilevante per il canale Shop B2C)

```sql
CREATE TABLE privacy.consenso (
    id                bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    soggetto_id       bigint NOT NULL,
    finalita          text NOT NULL,        -- 'MARKETING_EMAIL', 'PROFILAZIONE', ...
    stato             text NOT NULL,        -- 'DATO', 'REVOCATO'
    fonte             text NOT NULL,        -- 'SHOP', 'MODULO_CARTACEO', 'BACKOFFICE'
    versione_informativa text NOT NULL,
    periodo           tstzrange NOT NULL    -- coerente con il modello temporale
);
```

Per il solo B2B ha priorità bassa.

### P-8 · Log di accessi ed export

- L'audit esistente traccia le **scritture**. Vanno aggiunti:
  - export di dati personali (liste, CSV, `esporta_soggetto`);
  - consultazioni di dati personali da parte dell'AI;
  - eventualmente le letture di categorie critiche (dati bancari).
- Il log stesso ha una regola di conservazione (P-4).

### P-9 · Mascheramento per ruolo

- Si integra con il modello permessi esistente (TUTTO / LETTURA / BLOCCATO per area).
- Livello aggiuntivo **a colonna** per categoria: alcuni ruoli vedono il codice fiscale o l'IBAN mascherato (`RSSMRA***`).
- Realizzazione: funzioni di lettura o viste che applicano la maschera in base al contesto utente (GUC), coerenti con RLS/ABAC.

### P-10 · AI

L'astrazione dei provider (`integrazione-ai.md`) esiste già. Va aggiunto:
- **policy per azienda**: `SOLO_LOCALE` (Ollama) / `ESTERNO_UE` / `ESTERNO`;
- **filtro in uscita**: prima dell'invio a un provider esterno le colonne catalogate vengono mascherate o pseudonimizzate secondo la categoria, e reidentificate nella risposta se serve;
- **registro invii**: cosa è stato inviato, a quale provider, per quale utente (senza conservare i contenuti oltre il necessario);
- soggetti in limitazione (P-6): mai inviati a provider esterni.

### P-11 · Backup e deprovisioning dell'istanza

- Documentare la **rotazione dei backup**: un dato anonimizzato sparisce dai backup solo alla loro scadenza.
- Procedura di **fine contratto** (se ZeroERP è ospitato da te): export completo, poi cancellazione di database, file, log e backup, poi attestazione scritta.

### P-12 · Registro delle richieste degli interessati

```sql
CREATE TABLE privacy.richiesta (
    id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    soggetto_id   bigint,
    tipo          text NOT NULL,     -- 'ACCESSO', 'PORTABILITA', 'CANCELLAZIONE', 'RETTIFICA', 'LIMITAZIONE', 'OPPOSIZIONE'
    ricevuta_il   date NOT NULL,
    scadenza      date GENERATED ALWAYS AS (ricevuta_il + 30) STORED,  -- art. 12.3: 1 mese (verificare calcolo)
    stato         text NOT NULL,     -- 'APERTA', 'EVASA', 'RESPINTA'
    esito_note    text
);
```

Collegare P-3, P-5 e P-6 alla richiesta che li ha originati.

### P-13 · Documentazione per chi adotta ZeroERP

- Pagina Zensical "Privacy": dati trattati, funzioni disponibili, limiti (backup, blocchi legali).
- Modelli: voci di esempio per il registro dei trattamenti, schema di DPA per l'hosting.

---

## 5. Decisioni aperte

| ID   | Decisione                                                                         | Note                                                                    |
| ---- | --------------------------------------------------------------------------------- | ----------------------------------------------------------------------- |
| D-1  | Nome e collocazione dello schema (`privacy` dedicato o dentro `core`)             |                                                                         |
| D-2  | Come si identifica la persona fisica in `anagrafiche`                             | Flag, natura giuridica, tabella dedicata?                               |
| D-3  | Titolare per `azienda_id`: ogni entità fiscale del gruppo è un titolare distinto? | Impatta su registro, richieste e consensi                               |
| D-4  | Strategia di anonimizzazione per i campi `UNIQUE`                                 | Hash vs valore con suffisso                                             |
| D-5  | Trattamento delle righe temporali e dello schema `storico`                        | Update in place vs ricostruzione                                        |
| D-6  | Blocco legale: da quale data parte il conteggio dei 10 anni e su quali documenti  | Validare con un consulente                                              |
| D-7  | Job di conservazione: pg_cron o job applicativo                                   |                                                                         |
| D-8  | Mascheramento: viste, funzioni o livello API                                      | Coerenza con RLS/ABAC                                                   |
| D-9  | Granularità del log letture (tutto, solo export, solo categorie critiche)         | Costo vs utilità                                                        |
| D-10 | Filtro AI: pseudonimizzazione reversibile o mascheramento semplice                |                                                                         |
| D-11 | Confine tra dati dell'anagrafica comune e dati propri del ruolo (P-14)            | Elenco colonna per colonna: cosa resta, cosa si elimina alla cessazione |
| D-12 | Contatore degli emittenti attivi sul soggetto: materializzato o calcolato         | Calcolato è più sicuro, materializzato più veloce                       |
| D-13 | Visibilità dell'anagrafica comune per emittenti senza ruolo: oggi è libera?       | Passaggio alla verifica cieca per identificativo esatto                 |
| D-14 | Base giuridica della condivisione infragruppo dell'anagrafica                     | Contitolarità o legittimo interesse — validare con un consulente        |

---

## 6. Ordine di costruzione proposto

1. **Lotto 1, fondamenta**: P-1 catalogo + test "colonne sospette non catalogate", e P-2 identificazione del soggetto.
2. **Lotto 2, il punto critico**: P-3 anonimizzazione, incluso storico, audit e temporale, con P-4 blocchi legali e P-14 cessazione per emittente (stessa logica applicata al singolo ruolo). La revisione RLS dell'anagrafica comune (D-13) va fatta qui.
3. **Lotto 3, diritti dell'interessato**: P-5 export, P-6 limitazione, P-12 registro richieste.
4. **Lotto 4, controllo**: P-8 log export, P-9 mascheramento.
5. **Lotto 5, AI e canali**: P-10 filtro AI, P-7 consensi (quando lo Shop B2C diventa attivo).
6. **Lotto 6, contorno**: P-4 job di conservazione, P-11 procedure, P-13 documentazione.

I lotti 1 e 2 toccano la struttura del DB e lo storico: rimandarli aumenta il costo.

---

## 7. Test pgTAP minimi

- [ ] Ogni colonna con nome sospetto è presente in `privacy.colonna_personale`.
- [ ] Dopo `anonimizza_soggetto`, nessun valore originale del soggetto è presente in: tabelle vive, audit, `storico`, versioni temporali.
- [ ] L'anonimizzazione non genera nuove righe di audit contenenti i valori originali.
- [ ] Un soggetto con documenti fiscali entro i 10 anni non viene anonimizzato sui dati vincolati.
- [ ] `esporta_soggetto` restituisce tutte le tabelle catalogate in cui il soggetto compare.
- [ ] I vincoli `UNIQUE` e `WITHOUT OVERLAPS` restano validi dopo l'anonimizzazione.
- [ ] Un soggetto in limitazione non è esportabile verso il provider AI esterno.
- [ ] Le maschere per ruolo si applicano secondo il contesto utente.
- [ ] Dopo `cessa_trattamento(soggetto, A)`, l'emittente A non vede il soggetto in liste, ricerche e lookup.
- [ ] Dopo la cessazione, l'emittente B continua a vedere e usare il soggetto senza differenze.
- [ ] Dopo la cessazione, i dati propri del ruolo di A non sono presenti in tabelle vive, audit, `storico` e versioni temporali.
- [ ] La verifica cieca per CF/P.IVA restituisce solo l'id, nessun altro dato.
- [ ] Un nuovo ruolo di A sullo stesso soggetto non recupera dati del ruolo cessato.
- [ ] Quando nessun emittente ha più ruolo attivo né blocco legale, il soggetto entra in coda di anonimizzazione completa.

---

## 8. Piano di analisi per Codex (sul DB reale)

Obiettivo: trasformare questa bozza in un progetto aderente allo schema effettivo. Attività suggerite, in ordine:

1. **Inventario colonne candidate**: query su `information_schema.columns` / `pg_catalog` di tutti gli schemi, con euristica sui nomi (`nome`, `cognome`, `ragione_sociale`, `codice_fiscale`, `partita_iva`, `email`, `pec`, `telefono`, `cellulare`, `indirizzo`, `cap`, `iban`, `data_nascita`, `note`…). Output: tabella proposta per `privacy.colonna_personale`, da rivedere a mano.
2. **Mappa delle copie**: individuare tabelle di audit, schema `storico`, tabelle temporali e colonne denormalizzate (es. anagrafica copiata sui documenti).
3. **Grafo delle FK** a partire da `anagrafiche` (e dai referenti/utenti): quali tabelle raggiunge un soggetto.
4. **Trigger di audit**: come catturano i valori, e come impedire la ricopiatura durante l'anonimizzazione.
5. **Vincoli critici**: `UNIQUE`, `EXCLUDE`, `WITHOUT OVERLAPS` sulle colonne candidate.
6. **Documenti fiscali**: quali tabelle e date determinano il blocco legale.
7. **Punti di uscita dei dati**: endpoint di export, liste esportabili, tool MCP dell'AI Assistant.
8. **Anagrafica comune e ruoli per emittente**: individuare la tabella del soggetto, le tabelle dei ruoli, le policy RLS attuali e il GUC dell'emittente corrente. Verificare se oggi un emittente senza ruolo può vedere o cercare un soggetto, e classificare le colonne tra "anagrafica comune" e "propria del ruolo" (D-11, D-13).
9. Per ogni punto: aggiornare le **Decisioni aperte** (§5) con una proposta motivata, senza implementare prima della revisione.

> Regola per l'agente: in questa fase **solo lettura e analisi**. Nessuna modifica al DB, nessuna cancellazione, nessun changeset Liquibase senza approvazione esplicita.

---

## 9. Note

- Le durate di conservazione e i blocchi legali vanno validati da un consulente privacy o fiscale prima del rilascio.
- Aggiornare la Mappa Concentrica con un nuovo cantiere "privacy" e il relativo debito dichiarato.