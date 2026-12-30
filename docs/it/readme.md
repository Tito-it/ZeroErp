# ZeroERP

> **Ultimo aggiornamento**: 29 dicembre 2026

**ERP open-source per aziende italiane, progettato con approccio DB-first e sviluppo concentrico.**

ZeroERP nasce da esperienza diretta su sistemi gestionali in contesti utilities e PMI.
L'obiettivo e` ridurre la complessita` superflua mantenendo rigore su dati, regole e tracciabilita`.

---

## Stato progetto

> **Sviluppo attivo — DB, backend e frontend operativi su core, anagrafiche, catalogo, ciclo attivo completo (preventivi, offerte, contratti, ordini, DDT, resi, fatture, commesse), pratiche, documenti e presentazione configurabile. Non ancora rilasciato per produzione.**
>
> *Ultima revisione: **26 dicembre 2026**.*
>
> La fotografia dettagliata, lo stato per componente e la roadmap sono mantenuti in
> un'unica fonte: la [Mappa Concentrica](mappa-concentrica.md) (stato per anello +
> sezione Roadmap), con la storia datata nel suo
> [changelog](dev/mappa-concentrica-changelog.md). Qui sotto solo uno snapshot.

---

## Indice

- [ZeroERP](#zeroerp)
  - [Stato progetto](#stato-progetto)
  - [Indice](#indice)
  - [Filosofia](#filosofia)
  - [Sviluppo Concentrico](#sviluppo-concentrico)
  - [Architettura](#architettura)
  - [Stack Tecnologico](#stack-tecnologico)
  - [Struttura del Database](#struttura-del-database)
  - [Motore Pratiche](#motore-pratiche)
  - [Stato dello Sviluppo](#stato-dello-sviluppo)
  - [Installazione](#installazione)
  - [Struttura Repository](#struttura-repository)
  - [Roadmap](#roadmap)
  - [Documentazione](#documentazione)
  - [Licenza](#licenza)
  - [Autore](#autore)

---

## Filosofia

ZeroERP adotta un modello **DB-first**:

- le regole critiche vivono nel database (vincoli, funzioni, trigger);
- Django orchestra i processi e espone API;
- la UI e` uno strato esterno, non il punto dove si decide la coerenza del dominio.

Principi guida:

- tracciabilita` operativa end-to-end;
- linguaggio dati coerente tra domini;
- crescita incrementale senza duplicare regole tra strati.

---

## Sviluppo Concentrico

Lo sviluppo concentrico e` una proposta progettuale: si consolida un nucleo comune e si cresce per anelli successivi.

Punti chiave:

- il nucleo e` stabile ma evolvibile quando emergono limiti reali;
- gli strati esterni dipendono da quelli interni, non il contrario;
- le integrazioni sono ridotte e semplificate tramite protocollo condiviso.

Approfondimento:

- [Manifesto (IT)](sviluppo-concentrico.md)
- [Manifesto (EN)](../en/sviluppo-concentrico.md)
- [Vocabolario](sviluppo-concentrico-vocabolario.md)

---

## Architettura

```
Frontend Vue 3 (presentazione, zero logica business)
    |
API REST Django (orchestrazione, permessi, endpoint)
    |
PostgreSQL (nucleo dominio: regole, workflow, audit)
```

Scelte architetturali:

- business logic critica nel DB;
- orchestrazione applicativa nel backend;
- isolamento per istanza organizzativa (non multi-tenant condiviso).

---

## Stack Tecnologico

| Componente         | Tecnologia                                                   | La versione si legge da                         |
| ------------------ | ------------------------------------------------------------ | ----------------------------------------------- |
| Database           | PostgreSQL, con PostGIS, pgTAP, pgAgent, plpgsql_check       | i workflow di CI (`.github/workflows/`)         |
| Versioning DB      | Liquibase Community (Java 17)                                | [workflow Liquibase](liquibase-setup-workflow.md) |
| Backend            | Django + Django REST Framework, Redis come cache, WeasyPrint per i PDF | `backend/requirements.in`                 |
| Linguaggio backend | Python                                                       | `.python-version`                               |
| Frontend           | Vue 3, Vite, PrimeVue, Pinia                                 | `frontend/package.json` (Node in `engines.node`) |
| Tooling docs/dev   | Zensical + preprocess docs, pre-commit, Docker               | `requirements.txt` in radice                    |

⛔ I numeri di versione non si ricopiano qui: un numero scritto in due posti ne ha sempre uno
stantio, e quello senza presidio è il documento.

---

## Struttura del Database

Il database e` organizzato per schemi funzionali principali:

- `anagrafiche`
- `catalogo`
- `acquisti`
- `vendite`
- `magazzino`
- `pagamenti`
- `contabilita` (⛔ nome di schema, vuoto — vedi nota sotto)
- `config`
- `storico`
- `documenti`
- `script`, `dbops`, `maintenance`, `internal`

Le migrazioni correnti sono mantenute in `db/changelog/migrations_v2/`.

---

## Motore Pratiche

Il motore pratiche e` il nucleo di workflow operativo:

- modella processi e stati;
- gestisce prerequisiti e avanzamenti;
- mantiene audit trail e tracciabilita`.

Il modello e` pensato per supportare processi non lineari e gestione multi-reparto.

---

## Stato dello Sviluppo

Uno snapshot per orientarsi. Per il dettaglio per componente, lo stato per anello, i
numeri e la roadmap fa fede la [Mappa Concentrica](mappa-concentrica.md); la storia
datata è nel suo [changelog](dev/mappa-concentrica-changelog.md).

**Fondamenta**

- **Database**: operativo — `daterange` nativo, automazioni parametriche (audit, storicizzazione, chiusure a scadenza, anti-overlap); la versione di PostgreSQL è quella dei workflow di CI (vedi «Stack Tecnologico»)
- **Coda lavori generica**: operativa — job queue DB-native transazionale, senza broker: la fondazione asincrona dell'ERP
- **Errori come contratto**: il significato di un errore è **a catalogo**, diviso in classi; status HTTP e reazione della UI si **derivano**, e l'errore porta un **bersaglio** che la UI trasforma in un gesto
- **Test DB**: pgTAP in CI, eseguiti **come l'applicazione** — quindi con le policy RLS attive a ogni corsa; i test rossi sono un debito dichiarato, con il suo registro
- **Una scrittura, un verbo**: le tabelle che danno l'accesso, i documenti interni di magazzino, gli incassi, gli override dei permessi e lo storico non si scrivono più dall'applicazione per strade laterali — ogni scrittura passa da una funzione del database col suo permesso, e lo storico l'app lo legge soltanto
- **Storico**: una versione nasce solo quando la riga cambia davvero, e un documento comincia ad avere una storia quando viene emesso, non mentre è in bozza

**Accessi e dati di base**

- **Autenticazione**: completa (JWT, multi-veste, email, reset/invito/cambio password, secondo fattore, token monouso); dopo il secondo fattore si sceglie **per chi** si entra, e la veste si cambia in sessione. Il cliente entra dalla **porta** della sua azienda e può iscriversi da sé, confermando l'email; per chi entra per un'azienda il secondo fattore è obbligatorio
- **Permessi**: tre livelli — area funzionale, oggetto, azione di processo — con **RLS operatori attiva** a scope emittente fiscale; indirizzi, contatti e conti bancari hanno un livello loro, e un rifiuto non racconta i dati di un'altra azienda
- **Anagrafiche**: soggetti e ruoli, indirizzi, contatti, conti bancari, risorse umane, emittenti fiscali, billing account, **titoli IVA del soggetto** con registro movimenti append-only; il privato può essere fornitore senza una sede legale inventata, ogni azienda dichiara le utility che gestisce, e l'azienda che smette o il conto chiuso **si ritirano** con una data, come gli articoli. Il reseller è di un'azienda, e un conto cliente ne ha al più uno. Il codice fiscale è calcolato e controllato dal database, e chi si iscrive da sé resta **da verificare** finché un operatore non lo conferma: fino ad allora non riceve documenti fiscali
- **Catalogo**: articoli, unità di misura e conversioni, distinte base, note — la distinta e il fattore di conversione hanno la loro **storia**, e un articolo si **ritira** con una data invece di sparire
- **Presentazione configurabile**: liste personalizzabili per profilo/emittente/utente e **dashboard home** a card KPI; la stessa pagina si apre in **più schede**, ognuna con i suoi filtri

**Processi**

- **Ciclo attivo completo**: preventivi, offerte commerciali, contratti, ordini, DDT, **resi**, fatture e **note di credito** — DB + backend + frontend, con la numerazione governata dal registro e l'IVA di riga decisa da un risolutore
- **Un modello per tutti i documenti di vendita**: ogni cambio di stato passa da un verbo del database, si emette da un solo punto, un documento nasce nel suo stato iniziale, il significato di uno stato si legge dal vocabolario — le regole stanno in [una guida](guide/modello-documento-di-vendita.md), e tutti i documenti, fattura e listino compresi, la seguono
- **Righe dei documenti**: si riordinano con le frecce, la descrizione si corregge riga per riga, e le note segnate «in stampa» arrivano fino alla fattura, kit compresi — la regola sta in [una guida](guide/righe-del-documento.md)
- **Contratti a canone**: una riga di contratto si addebita una tantum o a periodi (mensile, trimestrale…), con il recupero degli arretrati e lo storno quando la fine si sposta; il prezzo segue il listino in vigore, salvo i prezzi bloccati
- **Fatturazione**: pipeline batch a corsie, lotti, **cockpit da cui si agisce** (fattura adesso, rendi definitive, stampa massiva), tre lenti di lettura; una nota di credito restituisce il plafond alla dichiarazione d'intento che la fattura aveva usato; una fattura numerata e non ancora inviata si corregge tenendo il numero, oppure libera il numero
- **Commesse**: multi-sorgente, quantità immutabili dopo la fatturazione, oneri manuali con la propria IVA; gli oneri (trasporto, spese) viaggiano anche come righe di ordine e bolla
- **Motore pratiche**: operativo e **validato dal primo consumatore reale** (pratica PREVENTIVI); il secondo è ciò che ne promuoverà le astrazioni a contratti
- **Motore documentale**: template versionati, asset per emittente, PDF, con tre percorsi di stampa distinti; un documento stampato si spedisce per mail dall'applicazione
- **Genealogia dei documenti**: da dove viene e dove è andato ogni documento del ciclo, con **una** grammatica della provenienza per tutte le righe che «nascono da»
- **Magazzino**: la bolla scarica e il reso ricarica la merce, con il registro di magazzino come servizio che non conosce i suoi consumatori; il valore della merce è scritto su ogni movimento, un inventario vale alla chiusura del giorno contato, e magazzini e ubicazioni si ritirano — la regola sta in [una guida](guide/gestione-magazzino.md)
- **Incassi**: distinte, abbinamento alle rate, sistemazione delle eccedenze; un movimento registrato non si modifica, si ripensa con una distinta nuova

**Aree aperte**

- **Incassi e contabili di pagamento** — il codice è chiuso; restano la prova con un operatore, lo scadenzario e i promemoria
- **Area clienti** — portale e shop sono diventati una porta sola e l'iscrizione da sé è costruita; restano il collaudo a video e ciò che il cliente vede una volta entrato
- **Magazzino** — la revisione è chiusa; restano il collaudo a video e la vista della merce in viaggio
- **Fatturazione elettronica SDI** — invio e ricezione dell'esito
- **Acquisti** — il ciclo passivo, simmetrico al ciclo attivo: si parte dall'allineamento delle tabelle
- **Integrazione AI v2** — contesto dinamico e nuovi strumenti, sopra la v1 operativa
- ⛔ **Contabilità: fuori perimetro.** Non è un modulo a metà: se un giorno
  servirà, sarà un **aggancio a una contabilità esterna**, e la forma del piano
  dei conti la detta il **sistema di destinazione**

> A che punto è ciascuna, e che cosa è in corso o previsto: la
> [Roadmap nella Mappa Concentrica](mappa-concentrica.md#3-roadmap).

---

## Installazione

ZeroERP non ha ancora un rilascio stabile per produzione.
Per setup ambiente di sviluppo, seguire:

- [Installazione](installazione.md)
- [Liquibase Setup & Workflow](liquibase-setup-workflow.md)

Nota: prima di applicare migrazioni DB in locale, verificare il workflow del team.

---

## Struttura Repository

Struttura essenziale:

- `backend/` -> progetto Django e app dominio
- `db/changelog/migrations_v2/` -> changelog Liquibase correnti
- `docs/` -> documentazione tecnica (IT/EN)
- `frontend/` -> area frontend
- `scripts/` -> utility di supporto sviluppo/CI

---

## Roadmap

La roadmap è mantenuta in un'unica fonte nella
[Mappa Concentrica §3](mappa-concentrica.md#3-roadmap), organizzata in **lavori
in corso** (ciascuno con il suo documento vivo), **previsti**, **decisioni
aperte** — che non sono lavori — e **debito dichiarato**. Lì le voci sono solo
quelle aperte; la storia di ciò che è stato completato vive nel
[changelog della mappa](dev/mappa-concentrica-changelog.md).

---

## Documentazione

La documentazione di ZeroERP non è un allegato al codice: è **dove le decisioni
sono scritte con il loro perché**. Chi arriva dopo — un collega, un agente AI, o
noi stessi fra sei mesi — deve poter capire *perché* una cosa è fatta così senza
ricostruirlo dal codice.

È divisa in **cinque famiglie**, che rispondono a domande diverse.

### 📘 Guide — «come funziona questa area, e perché»

Il livello concettuale: cosa fa un dominio, quali regole lo governano, quali
sono le sue trappole. Le guide, raggruppate per area:

- **Ciclo attivo** — [preventivi](guide/gestione-preventivi.md) ·
  [offerte commerciali](guide/gestione-offerte-commerciali.md) ·
  [contratti](guide/gestione-contratti.md) · [ordini](guide/gestione-ordini.md) ·
  [DDT](guide/gestione-ddt.md) · [fatturazione](guide/fatturazione.md) ·
  [cruscotti fatturazione](guide/cruscotti-fatturazione.md) ·
  [i legami della fattura](guide/legami-della-fattura.md) ·
  [commesse](guide/gestione-commesse.md) · [listini](guide/gestione-listini.md) ·
  [il negozio dell'area clienti](guide/negozio-area-clienti.md)
- **Regole trasversali ai documenti** — [numerazione: come nasce un numero o un
  codice](guide/numerazione-documenti-e-codici.md) ·
  [il risolutore IVA di riga](guide/iva-risolutore-di-riga.md) ·
  [il modello del documento di vendita: nascita, stati, permesso, emissione,
  annullo](guide/modello-documento-di-vendita.md) ·
  [le righe del documento: posto, descrizione, note](guide/righe-del-documento.md) — ⭐ **meccanismi
  unici** condivisi da tutta la famiglia vendite (e domani dagli acquisti): le
  guide dei singoli documenti ci **rimandano** invece di rispiegarli, così non
  nascono tre versioni della stessa regola
- **Ciclo passivo** — 🔴 **nessuna guida, ed è un buco dichiarato** (2026-09-02).
  Le decisioni architetturali di fondo (emittente fiscale, motore di stato,
  numerazione, indirizzi) sono state chiuse il 01-09-2026, ma il primo lotto del
  cantiere non è atterrato: finché non lo è, una guida racconterebbe
  un'intenzione. ⚠️ **Dove la documentazione acquisti c'è già, e dove no**: lo
  schema è disegnato e documentato — [`dbzero/acquisti/`](dbzero/acquisti/index.md)
  ha ordini, DDT, note e le loro schede concettuali; l'area
  [`backend/acquisti/`](backend/acquisti/index.md) invece è **vuota di
  proposito**, perché l'app Django è ancora uno scheletro senza endpoint.
  Materiale di lavoro in `dev/work-in-progress/`:
  `analisi-simmetria-acquisti-vendite.md`, il documento unico (ordini, ricezione, RFQ,
  la mappa dei documenti).
- **Anagrafiche e dati di base** — [l'utility, il tipo di business](guide/tipo-di-business-utility.md) ·
  [soggetti e ruoli](guide/soggetti-e-ruoli-anagrafici.md) ·
  [emittenti fiscali](guide/emittenti-fiscali.md) · [indirizzi](guide/gestione-degli-indirizzi.md) · [contatti](guide/gestione-dei-contatti.md) ·
  [conti bancari](guide/gestione-conti-bancari.md) ·
  [istanze utility](guide/gestione-delle-istanze-utility.md) ·
  [catasto delle istanze](guide/catasto-delle-istanze.md) ·
  [unità di misura](guide/unita-di-misura.md) · [distinta dei kit](guide/distinta-dei-kit.md) ·
  [magazzino](guide/gestione-magazzino.md)
- **Incassi e pagamenti** — [modello contabile dei pagamenti](guide/gestione-dei-pagamenti.md)
  (centri di riscossione, contabili, movimenti, compensazioni, fondi fattura)
- **Processi e orchestrazione** — [pratiche](guide/gestione-pratiche.md) e la sua
  [configurazione](guide/gestione-pratiche-configurazione.md) ·
  [code di lavoro](guide/gestione-code-di-lavoro.md) ·
  [tracciamento processi e job](guide/analisi-tracciamento-processi-e-job.md) ·
  [job pgAgent](guide/processi-pgagent-funzionali.md) ·
  [statistiche del planner](guide/statistiche-del-planner.md) ·
  [un database che resta veloce](guide/database-che-resta-veloce.md)
- **Documenti e comunicazioni** — [documenti e stampe](guide/documenti-e-stampe.md) ·
  [gestione mail](guide/gestione-mail.md)
- **Accessi e sicurezza** — [multi-face auth](guide/architettura-multi-face-auth.md) ·
  [permessi e autorizzazioni](guide/architettura-permessi-e-autorizzazioni.md) ·
  [risorse umane e accessi](guide/risorse-umane-e-accessi.md) ·
  [contratto GUC](guide/contratto-guc-app.md)
- **Dati, audit e storicizzazione** — [audit e tracciabilità](guide/audit-e-tracciabilita.md) ·
  [operazioni che non si ripetono](guide/operazioni-che-non-si-ripetono.md) ·
  [storicizzazione tabelle](guide/storicizzazione-tabelle.md) ·
  [`tx_id`](guide/tx_id_implementation_guide.md) ·
  [sorgente polimorfa](guide/sorgente-polimorfa.md) ·
  [uso di `obsoleto`](guide/uso-di-obsoleto.md)
- **Configurazione** — [parametri multi-scope](guide/configurazione-e-gestione-parametri.md) ·
  [liste configurabili](guide/configurazione-liste.md) ·
  [configurare senza perdere le modifiche agli aggiornamenti](guide/configurazione-iniziale-e-aggiornamenti.md) ·
  [automazioni DB](guide/automazione-db.md)
- **Qualità e presidi** — [messaggi di errore e log](guide/Messaggi-di-Errore-e-Generazione-Log.md) ·
  [presidi e registri del debito](guide/presidi-e-registri-del-debito.md) ·
  [come si scrive un test pgTAP](guide/pgtap-come-si-scrive-un-test.md)
- **AI** — [integrazione AI](guide/integrazione-ai.md)

### 🗄️ `dbzero/` — «com'è fatto davvero il database, adesso»

Documentazione **auto-generata** dall'oggetto vivo, per **20 schemi**: una scheda
per ogni tabella, vista e funzione, con colonne, vincoli, indici e trigger.

- ⛔ Le schede auto-generate **non si modificano a mano**: si rigenerano
- ✅ Accanto a ognuna c'è una cartella `manual/` — lì vive la **semantica**: a
  cosa serve quell'oggetto, quali regole lo governano, cosa **non** è
- ⭐ Per capire o modificare un oggetto esistente, **la fonte è questa**, non gli
  YAML di migrazione (che sono quasi sempre superati da revisioni successive)

### 🔧 `backend/` — «il contratto di ogni endpoint»

Manuali per **15 domini** applicativi: scopo, input, output, regole, dipendenze
DB. Struttura standard, così due manuali si confrontano a colpo d'occhio.

### 🛠️ `dev/` — «come si lavora qui»

Le regole operative e il cantiere aperto:

- [Linee guida API](dev/api.md) e
  [policy di ricerca e paginazione](./dev/Policy-ricerca-e-paginazione(API-DB).md)
- [Linee guida SQL](linee-guida-sql.md) e [trigger](linee-guida-trigger.md)
- [Workflow Liquibase](liquibase-setup-workflow.md)
- **Cataloghi dei building block** [backend](dev/backend/catalogo-building-block-backend.md)
  e [frontend](dev/frontend/catalogo-building-block-frontend.md) — la prima
  difesa contro le duplicazioni: prima di scrivere qualcosa di nuovo, si guarda lì
- [Ricette: dove intervenire](dev/ricette-dove-intervenire.md) e
  [trappole](dev/trappole.md)
- `work-in-progress/` — i **brief dei cantieri aperti**, con le decisioni prese e
  il loro perché; `work-done/` — gli stessi, chiusi

### 🧭 Fondamenta — «perché il progetto è fatto così»

- [Manifesto dello sviluppo concentrico](sviluppo-concentrico.md) e il suo
  [vocabolario](sviluppo-concentrico-vocabolario.md)
- [Mappa Concentrica](mappa-concentrica.md) — stato per anello, roadmap e
  lezioni metodologiche
- [Architettura](architettura.md) · [schemi DB](schemidb.md) · [API](API.md)
- [Perché ZeroERP](perche-zeroerp.md) · [Introduzione](introduzione.md)
- [PostgreSQL](postgresql/intro.md) — estensioni, GUC, pgAgent, dblink, upgrade
- [Glossario](glossario/glossario-utility.md) ·
  [Versioni supportate](versioni-supportate.md)

> **Indice completo**: [indice documentazione IT](index.md).

---

## Licenza

ZeroERP ha una doppia licenza: **GNU AGPL v3 o successiva**, oppure una licenza commerciale (vedi `LICENSE.md`).

Riferimenti:

- [LICENSE (IT)](LICENSE.md)
- [LICENSE (EN)](../en/LICENSE.md)

---

## Autore

**Michele Carlo**

Sviluppatore con oltre 30 anni di esperienza nel software gestionale.

> Zero complessita` superflua. Crescita concentrica. Coerenza operativa.

---

{% include-markdown "signature-core.md" %}
