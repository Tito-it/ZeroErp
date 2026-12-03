# Brief DB — Revisione dello schema `anagrafiche`: la documentazione, le segnalazioni di codice, i metadati

## ⏭️ Chi riparte — aggiornato al 2026-12-04

**✅ Chiuso il 2026-12-04, archiviato in `work-done/2026/`: non riparte nessuno.** Il giro dei metadati
(`20261203-07 … -18`) e il giro a parte della formula di `indirizzo_normalizzato` (`-19`, `-20`) sono applicati da Tid,
coi pgTAP verdi e la doc rigenerata (2026-12-04, §36.6, §37). I residui sono nel registro
[registro-residui-aperti](../../work-in-progress/registro-residui-aperti.md) (§32, §11); i temi di modello nei loro
brief. Quello che segue è la testata com'era al giro dei metadati. Via di Tid e
D-MD-1 … D-MD-4 decise come proposte, 2026-12-03, §36.3. La lettura sul catalogo è fatta (§36.5). Il range è
`20261203-07 … -18`, occupato con dodici file scheletro (2026-12-03, §36.6); `-19` e `-20` li usa il giro a parte della formula di `indirizzo_normalizzato` (§37); l'altra sessione DB parte da `-21` (Tid). T11 è chiuso e committato (`bffb41617`, PR #340). Il giro dei metadati (fase 9, con R-BE-T3-1) è
analizzato sulla doc auto-generata il 2026-12-03 (§36): resta la lettura sul catalogo di ciò che la doc non porta. Il 2026-12-01 Tid ha riportato questo brief al suo
perimetro, la revisione della documentazione e dei metadati di `anagrafiche` («ok procedi»). Qui restano il giro
dei metadati (fase 9, con R-BE-T3-1), l'archiviazione (i due pgTAP del §32 sono fatti, verdi e committati il 2026-12-01). Tutto il resto è altrove:

* i giri chiusi §27-§31 e §33 (T12, Q-BE-1, Q-BE-4, il giro BE/FE di §30, T13, T3) sono in
  [brief-db-revisione-anagrafiche-storia](brief-db-revisione-anagrafiche-storia.md), con la stessa
  numerazione, insieme al piano della fase 8 e alla tabella di questa testata com'erano il 2026-12-01; §12-§26 erano
  già lì dal 2026-11-30;
* R-DB-T3-2, il tipo di garanzia in una tabella di codici, è in
  [brief-db-tipi-di-garanzia-del-cliente](brief-db-tipi-di-garanzia-del-cliente.md): era il primo
  nell'ordine di Tid (2026-12-01), prima di T11. Chiuso e archiviato il 2026-12-01 (giri DB e BE/FE committati e
  verificati); la domanda generale che ha lasciato è in
  [brief-db-padre-inesistente-prima-della-fk](../../work-in-progress/brief-db-padre-inesistente-prima-della-fk.md), analizzata e decisa da Tid
  il 2026-12-03 (D-PI-1 … D-PI-5), in attesa del via al giro: è indipendente da T11 (§35, «Coordinamento»);
* T6, lo spegnimento del soggetto e il contatto obbligatorio, è in
  [brief-db-spegnimento-del-soggetto](brief-db-spegnimento-del-soggetto.md), chiuso il 2026-12-02;
* T10 è in [brief-db-titoli-iva-restituzione-plafond](brief-db-titoli-iva-restituzione-plafond.md), T9 e S-T5-a in
  [brief-db-accessi-area-clienti](../../work-in-progress/brief-db-accessi-area-clienti.md).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ Tid | Il via a T11, range `20261203-01 …`; D-T11-1 e D-T11-2 decise come proposte (2026-12-03) | §35.2 | — |
| 2 | ✅ sessione DB | T11, la forma: `20261203-01 … -04` scritti e provati sullo scratch, documentazione fatta (2026-12-03) | §35.3 | 1 |
| 2-bis | ✅ Tid | T11: apply, pgTAP verdi sul runner, doc auto-generata rigenerata (2026-12-03) | §35.3 | 2 |
| 2-ter | ✅ Tid | Il commit di T11: `bffb41617`, PR #340 (2026-12-03) | §35.3 | — |
| 4-bis | ✅ sessione BE | Il giro dei metadati analizzato sulla doc auto-generata (2026-12-03) | §36 | — |
| 4-ter | ✅ Tid | D-MD-1 … D-MD-4 decise come proposte; il via e il range `20261203-07 …` (2026-12-03) | §36.3 | — |
| 4-quater | ✅ sessione DB | La lettura sul catalogo di colonne, trigger, vincoli, policy e voci M (2026-12-03) | §36.5 | — |
| 3 | ✅ Tid | I due pgTAP del §32: `test-clienti-fornitura-immutabile-v1` (nuovo) e `test-fn-lookup-utilities-per-ba` (riscritto), verdi sul runner e committati (2026-12-01) | §0 fase 8; §32 | — |
| 4 | Tid | I collaudi a video dei giri BE/FE chiusi (§27.8.3, §30.3, §31.9.2) e, se vuole, la baseline B-7 di Q-BE-4 (§29.4): portati nel registro dei residui (2026-12-04) | §32 | — |
| 5 | ✅ sessione DB (`dev/db-tid`) | Il giro dei metadati, con R-BE-T3-1: `20261203-07 … -18`, scritti e provati sullo scratch (2026-12-04) | §36.6 | 4-ter |
| 5-bis | ✅ Tid | Il giro dei metadati: apply di `-07 … -20`, pgTAP verdi, doc rigenerata (2026-12-04) | §36.6; §37 | 5 |
| 6 | ✅ sessione DB | L'archiviazione in `work-done/` e il commit, coi residui del §32 e del §11 nel registro (2026-12-04) | §11; §32 | 2 … 5 |

**Decisioni aperte di Tid:** nessuna.
**Da committare:** niente. Il giro dei metadati, il giro a parte della formula, la doc e l'archiviazione sono nello
stesso commit (2026-12-04).

## 0. Il piano da percorrere

Si spunta una voce quando è fatta, nello stesso turno, con la data. Il dettaglio sta nella sezione indicata.

Le voci dei giri chiusi, una per una, sono nell'archivio [brief-db-revisione-anagrafiche-storia](brief-db-revisione-anagrafiche-storia.md): il piano com'era al 2026-11-30 in testa, e la fase 8 com'era al 2026-12-01 subito dopo.

* **Fase 1 — Il censimento in sola lettura** (§3-§9)
  * [x] La forma delle 195 pagine, il contenuto falso e stantio per area, gli oggetti senza pagina, le guide, le
    segnalazioni di codice, i metadati (2026-11-22)
* **Fase 2 — Le decisioni Q1-Q8** (§10)
  * [x] Q1-Q8 decise da Tid; Q7 riaperta e decisa di nuovo, strada (b), estesa a `config.stradario` (2026-11-22)
  * [x] R-BE1 … R-BE5, le risposte del team BE/FE (§9.1, 2026-11-22)
* **Fase 3 — Il giro 0, la documentazione, un'area per sessione** (§12-§16, in archivio)
  * [x] Le cinque aree C, A, B, D, E scritte e committate, doc auto-generata rigenerata (2026-11-22)
* **Fase 4 — Il passo A: il brief riallineato e il vaglio preparato** (2026-11-23)
  * [x] Testata, piano, §2, §9 riallineati; S31 riletta; i metadati raccolti in §8.1; il vaglio per temi (§17);
    committato (`a35a6636dc`)
* **Fase 5 — Il giro 1: Q7, lo storico continuo di indirizzi, civici e stradario** (§18, in archivio)
  * [x] Scritto, provato, applicato, doc rigenerata, committato (2026-11-23, `a35a6636dc`)
* **Fase 6 — Il vaglio per temi** (Tid, §17)
  * [x] Per ogni tema: qui, nel brief vicino o in un brief nuovo; l'ordine dei giri (Tid, 2026-11-23, §17.1)
  * [x] S4: la chiave è la coppia CF e P.IVA. S53: tema proprio (T12). S64 e S67 vanno nel brief degli accessi (T9)
    (Tid, 2026-11-23)
  * [x] Il brief nuovo di T9: [brief-db-accessi-area-clienti](../../work-in-progress/brief-db-accessi-area-clienti.md), aperto il 2026-11-25
  * [x] S1 scritta in `sviluppo-gestione-clienti-v2` §6 (2026-11-30, col giro T3)
  * [x] Il brief nuovo di T6: [brief-db-spegnimento-del-soggetto](brief-db-spegnimento-del-soggetto.md), aperto il
    2026-12-01, non iniziato
* **Fase 7 — Le ricadute sul backend** (team BE/FE)
  * [x] R-BE6: le due scritture del portale su credenziale e veste (§16.3). La veste è chiusa (accessi 3c); la
    credenziale, con Q-BE-3, è passata a [brief-db-accessi-area-clienti](../../work-in-progress/brief-db-accessi-area-clienti.md) §5.6.6
    (Tid, 2026-11-29)
  * [x] `docs/it/backend/anagrafiche/manual/api_emittenti_fiscali.md`, riga 90: nomina
    `trgfn_emittenti_fiscali_guard_attivo`, che non esiste (§15.2)
  * [x] `docs/it/backend/core/manual/api_tracciamento.md`: la data va dopo lo Scopo, o l'indice la prende come
    descrizione (§12.4). Entrambe già a posto (team BE/FE, 2026-11-27, §26.1)
* **Fase 8 — I giri di codice dei temi che restano qui** (uno per tema, nell'ordine deciso in fase 6)
  * [x] Giri 2-6, T8, T12, Q-BE-1, Q-BE-4, T13, T3: chiusi lato DB e lato BE/FE; le voci una per una nell'archivio
    (fase 8 com'era al 2026-12-01), le sezioni in archivio (§19-§31, §33). I collaudi a video ancora aperti sono nel §32
  * [x] T10 spostato in [brief-db-titoli-iva-restituzione-plafond](brief-db-titoli-iva-restituzione-plafond.md) (Tid, 2026-12-01)
  * [x] Il giro BE di T3 (PR #317) verificato dalla sessione DB (2026-12-01, §33.7 punto 12, in archivio)
  * [x] R-DB-T3-2 spostata in [brief-db-tipi-di-garanzia-del-cliente](brief-db-tipi-di-garanzia-del-cliente.md), col
    default deciso come flag della tabella; viene prima di T11 (Tid, 2026-12-01)
  * [x] Il brief riportato al suo perimetro: §27-§31 e §33 in archivio, T6 e R-DB-T3-2 nei loro brief, S-T5-a negli
    accessi (Tid, 2026-12-01)
  * [x] T11: che cosa resta, riletto sul catalogo di dbdev (2026-12-03, §35)
  * [x] T11: il via di Tid, range `20261203-01 …`; l'analisi (2026-12-03, §35.1)
  * [x] T11, la forma: il giro scritto e provato sullo scratch (2026-12-03, §35.3)
  * [x] T11: apply, pgTAP verdi sul runner, doc rigenerata (Tid, 2026-12-03)
  * [x] pgTAP: il lucchetto del cliente, `test-clienti-fornitura-immutabile-v1` nuovo (plan 6); provato sullo
    scratch, verde, e rosso sui casi 1-5 senza il trigger del lucchetto (2026-12-01, §32)
  * [x] pgTAP: `fn_guard_campi_ammessi` su `fn_crea_cliente`: **era già provato** dal 2026-10-18 (caso 19 di
    `test-fn-crea-cliente-v1`, la sola chiamata del guard nella madre); la voce di §12.3 era sbagliata (2026-12-01, §32)
  * [x] pgTAP: `test-fn-lookup-utilities-per-ba` riscritto sul mondo costruito, casi 3-7 senza `LIMIT 1` né
    soft-pass; provato sullo scratch, 7 su 7 verdi, e rosso sul caso 7 con un lookup che ignora «gestita»
    (2026-12-01, §32)
  * [x] Tid: i due pgTAP sul runner, verdi (2026-12-01); commit «DB: anagrafiche, i due pgTAP del §32 della revisione» (2026-12-01)
* **Fase 9 — Il giro dei metadati** (§8, §36)
  * [x] Che cosa resta, letto sulla doc auto-generata; le decisioni per Tid (2026-12-03, §36)
  * [x] Tid: D-MD-1 … D-MD-4 decise come proposte; il via e il range: «inizia, parti con primo disponibile»,
    `20261203-07 …` (Tid, 2026-12-03, §36.3)
  * [x] La lettura sul catalogo di colonne, trigger, vincoli e policy (2026-12-03, §36.5)
  * [ ] I COMMENT, i commenti nei corpi e le note di seed che i giri di codice non hanno già riscritto
  * [ ] R-BE-T3-1: nel corpo di `anagrafiche.fn_update_cliente`, il commento sopra `c_ammesse` che nomina
    `CLIENTE_UPDATE_ALLOWED`, ritirata dal BE (Tid, 2026-12-01; §33.7 punto 12)
* **Fase 10 — L'archiviazione** (§11)
  * [ ] I criteri di §11; il brief in `work-done/`, il debito spostato nei brief dei temi

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-11-22. **A chi:** Tid e team DB.
> **Origine:** revisione della documentazione dello schema `anagrafiche` chiesta da Tid: cercare le parti stantie e
> quelle che non descrivono lo sviluppo di oggi. Metodo dei brief di revisione di `catalogo`, `dbops`, `documenti`,
> `maintenance` e `ui` ([brief-db-revisione-ui](brief-db-revisione-ui.md)).
> **Brief vicini verificati:**
> [brief-db-catena-istanze-pdp](brief-db-catena-istanze-pdp.md) ha già i rami irraggiungibili di
> `trgfn_clienti_set_parent_istanza` (suo §2.1) e cinque decisioni aperte: qui quel trigger si documenta com'è e la
> segnalazione rimanda lì. [sviluppo-gestione-clienti-v2](../../work-in-progress/sviluppo-gestione-clienti-v2.md) tiene subentro e disdetta
> come sviluppo da fare: la segnalazione S1 (§7) tocca le stesse due funzioni e va letta insieme.
> [analisi-critiche-modello-clienti-utilities-catasto-v2](../../work-in-progress/analisi-critiche-modello-clienti-utilities-catasto-v2.md)
> parla dell'orchestratore Django del cliente, che la guida `generazione-cliente` dà ancora per «previsto» (§6).
> [piano-be-fe-accessi-credenziale-e-vesti](piano-be-fe-accessi-credenziale-e-vesti.md) e
> [sviluppo-multi-face-da-completare](../../work-in-progress/sviluppo-multi-face-da-completare.md) sono lavoro BE/FE sugli accessi: non
> toccano le pagine `manual/`. Nel [registro dei residui](../../work-in-progress/registro-residui-aperti.md) tre voci hanno per oggetto
> tabelle di `anagrafiche` (i residui di `brief-db-dati-fiscali-e-societari-del-soggetto`, «La coerenza tra codice
> fiscale e sesso», «Le FK verso `django.auth_user`»): nessuna riguarda la documentazione, e nessuna segnalazione di
> §7 le ripete. Nessun brief aperto ha per tema la documentazione di `anagrafiche`.

⚠️ Il DDL e il corpo di ogni oggetto si prendono dalla doc auto-generata (`docs/it/dbzero/anagrafiche/…`),
rigenerata il 2026-11-22 (`469b4c80e5`). Lo stesso giorno il catalogo di dbdev e le schede coincidono per elenco di
oggetti: 35 tabelle, 19 viste, 195 funzioni. Prima di scrivere una pagina si riverifica: un changeSet successivo
sull'oggetto rende stantia la scheda.

## 1. Il perimetro

Lo schema `anagrafiche` ha 35 tabelle, 19 viste e 195 funzioni (di cui un centinaio di trigger function). La
documentazione scritta a mano che lo descrive è:

* **195 pagine** in `docs/it/dbzero/anagrafiche/manual/` (circa 21.000 righe);
* **cinque guide** che hanno lo schema per oggetto: `soggetti-e-ruoli-anagrafici`, `gestione-dei-contatti`,
  `gestione-conti-bancari`, `generazione-cliente`, `risorse-umane-e-accessi`; e tre che lo toccano in alcune sezioni:
  `gestione-degli-indirizzi`, `gestione-delle-istanze-utility`, `architettura-multi-face-auth`.

Il censimento è diviso in cinque aree, che sono anche le unità di lavoro del giro 0:

| Area | Contenuto | Oggetti | Pagine | Senza pagina |
| --- | --- | --- | --- | --- |
| **A** | Soggetti, natura, dati societari, titoli IVA | 52 | 31 | 21 |
| **B** | Indirizzi, contatti, catasto | 66 | 38 | 28 |
| **C** | Clienti, billing account, istanze, PDP, categorie clienti, legame emittente-BA | 63 | 57 | 6 |
| **D** | Ruoli d'impresa (emittenti, fornitori, gestori, vettori, reseller, PSP) e banche | 47 | 46 | 1 |
| **E** | Accessi: identità digitali, risorse umane, sincronizzazione con `django.auth_user` | 23 | 23 | 0 |

Ogni fatto si regge sul **modello**: che cosa ammettono colonne, vincoli, trigger e corpi, letti dalle schede e dal
catalogo. Nessun conteggio di righe entra come motivo. I numeri di questo brief contano **pagine e oggetti**, non
dati, e valgono al 2026-11-22.

**Come è fatto il censimento.** Due passate. La prima è meccanica: su ogni pagina i sei controlli di
`standard-guide.md` §«Verifica di una pagina `manual/`», più il confronto di ogni nome citato (oggetti, colonne,
trigger, vincoli, indici, codici errore, file pgTAP, link) col catalogo di dbdev. La seconda è di contenuto: cinque
agenti, uno per area, hanno letto ogni pagina per intero contro la scheda auto-generata e il catalogo. I fatti
portati come gravi sono riverificati sul catalogo dalla sessione che coordina (marcati ✔︎ in §7).

## 2. Il piano: i giri

Deciso con Q5 e Q6 (Tid, 2026-11-22); i giri dopo il giro 0 sono nel §0, fasi 5-9. Il giro 0 qui è sei volte quello di `ui` (195 pagine contro 32): si fa
**un'area per sessione**. L'ordine è per distanza dal codice: prima le aree dove la pagina racconta un modello che
non c'è più.

| Giro | Contenuto | Perché in quest'ordine |
| --- | --- | --- |
| 0a | **Area C**, clienti e billing account: 57 pagine (11 da riscrivere), 6 oggetti senza pagina, guida `generazione-cliente`, le sezioni di `gestione-delle-istanze-utility` | Le quattro pagine di tabella raccontano «1 istanza ⇄ 1 cliente», che non è più il modello; sette pagine di trigger descrivono un corpo sostituito |
| 0b | **Area A**, soggetti: 31 pagine (5 da riscrivere), 21 oggetti senza pagina, guida `soggetti-e-ruoli-anagrafici` | La famiglia «cambio di natura» non ha nessuna pagina; `soggetti` e `dati_societari` si contraddicono al loro interno |
| 0c | **Area B**, indirizzi, contatti, catasto: 38 pagine (9 da riscrivere), 28 oggetti senza pagina, guida `gestione-dei-contatti`, le sezioni di `gestione-degli-indirizzi` | È l'area con più oggetti senza pagina; la parte indirizzi è la più recente e regge |
| 0d | **Area D**, ruoli d'impresa e banche: 46 pagine (9 da riscrivere), 1 oggetto senza pagina, 1 pagina da ritirare, guida `gestione-conti-bancari` | Sette guard di ruolo con lo stesso corpo e sette pagine che dicono cose diverse |
| 0e | **Area E**, accessi: 23 pagine (4 da riscrivere), guida `risorse-umane-e-accessi`, le sezioni di `architettura-multi-face-auth` | L'area più piccola; la guida è il pezzo grosso |
| 1 … | I giri di codice, un tema per giro, nell'ordine deciso col vaglio (§17.1) | — |
| ultimo | Metadati: i COMMENT (§8) | Si riscrivono una volta sola, dopo i giri di codice |

Ogni giro 0 comprende: le pagine esistenti nella cornice, col contenuto al presente; le pagine nuove; i difetti
trovati scritti nella pagina in una sezione «⚠️ Che cosa oggi non copre», che si toglie quando il giro che li
corregge è applicato; la guida dell'area; le sei verifiche su ogni pagina; poi la rigenerazione della doc
auto-generata (Tid). Il giro 0 **non scrive changeSet**: un COMMENT falso si annota in §8 e si corregge nel giro dei
metadati.

## 3. La forma: nessuna pagina è allo standard

> ⚠️ **Censimento di partenza (2026-11-22), superato dal giro 0.** Le pagine sono portate nella cornice nei giri
> 0a-0e (§12-§16); i numeri qui sono la fotografia di quel giorno, e non si aggiornano.

Censimento meccanico del 2026-11-22 sulle 195 pagine. Nessuna passa tutti e sei i controlli dello standard.

| Controllo | Pagine che non lo passano |
| --- | --- |
| Titolo nella forma della cornice (`## 📘 Documentazione Concettuale – <Tipo> …`) | 129 |
| Un titolo `#` in testa (formato vecchio) | 8 |
| Più di un `##`, o nessuno | 16 |
| `### 🎯 Scopo Principale` assente o ripetuto | 27 |
| Primo paragrafo dello Scopo che comincia con un marcatore (`(latest review …)`, `(rev …)`) | 156 |
| Etichette del «Vedi anche» fuori dalla citazione | 104 |
| Firma `signature-core.md` assente | 61 |
| Blocchi di codice (119 `sql`, 13 senza linguaggio, 1 `python`, in 71 pagine) | 71 |
| Riga «Ultimo aggiornamento» assente | 172 |
| Marcatori di revisione, nomi di brief, id di changeSet nel corpo | 178 |
| Link alla pagina `manual/` invece che alla scheda (182 link) | 77 |
| Link a un file che non esiste | 11 |

Le 23 pagine con la data sono tutte di novembre 2026, e sono le più vicine al codice; nessuna è nell'area C né
nell'area E. Per area:

| Area | Pagine | Con la data | Con blocchi di codice | Senza firma |
| --- | --- | --- | --- | --- |
| A | 31 | 6 | 10 | 5 |
| B | 38 | 14 | 19 | 13 |
| C | 57 | 0 | 22 | 30 |
| D | 46 | 3 | 16 | 8 |
| E | 23 | 0 | 4 | 5 |

**L'indice dello schema porta i marcatori come descrizioni.** `anagrafiche/index.md` è generato dal primo paragrafo
dello Scopo: oggi `billing_account` è descritto come «(latest review 20-04-2026 — aggiunta colonna
`canale_origine`)», `categorie_clienti` come «(latest review 14-04-26)», `fornitori` come «(rev 2026-11-21)». Si
corregge da solo quando le pagine sono nella cornice e la doc è rigenerata.

**Riferimenti a nomi che non esistono** (catalogo di dbdev, 2026-11-22). Sono la prova più secca che una pagina è
ferma a un modello precedente:

| Pagina | Cita | Oggi |
| --- | --- | --- |
| `fn_crea_soggetto_pg` | `fn_crea_cliente_pg`, `fn_crea_emittente`, `fn_crea_fornitore_pg` | Non esistono: `fn_crea_cliente`, `fn_crea_emittente_fiscale`, `fn_crea_fornitore` |
| `fn_crea_auth_user`, `fn_get_or_create_indirizzo_dettaglio` | `fn_crea_admin`, `fn_crea_operatore` | Esiste solo `fn_crea_operatore_v2` |
| `fn_crea_operatore_v2`, `fn_crea_risorsa_umana_v2`, `identita_digitali`, `risorse_umane` | `config.ruolo_sistema`, `anagrafiche.risorse_umane_auth_user`, `fn_crea_risorsa_umana` | Il tipo è `config.ruolo_applicativo`; la tabella ponte e la funzione non esistono |
| `soggetti_titoli_iva`, `soggetti_titoli_iva_ambiti` | `anagrafiche.clienti.iva_id` | La colonna non esiste |
| `fn_consuma_plafond_titolo_iva_righe` | `fn_consuma_plafond_titolo_iva` | Ritirata: resta la forma `_righe` |
| `trgfn_soggetti_normalize` | `fn_get_default_by_param` | Non esiste |
| `soggetti` | `trg_soggetti_valida_cf_piva_ins_upd` | `trg_soggetti_valida_cf_piva_dispatch_ins_upd` |
| `fn_get_evento_stato_corrente_cliente` | `vw_clienti_con_stato_corrente` | Non esiste |
| `trgfn_pdp_a10_guard` | `trgfn_pdp_protect_cols`, `trg_pdp_protect_cols_upd` | Nomi di prima |
| `trgfn_billing_account_guard_soggetto_coerenza_istanza` | Trigger in fascia `a10` | La fascia è `a20` |
| `trgfn_indirizzi_guard_tipo_ruolo_tipi_indirizzo`, `vw_indirizzi_resolved_ruolo`, `vw_indirizzi_resolved_soggetto` | `fn_get_indirizzo_preferito`, `fn_get_indirizzo_resolved` | I resolver sono in `script`: `fn_get_indirizzo`, `fn_get_indirizzi_by_ruolo`, `fn_get_indirizzi_by_soggetto` |
| `bank_branches` | `trgfn_bank_check_ruolo_bank_branches` e il suo trigger | `…guard…` |
| `clienti`, `contatti`, `gestori`, `gestori_utilities`, `istanze_utilities`, `pdp`, `soggetti_conti_bancari`, `catasto_unita_immobiliari`, `categorie_clienti_listini` | Tredici nomi di vincolo e di indice | Vincoli ritirati o con un altro nome (`uq_clienti_istanza_utility` → `uq_clienti_billing_account`, `uq_gest_util` → `uq_gestore_utility`, gli indici col prefisso `ix_anagrafiche_`) |
| Sette pagine dell'area C | Link `/it/guide/gestione-delle-istanze-utility` | Il prefisso `/it` è di troppo |
| `gestori`, `gestori_utilities`, `identita_digitali`, `soggetti` | Sette link `/dbzero/…` senza `tabelle/` o a una scheda che non c'è | — |

Falsi allarmi del controllo, verificati: `anagrafiche.accessi_sistema`, `accessi_altri` e `operatori` nelle pagine
delle due viste degli accessi sono codici di `ui.lista_definizione`, non oggetti; `liquidazione_enum`,
`socio_unico_enum`, `config.canale_origine` e `config.ruolo_applicativo` sono tipi, `vettori_codice_seq` è una
sequenza, `uq_catunitaindir` esiste.

**Una pagina senza oggetto, una senza posto.** `trgfn_emittenti_fiscali_guard_attivo` descrive una funzione che
non esiste più: la regola la regge il trigger generato dall'automazione ATTIVO su `emittenti_fiscali` (Q4).
`catasto-architettura` non corrisponde a nessun oggetto: è il racconto di un flusso fra tabelle e trigger di due
schemi (Q3).

## 4. Il contenuto: che cosa è falso o stantio, per area

> ⚠️ **Censimento di partenza, superato dal giro 0** (2026-11-23). Le pagine qui giudicate sono riscritte nei giri
> 0a-0e (§12-§16), che hanno anche corretto questo censimento dove sbagliava (i §12.2, 13.2, 14.2, 15.2, 16.2). Resta
> come fonte delle segnalazioni di codice; non descrive più le pagine.

Forma compatta: una riga per pagina, col giudizio e ciò che non è vero. I giudizi: **riscrivere** (la pagina
racconta un modello superato), **ritocco** (pochi punti), **regge** (contenuto vero, resta la forma). Dove non è
detto altro, la fonte è la scheda auto-generata dello stesso oggetto. La cronaca («latest review», «da oggi»,
«prima era…») c'è in quasi tutte le pagine e non è ripetuta riga per riga.

### 4.1 Area C — clienti, billing account, istanze, PDP

Il modello di prima, che più pagine ripetono: «un'istanza ha al massimo un cliente». Oggi un cliente è di un billing
account (`uq_clienti_billing_account`), un'istanza ha un BA per utility, e l'unicità sul PDP la dà l'esclusione per
periodo `ex_clienti_no_overlap_stesso_pdp`. Il secondo fatto ripetuto: la «storia» che blocca il cambio di emittente
di un BA è descritta come «fatture o commesse», ed è «un documento numerato di qualunque famiglia».

| Pagina | Giudizio | Che cosa non è vero o manca |
| --- | --- | --- |
| `clienti` | riscrivere | «PA, split payment» e `iva_id` (colonne che non esistono); l'ER senza `billing_account` e `pdp`. Tace il lock della fornitura, il guard stato/date, la chiave unica differita, l'esclusione sul PDP, le tre policy RLS, i verbi (`fn_crea_cliente`, `fn_update_cliente`, disdetta e subentro in `script`) |
| `billing_account` | riscrivere | FK con `ON DELETE SET NULL` / `RESTRICT` (hanno solo `ON UPDATE CASCADE`); «il super admin non crea BA» (crea, con l'azienda di lavoro in sessione); il CF «del codice» (si confronta il CF del soggetto dell'istanza); 7 trigger su 17; la policy `ef_whitelist` taciuta; «Strategia di rollout» e passi sul backend |
| `istanze_utilities` | riscrivere | §7.1 e §7.6 «al massimo un cliente» con un UNIQUE che non esiste, in contraddizione col §7.3; FK con azioni inventate; «parent non sé stessa» (niente lo vieta); 4 trigger su 14; tace `chk_iu_pdp_not_fittizia` e la colonna del catasto |
| `trgfn_clienti_set_periodo` | riscrivere | Dice di sollevare `E_DATA_CHIUSURA` / `E_DATA_APERTURA`: il corpo non solleva nulla (i controlli sono in `trgfn_clienti_guard_stato_date`); «chiusura inclusiva» accanto a `[attivazione, chiusura)` (S1) |
| `trgfn_clienti_sync_stato_pdp` | riscrivere | «AT→ATTIVO, CH→DISPONIBILE, non verifica altri clienti»: segue l'occupazione per periodo (`fn_check_pdp_occupato`) e ricalcola anche il PDP lasciato; colonne dell'`UPDATE OF` e valore di ritorno sbagliati |
| `trgfn_clienti_sync_utility_from_ba` | riscrivere | Tre codici errore che non solleva più; oggi delega a `script.fn_cliente_dal_billing_account` e copia anche il ruolo |
| `trgfn_clienti_set_parent_istanza` | riscrivere | «I clienti senza PDP non partecipano» (le istanze fittizie hanno la loro catena); «strettamente minore» (è `<=`); «schema suggerito» del trigger (esiste, con altri eventi e una `WHEN`) |
| `trgfn_clienti_guard_ruolo_cliente` | riscrivere | Ruolo `'GE'` (il corpo passa `'CL'`); «verificata o creata» (verifica soltanto) |
| `trgfn_billing_account_guard_normalize` | riscrivere | Il controllo delle date (tolto: è di `script.trgfn_guard_date_validita`); «normalizza il codice» (non lo tocca); nessuno dei sei codici che solleva |
| `trgfn_billing_account_guard_soggetto_coerenza_istanza` | riscrivere | L'esempio 3 non è raggiungibile (parla prima il lock, `E_BA_ISTANZA_IMMUTABILE`); tace il controllo sul tipo di ruolo `CL`; metà pagina è cronaca di deploy |
| `fn_guard_ba_cambio_emittente` | riscrivere | «Storia: fatture e commesse. Ordini e DDT no» |
| `pdp` | ritocco | `extra_info` (è `meta`); lo stato «per eventi commerciali»; tace `attivo`, i due guard di immutabilità, `clienti.pdp_id`. «Cliente corrente: `cliente_id`» (S14) |
| `vw_pdp` | ritocco | «Non è `security_invoker`, nessuna tabella ha RLS»: false tutte e due; «letta dentro il livello DB»: nessuna vista né funzione la nomina |
| `emittenti_fiscali_billing_account`, `fn_guard_albero_ba_emittente`, `fn_guard_albero_ba_gestore_globale`, `trgfn_efba_guard_albero_emittente`, `trgfn_billing_account_link_ef` | ritocco | La definizione di storia di prima; «il super admin è bloccato»; in `efba_guard_albero` «sono TRE movimenti» (il trigger presidia anche la creazione) |
| `categorie_clienti_listini` | ritocco | «Nessun trigger di tabella» (ne ha tre); tace la RLS |
| `categorie_clienti` | ritocco | Tace `codice_interno`; «Seed iniziale» con le righe ricopiate |
| `fn_crea_cliente`, `fn_crea_billing_account` | ritocco | Mancano il parametro dell'emittente e tre codici errore |
| `fn_update_cliente` | ritocco | «PA» fra i campi modificabili (non è nella lista) |
| `fn_get_evento_stato_corrente_cliente` | ritocco | «Il guard di consistenza va messo su `clienti`» (esiste); codice del backend in una pagina DB |
| `trgfn_clienti_sync_pdp` | ritocco | «Caso 2, cambio istanza» (l'istanza è bloccata); «Caso 3» irraggiungibile |
| `vw_clienti_codice_ba`, `vw_clienti_lista` | ritocco | «Due clienti possono condividere un BA»; «le tabelle non hanno RLS»; granularità «soggetto × utility» (è per BA) |
| `istanze_dati_precontrattuali` | ritocco | FK a `tipi_utenze` (non c'è); «valuta una unique» e «immutabilità consigliata» (esistono tutte e due) |
| `vw_istanze_dati_precontrattuali_dettaglio`, `vw_istanze_utilities_dettaglio` | ritocco | La utility esposta è quella **del PDP**, non della riga né dell'istanza (S16) |
| `trgfn_pdp_a10_guard`, `trgfn_pdp_set_default_stato` | ritocco | «`NULL → valore` consentito» (le colonne sono NOT NULL); la seconda pagina è troncata a metà frase |
| `trgfn_istanze_utilities_gen_codice`, `trgfn_billing_account_gen_codice` | ritocco | `CODICE_NON_MODIFICABILE` (è `E_CODICE_NON_MODIFICABILE`); il lock copre più colonne di quelle dette |
| `trgfn_istanze_utilities_normalize` | ritocco | «Tutti i record hanno un codice generato»: la funzione non fa niente (S15) |
| `fn_lookup_utilities_per_ba`, `fn_guard_istanza_ba_emittente`, `fn_check_ba_coppia_emittente_omogenea`, `fn_ba_ha_storia_emittente`, `fn_get_storia_emittente_ba`, `fn_guard_ba_gestore_globale_storia` | ritocco | L'azienda di un BA si risolve su tre livelli, non due; i parametri di sistema quando manca l'override; per l'ultima vedi S2 |

Reggono: `fn_clienti_stessa_chiave`, `fn_guard_cliente_chiave_unica`, `trgfn_clienti_guard_stato_date`,
`trgfn_categorie_clienti_listini_guard_listino`, `trgfn_guard_istanza_del_ruolo`, `fn_istanza_di_altro_soggetto`,
`trgfn_istanze_utilities_require_utility_dichiarata`, `trgfn_istanze_dati_precontrattuali_protect_update`,
`fn_guard_istanza_ba_gestore_globale`, `fn_guard_istanza_ha_ba`, `trgfn_billing_account_guard_admin_globale`,
`trgfn_billing_account_guard_albero_emittente`, `trgfn_billing_account_guard_istanza_emittente`,
`trgfn_billing_account_require_istanza_ha_ba`, `trgfn_efba_guard_istanza_emittente`,
`trgfn_efba_guard_storia_emittente`.

### 4.2 Area A — soggetti, natura, dati societari, titoli IVA

| Pagina | Giudizio | Che cosa non è vero o manca |
| --- | --- | --- |
| `soggetti` | riscrivere | In coda il modello di prima: `tipo_soggetto` F/G/X (colonna rimossa, lo dice il punto 1 della stessa pagina), natura NOT NULL (è nullable, e più guard trattano il caso), «almeno uno fra CF e P.IVA» (decide la natura), `ON DELETE RESTRICT` su quattro FK. Tace il cambio di natura, il blocco del codice, i guard differiti. Restano buone le sezioni su regime PA, sesso, identificativo fiscale |
| `dati_societari` | riscrivere | «Cambiare natura: una società che diventa ente» (rifiutato per primo da `E_CAMBIO_NATURA_ALTRA_MACRO_TIPOLOGIA`); forma giuridica «testo»; capitale e REA «obbligatori» (decide la forma); unicità di SDI e PEC (non sono unici, e la pagina lo dice più su); la sezione «Integrazione 2025-12-03» con nature che non esistono; la frase finale «Se vuoi, posso aggiornare anche la doc…». Tace i verbi di scrittura e di eliminazione e il guard del canale |
| `soggetti_ruoli` | riscrivere | «I trigger di audit mantengono un log» (c'è solo l'ultimo autore: la tabella non ha storico); FK con azioni inventate. Tace il guard della natura ammessa e il blocco di `soggetto_id` |
| `trgfn_soggetti_normalize` | riscrivere | «Pulisce e normalizza i campi»: il corpo imposta solo lo stato proposto |
| `fn_crea_soggetto_pg` | ritocco, largo | Tabella dei parametri da rifare: SDI e PEC «unique», default `SU` / `LN` (sono NULL: decidono i parametri), natura `DI` ammessa (è rifiutata), `E_GENERICO` (è `E_CODICE`), `ragione_sociale_completa` «calcolata dal trigger» (è una colonna generata) |
| `fn_crea_soggetto_pf` | ritocco | Come sopra per la colonna generata; mancano due esiti dello stato; il contatto lo scrive `fn_crea_contatto` |
| `soggetti_titoli_iva_ambiti`, `soggetti_titoli_iva_movimenti` | ritocco | «Il titolo si spegne con `attivo`»: con righe di ambito o movimenti la disattivazione è rifiutata, si chiude `valido_al`. Tacciono la RLS |
| `soggetti_titoli_iva` | ritocco | «Un consumatore solo» (i lettori sono cinque); la sezione «Stato (aggiornato 2026-09-02)»; due rifiuti del cambio di natura mancanti |
| `trgfn_dati_societari_guard_tipo_soggetto` | ritocco | Nome del trigger; «gestisce REQUIRED» (è del guard differito su `soggetti`); un codice errore mancante |
| `trgfn_soggetti_titoli_iva_guard_coerenza` | ritocco | «Il nome sceglie l'ordine» rispetto a guard che sono `AFTER` differiti: l'ordine alfabetico non li riguarda |
| `trgfn_soggetti_valida_cf_piva_dispatch` | ritocco | Nome del trigger; «controlli locali e internazionali» (c'è solo il ramo `IT`) |
| `trgfn_soggetti_gen_codice`, `trgfn_soggetti_guard_cf_piva_obbligatori`, `trgfn_soggetti_ruoli_guard_natura_ammessa`, `trgfn_soggetti_guard_dati_societari_required`, `vw_dati_societari`, `fn_scrivi_dati_societari_alla_nascita`, `fn_annulla_movimento_titolo_iva` | ritocco | Il codice del lock; fotografie del seed; `CURRENT_DATE` dove il corpo usa il giorno operativo; «per modificare, operare sulle tabelle base» (l'app ha solo SELECT: si scrive col verbo) |

Reggono: `fn_id_fiscale_bloccato`, `trgfn_soggetti_guard_id_fiscale_immutabile`,
`trgfn_dati_societari_guard_forma_giuridica`, `vw_soggetti_ruoli_dettaglio`, `fn_ruolo_di_altro_soggetto`,
`fn_check_titolo_iva_ambito`, `fn_consuma_plafond_titolo_iva_righe`, i due guard degli ambiti,
`trgfn_soggetti_titoli_iva_movimenti_accumulatore`, `trgfn_stiva_movimenti_guard_annullo`,
`vw_stiva_movimenti_dettaglio`.

### 4.3 Area B — indirizzi, contatti, catasto

| Pagina | Giudizio | Che cosa non è vero o manca |
| --- | --- | --- |
| `catasto_unita_immobiliari` | riscrivere | Datata 3 novembre 2026, descrive colonne `indirizzo_dettaglio_id` e `istanza_utility_id`, le loro FK e un UNIQUE che non esistono; l'ER ha il verso rovesciato. Il legame vero è `istanze_utilities.catasto_unita_immobiliare_id` più la tabella ponte, e lo dice il COMMENT della tabella |
| `contatti` | riscrivere | «Un default per soggetto» (è per soggetto e contesto); FK del ruolo «ON DELETE CASCADE»; tre indici con nomi di prima. Tace il guard del contesto, il verbo `fn_crea_contatto`, due colonne. Esempi con `INSERT` diretti |
| `trgfn_contatti_set_default_contatto` | riscrivere | `NEW.utility_id` e contesto `'utility'` (sono `istanza_utility_id` e `'istanza'`); «`default_context` sempre valorizzato» (solo sul default) |
| `trgfn_soggetti_guard_soggetto_contatti` | riscrivere | Il filtro sul contesto `'soggetto'` che il corpo non ha; il nome del trigger |
| `trgfn_indirizzi_dettaglio_normalize` | riscrivere | Descrive un corpo con `INTO STRICT` su una vista: oggi delega a `fn_build_indirizzo_normalizzato`; il ramo «civico diverso da 0» è ritirato |
| `fn_search_indirizzi_dettaglio` | riscrivere | «Con lo stradario il pattern è ignorato» (è applicato sempre); data «28-11-2026», nel futuro |
| `vw_indirizzi_dettaglio` | riscrivere | `indirizzo_normalizzato` «generated column» (la scrive il trigger); «join diretto», «in futuro comune e provincia» (ci sono già) |
| `vw_indirizzi_resolved_ruolo`, `vw_indirizzi_resolved_soggetto` | riscrivere | «La vista parte dalla tabella e applica join»: sono proiezioni di `vw_indirizzi_resolved_base`; resolver con nomi che non esistono; indici «consigliati» che esistono |
| `indirizzi`, `indirizzi_dettaglio` | ritocco | «Ogni modifica va nello storico»: su queste due tabelle lo storico nasce spento (S9). In `indirizzi_dettaglio`, `proc_bump_indirizzi_dettaglio` «apre la manutenzione» (è un UPDATE neutro: il flag lo accende solo `dbops.fn_admin_merge_stradario`). Tacciono i lucchetti sul titolare e i guard differiti degli obbligatori |
| `indirizzi_soggetti` | ritocco | «La data corrente» (è il giorno operativo); tace il lucchetto e le madri |
| `catasto-architettura` | ritocco | Vera nell'essenziale; sbagliati gli eventi del trigger che aggancia il parent e due tipi nel diagramma; «il legame è 1:1» (S11) |
| `catasto_unita_immobiliari_indirizzi` | ritocco | «Al subentro la nuova istanza è collegata alla stessa unità»: il catasto si **clona** |
| `trgfn_iu_clone_catasto_from_parent` | ritocco | Promette `CATASTO_SOURCE_NOT_FOUND`: oggi senza sorgente non fa niente |
| `trgfn_indirizzi_soggetti_guard_tipo_indirizzo` | ritocco | Il codice errore (`E_TIPO_INDIRIZZO_TIPO_SOGGETTO_NON_PERMESSO`), il nome e le colonne del trigger |
| `fn_crea_indirizzo_soggetto`, `fn_crea_indirizzo_ruolo` | ritocco | «Dettaglio e libero insieme: vale il dettaglio» (vale il libero); manca il terzo motivo di rifiuto |
| `trgfn_indirizzi_dettaglio_protect_update`, `trgfn_indirizzi_guard_tipo_ruolo_tipi_indirizzo`, `trgfn_soggetti_ruoli_guard_indirizzi_required`, `trgfn_indirizzi_base_normalize`, `trgfn_iu_sync_catasto_unita_indirizzo`, `fn_get_or_create_indirizzo_dettaglio`, `fn_create_indirizzo`, `fn_crea_indirizzi_ruolo`, `fn_crea_indirizzi_soggetto`, `fn_crea_contatto`, `fn_indirizzo_elemento_dettaglio`, `vw_indirizzi_resolved_all`, `vw_indirizzi_resolved_base` | ritocco | Nomi di trigger, funzioni «(futuro)» che esistono, cronaca del passaggio dal backend, rami non più raggiungibili |

Reggono: `trgfn_contatti_guard_contesto_soggetto`, `trgfn_indirizzi_dettaglio_guard_chiave`,
`trgfn_indirizzi_guard_forma_libera`, `trgfn_indirizzi_sync_geoloc`, `trgfn_soggetti_guard_indirizzi_required`,
`fn_build_indirizzo_normalizzato`, `fn_indirizzo_elemento`.

### 4.4 Area D — ruoli d'impresa e banche

Due fatti di famiglia. I sette guard di ruolo (`trgfn_*_guard_ruolo_*`: banca, emittente, fornitore, gestore, PSP,
reseller, vettore) hanno lo stesso corpo e cambia solo il codice del ruolo: `script.fn_guard_soggetto_ruolo`
**verifica soltanto**, e più pagine dicono «verificata o creata». I tre `*_normalize` di emittenti, reseller e
vettori non fanno niente, e due pagine dicono «la generazione del codice è demandata a `config.sistema_codici`»,
dove ci sono righe solo per fornitori e vettori.

| Pagina | Giudizio | Che cosa non è vero o manca |
| --- | --- | --- |
| `gestori` | riscrivere | `soggetto_id` e la sua FK (non esistono); azioni delle FK inventate; in coda dà per vivo `uq_gestori_singleton`, che più su dice ritirato; «in fase di definizione», «Sviluppi futuri» |
| `gestori_utilities` | riscrivere | `extra` (è `meta`), `uq_gest_util`, «cancellazione a cascata», guard che la tabella non ha |
| `trgfn_soggetti_conti_bancari_guard`, `trgfn_soggetti_ruoli_conti_bancari_guard` | riscrivere | Documentano il controllo delle date e un payload che il corpo non ha più: oggi fanno solo «conto attivo» |
| `trgfn_bank_guard_ruolo_bank_branches`, `trgfn_gestori_guard_ruolo_gestore` | riscrivere | «Verificata o creata», «registra `user_insert`»; la prima nomina la tabella `anagrafiche.bank` |
| `vw_conti_bancari_per_ruolo` | riscrivere | Colonne `priority` e una CTE che non esistono; «ne espone uno solo» (la vista è piatta, e lo dice in testa): metà pagina è del modello di prima |
| `fn_get_emittente_fiscale_id` | riscrivere | Regola a due livelli (sono tre, delegata a `script.fn_get_ba_emittente_sr_id`); «circa 33 funzioni» |
| `conti_bancari` | riscrivere | «Nessuna FK» (la filiale è obbligatoria); firma di `fn_get_conto_bancario_predefinito` a due parametri (sono tre) |
| `bank_branches` | ritocco | Datata 14 novembre: nomi di trigger e funzione sbagliati, ruolo «ISTITUTO_CREDITO» (il codice è `BANK_B`), trigger «futuri» che esistono |
| `soggetti_conti_bancari`, `soggetti_ruoli_conti_bancari` | ritocco | La prima tace l'esclusione «un conto d'incasso, un solo soggetto», che la gemella descrive; `CURRENT_DATE` |
| `emittenti_fiscali` | ritocco | Il codice dell'emittente non è trattato (forma, immutabilità, uso nel codice commessa); dei trigger che vietano lo spegnimento ne nomina uno |
| `emittenti_fiscali_utilities` | ritocco | «min <= max» (il vincolo è «tutte e due o nessuna»); tace `attivo` |
| `trgfn_sepa_mandati_guard` | ritocco | `E_DATA_ATTIVAZIONE_MANDATO` (non esiste: solleva `E_DATA_ERRATA`); nome del trigger |
| `fornitori`, `vw_fornitori_dettaglio`, `trgfn_fornitori_gen_codice` | ritocco | Colonne citate negli esempi che non esistono; rating «0–100 o 1–5»; «non di lista» due righe sotto «sorgente della lista»; «`acquisti` conta oggi 11 oggetti» |
| `vettori`, `trgfn_vettori_gen_codice`, `trgfn_vettori_normalize` | ritocco | «Oggi è vuota — misurato il 2026-08-21» (una fotografia); il codice del lock; «da oggi», «fin da gennaio» |
| `resellers`, `resellers_billing_account`, `trgfn_resellers_normalize`, `trgfn_resellers_guard_ruolo_reseller`, `psp`, `trgfn_gestori_guard`, `trgfn_conti_bancari_normalize`, `trgfn_emittenti_fiscali_default_guard`, `trgfn_emittenti_fiscali_guard_ruolo_emi_fis`, `trgfn_emittenti_fiscali_normalize`, `fn_get_emittente_fiscale_pk` | ritocco | I due fatti di famiglia; vincoli e trigger taciuti; un esempio di IBAN che non passa il CHECK |
| `trgfn_emittenti_fiscali_guard_attivo` | ritirare | L'oggetto non esiste (Q4) |

Reggono: `fn_crea_emittente_fiscale`, `fn_crea_fornitore`, `fn_parametri_importo_utility`,
`trgfn_emittenti_fiscali_default_bootstrap`, i due `regime_conferma`, `fn_check_fornitore_attivo`,
`fn_guard_fornitore_attivo`, `trgfn_fornitori_guard_normalize`, `trgfn_fornitori_guard_ruolo_fornitore`,
`trgfn_psp_guard_ruolo_psp`, `trgfn_resellers_guard_attivo`, `trgfn_vettori_guard_ruolo_vettore` (la migliore della
famiglia: è il modello per le sorelle).

### 4.5 Area E — accessi

Il modello di prima, che più pagine ripetono: una tabella ponte `risorse_umane_auth_user` fra la risorsa e la
credenziale, e un accesso che si spegne quando si spegne **la** veste. Oggi il ponte non esiste, la credenziale è
accesa quando **almeno una** veste è utilizzabile, e «utilizzabile» ha una sede sola (`script.fn_veste_utilizzabile`).

| Pagina | Giudizio | Che cosa non è vero o manca |
| --- | --- | --- |
| `risorse_umane` | riscrivere | Il ponte verso Django «tramite `risorse_umane_auth_user`»; non nomina nessuno dei trigger di oggi (identità attiva, ultimo SUPER_ADMIN, sync, notifica, blocchi di disattivazione, la validità) |
| `trgfn_identita_digitali_sync_auth_user_active` | riscrivere | «Simmetrica al trigger su `risorse_umane_auth_user`», «al cutover diventerà l'unico», «doppia verifica con il legacy» |
| `fn_sync_auth_user_expired` | riscrivere | Tre strati di cronaca; in coda «UNION», «solo utenti ancora attivi», «numero di utenti disattivati»: oggi è una query sola e riallinea nei due versi |
| `fn_crea_risorsa_umana_v2` | riscrivere | Scritta come differenza dalla v1, che non esiste più; tace il rifiuto `E_RISORSA_UMANA_GIA_PRESENTE`; «post-cutover è una vista» |
| `identita_digitali` | ritocco, largo | «Se `attivo` è false la credenziale si spegne» (solo se non resta nessuna veste utilizzabile); default `CURRENT_DATE`; il profilo SUPER_ADMIN «seed id 9100» scritto da una funzione che non esiste; trigger taciuti |
| `fn_sync_auth_user_is_active` | ritocco | Metà pagina è cronaca; i chiamanti descritti sono quelli di prima |
| `fn_crea_operatore_v2`, `fn_crea_auth_user` | ritocco | La storia si ferma a settembre: mancano il sesso obbligatorio, gli indirizzi, le date che vanno su rapporto e veste; `fn_crea_admin` «(futuro)» |
| `trgfn_identita_digitali_guard_ultimo_super_admin`, `trgfn_identita_digitali_guard_coerenza`, `trgfn_risorse_umane_guard_identita_attiva`, `trgfn_risorse_umane_sync_auth_user_active`, `vw_risorse_umane_dettaglio` | ritocco | Cronaca, un id di seed, il consiglio di disabilitare il trigger, un codice errore fuori dalla tabella |

Reggono: `trgfn_identita_digitali_guard_natura_credenziale`, `trgfn_risorse_umane_guard_ruolo`,
`trgfn_risorse_umane_guard_ultimo_super_admin`, `trgfn_risorse_umane_notify_cambio_reparto`,
`fn_notify_cambio_reparto`, `fn_crea_veste_portale`, `fn_accendi_veste`, `fn_provisiona_dati_di_sviluppo`,
`vw_accessi_altri`, `vw_accessi_sistema`.

## 5. Gli oggetti senza pagina

> ⚠️ **Censimento di partenza (2026-11-22), superato dal giro 0.** Le pagine mancanti le hanno scritte i giri
> 0a-0e (§12-§16); l'elenco qui è la fotografia di quel giorno.

56 oggetti del catalogo non hanno una pagina `manual/` (uno è una vista, gli altri funzioni). Si raccolgono in
famiglie: la forma della pagina la decide Q2.

| Area | Famiglia | Oggetti |
| --- | --- | --- |
| A | **Il cambio di natura del soggetto** (nove motivi di rifiuto, il picker, i guard) | `fn_check_cambio_natura_soggetto`, `trgfn_soggetti_guard_cambio_natura`, `fn_nature_proponibili_soggetto`, `fn_soggetto_primo_documento`, `trgfn_soggetti_guard_obbligatori_ruoli`, `trgfn_soggetti_guard_forma_giuridica_natura` |
| A | Le regole per natura sul soggetto | `trgfn_soggetti_guard_sesso_policy`, `trgfn_soggetti_guard_regime_pa`, `fn_regime_pa_campo_non_ammesso`, `fn_soggetto_id_fiscale_bloccato` |
| A | **I dati societari: i verbi** | `fn_scrivi_dati_societari` (la porta di scrittura), `fn_elimina_dati_societari`, `fn_check_elimina_dati_societari`, `fn_forma_giuridica_ammessa`, `trgfn_dati_societari_guard_canale_fe` |
| A | Il titolo IVA ammesso dalla natura | `trgfn_soggetti_titoli_iva_guard_tipo_soggetto`, `fn_titolo_iva_vigente`, `fn_titolo_iva_ammesso`, `fn_titoli_iva_non_ammessi`, `fn_titoli_iva_non_ammessi_conta`, `fn_titolo_iva_vigente_su_natura_esiste` |
| B | Il tipo d'indirizzo ammesso (predicati e check) | `fn_tipo_indirizzo_ammesso_per_natura`, `fn_tipo_indirizzo_ammesso_per_ruolo`, `fn_check_tipo_indirizzo_soggetto`, `fn_check_tipo_indirizzo_soggetto_su_contesto`, `fn_check_tipo_indirizzo_ruolo`, `fn_check_tipo_indirizzo_ruolo_su_contesto` |
| B | Il picker dei tipi d'indirizzo | `fn_tipi_indirizzo_proponibili_soggetto`, `_natura`, `_ruolo`, `_tipo_ruolo` |
| B | Gli indirizzi obbligatori | `fn_indirizzi_obbligatori_ruolo`, `fn_tipo_indirizzo_obbligatorio_per_ruolo`, `fn_indirizzi_obbligatori_mancanti_ruolo`, `_soggetto`, `_soggetto_e_ruoli`, `fn_guard_indirizzi_obbligatori_ruolo`, `_soggetto`, `trgfn_indirizzi_guard_obbligatori_ruolo`, `trgfn_indirizzi_soggetti_guard_obbligatori_soggetto`, `fn_nomi_tipo_indirizzo_richiesto`, `fn_indirizzi_con_obbligatori` |
| B | **La copia di un indirizzo** (i verbi del drawer) | `fn_copia_indirizzo_soggetto`, `fn_copia_indirizzo_ruolo`, `fn_copia_indirizzo_soggetto_su_ruolo`, `fn_crea_copie_indirizzo_ruolo`, `fn_indirizzo_elemento_da_riga`, `fn_check_copia_indirizzo_soggetto`, `vw_indirizzi_soggetti_azioni` |
| C | La chiave unica del cliente manuale | `fn_guard_clienti_chiave_unica_di`, `fn_guard_clienti_chiave_unica_gestore_globale`, `trgfn_clienti_guard_chiave_unica`, `trgfn_efba_guard_clienti_chiave`, `trgfn_istanze_utilities_guard_clienti_chiave` |
| C | L'occupazione del PDP | `fn_check_pdp_occupato` |
| D | Il codice dell'emittente | `trgfn_emittenti_fiscali_guard_codice_forma` |

Due famiglie già documentate chiedono lo stesso trattamento, perché oggi la stessa regola è ripetuta, e in parte
contraddetta, in più pagine: nell'area E «la sincronizzazione dell'accesso» (tre trigger, la funzione, il batch) e
«l'ultimo SUPER_ADMIN» (quattro guard e la check); nell'area D i sette guard di ruolo.

## 6. Le guide

> ⚠️ **Censimento di partenza (2026-11-22), superato dal giro 0.** Le guide le hanno riscritte i giri 0a-0e
> (§12-§16) e i giri di codice, ciascuno nella sua riga «Guide verificate».

| Guida | Data | Che cosa non è vero o manca |
| --- | --- | --- |
| `soggetti-e-ruoli-anagrafici` | 9 ottobre 2026 | Ferma a prima dei cantieri su dati fiscali e societari, titoli IVA per natura, identificativo fiscale bloccato, cambio di natura. «REFERENTE (RE)» (`RE` è il reseller, e non c'è un ruolo referente); §5a-bis «l'emittente compare in un solo posto» (anche in `soggetti_titoli_iva`, `emittenti_fiscali_utilities`, `categorie_clienti_listini`); §5b `soggetti_ruoli.valido_dal/valido_al` (colonne che non esistono); «Vincoli e trigger» con quattro guard di `soggetti` su dodici; «in qualsiasi ordine» grazie ai trigger differiti (i guard dei dati societari sono immediati); l'ER con tipi e colonne di prima; i conti bancari «legati al ruolo» |
| `generazione-cliente` | 14 ottobre 2026 | La creazione attribuita a un `ClienteService` Django «previsto»: dal 18 ottobre la sede è `fn_crea_cliente` con `fn_crea_billing_account`, e la guida non li nomina. L'ordine dei trigger su `clienti` è sbagliato; lo stato del PDP è «AT→ATTIVO, CH→DISPONIBILE»; «l'istanza eredita indirizzo e utility dal PDP»; «il suo unico cliente» |
| `risorse-umane-e-accessi` | 25 ottobre 2026 | `DISABILITATO` descritto come veste viva in cinque punti, contro altri due punti della stessa guida e contro il CHECK che lo rifiuta; l'assunzione in quattro passi di scrittura diretta (nessuno dei quattro verbi dell'area è nominato); il trigger di sync «su UPDATE di `attivo`» (cinque colonne); un nome di trigger; il batch «ogni giorno alle 06:00» (S7); mancano la regola «persona o macchina», lo stato della veste, le liste degli accessi |
| `gestione-dei-contatti` | 19 settembre 2026 | «Un default diverso per il ruolo CLIENTE», «un solo default per contesto (soggetto, ruolo, istanza)»: la chiave è soggetto più contesto (S8). Mancano il guard del contesto e il verbo `fn_crea_contatto`, nati dopo; gli esempi sono `INSERT` diretti; l'ordine di `fn_get_contatti` |
| `gestione-conti-bancari` | 19 settembre 2026 | I guard dei legami «verificano la coerenza delle date» (è del guard generico); manca l'esclusione «un conto d'incasso, un solo soggetto», su cui poggia il perimetro degli incassi; «non si disattiva se ha legami **attivi**» (i legami non hanno `attivo`: basta che esistano); «valido oggi» (giorno operativo); l'esempio «una sostituzione pianificata» viola l'indice unico del predefinito |
| `gestione-degli-indirizzi` (a campione) | 20 novembre 2026 | §Storicizzazione «tutte le modifiche sono tracciate» (S9); `proc_bump_indirizzi_dettaglio` come riclassificazione; «27 colonne» (26); un esempio di indirizzo normalizzato in un formato che non è quello prodotto. Le regole R1-R7 reggono |
| `gestione-delle-istanze-utility` (a campione) | 4 novembre 2026 | «Ogni modifica viene storicizzata» (`istanze_utilities` non ha storico); «le utility devono coincidere» e «il PDP deve essere DISPONIBILE» al collegamento (nessun oggetto lo controlla lì: la utility si confronta alla nascita del cliente); «l'istanza non cambia PDP» (il lock non copre `pdp_id`); due relazioni dell'ER; «il vincolo 1 istanza = 1 cliente» in chiusura |
| `architettura-multi-face-auth` (sezioni su `anagrafiche`) | 25 ottobre 2026 | §3.1 «la veste nasce spenta» come regola generale (vale per l'operatore; il portale ammette la veste accesa); §9 manca il trigger su `risorse_umane` fra chi chiama la sync |

## 7. Le segnalazioni di codice

Leggendo le pagine contro i corpi sono emersi punti in cui il **codice** non fa ciò che è scritto o deciso, oppure
il modello ammette un caso che nessuno gestisce. Non sono ancora difetti: sono letture del corpo, e ognuna va
vagliata (Q1). ✔︎ = riletta sul catalogo dalla sessione che coordina; le altre sono lette dall'agente dell'area e
vanno provate con un caso costruito prima di scriverne la correzione.

| # | Dove | Che cosa |
| --- | --- | --- |
| S1 ✔︎ | `clienti.data_chiusura` | **Due significati.** `trgfn_clienti_set_periodo` calcola `[attivazione, chiusura)`: il giorno di chiusura è fuori. I COMMENT di `data_chiusura` («inclusiva») e di `periodo` («`data_chiusura+1`») dicono il contrario. `script.fn_subentro_cliente` chiude il cliente uscente a «attivazione nuova − 1 giorno», che sotto la regola del trigger lascia un giorno senza cliente sul PDP; `script.fn_disdetta_cliente` scrive la data di cessazione così com'è. Da leggere con `sviluppo-gestione-clienti-v2` |
| S2 ✔︎ | `fn_guard_ba_gestore_globale_storia` | Sceglie i BA da controllare con «ha fatture o commesse» e `LIMIT 1`, poi delega a `fn_guard_ba_cambio_emittente`, che dal 31 agosto decide su «documento numerato di qualunque famiglia». Le due definizioni non coincidono: un BA con soli ordini o DDT numerati non viene scelto; un BA con una fattura in bozza viene scelto, la delegata non solleva, e gli altri non si guardano |
| S3 ✔︎ | `vw_indirizzi_resolved_base` | Il join con `script.vw_indirizzo_completo` è sul solo `comune_id`, e quella vista ha una riga per **via**: un indirizzo libero col comune valorizzato esce una volta per ogni via del comune. Da provare con un caso |
| S4 ✔︎ | `fn_crea_soggetto_pf`, `fn_crea_soggetto_pg` | Il pre-controllo «CF già presente» confronta `id_fiscale_univoco_cf_piva` col solo CF (o la sola P.IVA), ma la colonna generata vale «CF spazio P.IVA» quando ci sono tutti e due e sono diversi. Anche l'indice unico è sulla colonna generata: il modello ammette lo stesso CF su due soggetti con P.IVA diverse. ~~Da decidere se è voluto~~ → deciso (Tid, 2026-11-23, §17.1): la chiave è la coppia, il pre-controllo si allinea all'indice nel giro T5 |
| S5 | La sincronizzazione di `is_active` | Tre casi che il trigger non copre e che riallinea solo il batch: il cambio di `auth_user_id` di una veste (la credenziale di prima resta com'era); il cambio di `soggetto_ruolo_id` della risorsa; lo spegnimento del soggetto (`fn_veste_utilizzabile` legge `soggetti.attivo`, nessun trigger su `soggetti` chiama la sync) |
| S6 | `fn_crea_risorsa_umana_v2` | `p_attivo DEFAULT true` contro la regola «la veste nasce spenta» (la funzione gemella del portale non ha default apposta); `p_is_super_admin = true` senza credenziale è ignorato in silenzio |
| S7 ✔︎ | Il job `sync_auth_user_expired_daily` | ~~Da dire quale dei due è il progetto~~. **Non è un difetto di codice: è voluto** (letto il 2026-11-22). Dal 2026-10-09 il job ha una sveglia oraria al minuto 10, perché la funzione è idempotente e una scadenza si riallinea entro l'ora invece che il mattino dopo; lo stesso changeSet ha portato `chiusura_scadenze_daily` alla sveglia oraria. Stantii sono guida, pagina e COMMENT, che dicono ancora «ogni giorno alle 06:00»: si correggono nel giro 0e. Il nome del job, che dice «daily», resta |
| S8 | I contatti | Il default è unico per (soggetto, contesto) e non scende al ruolo né all'istanza: due ruoli dello stesso soggetto condividono un default. Togliere il flag all'unico default lascia il contesto senza; nessuna promozione alla cancellazione. Un contatto con l'istanza e senza il ruolo è ammesso e non ha unicità per tipo. `trgfn_soggetti_guard_soggetto_contatti` chiede in pratica «almeno un contatto», di qualunque contesto. `script.fn_get_contatti` scarta i contatti con un'unità organizzativa quando il parametro non è passato; `fn_get_contatto_default` fra tipi diversi ordina per id |
| S9 ✔︎ | Lo storico degli indirizzi | `storicizza` ha default `false` su `indirizzi` e `indirizzi_dettaglio` (`true` sulle altre tabelle dello schema che l'hanno). ~~Voluto~~ → ⚠️ Q7 riaperta: R-BE5 (§9.1) smentisce la premessa, Tid sceglie lo storico **continuo**, strada (b) (§10). Come lavora oggi il DB (`script.trgfn_storico_generic`): una riga con `storicizza = true` lascia nello storico la versione precedente, poi il trigger rimette il flag a `false`, perché le due tabelle non sono in `config.storico_set_storicizza`; nessun oggetto del DB lo riaccende. Lo storico è quindi «a richiesta di chi scrive». Tid ricorda che le scritture dell'app passano `true`: se è così, ogni modifica fatta dall'app lascia la sua traccia. Le pagine scrivono la regola del DB e il ruolo di chi scrive, senza promettere una traccia continua; R-BE5 conferma il lato applicativo |
| S10 | `fn_search_indirizzi_dettaglio` | L'estensione del civico si confronta col valore grezzo (`'A'` non trova `/A`); `RAISE EXCEPTION` diretto invece di `fn_log_and_raise_error`; `p_limit` senza tetto |
| S11 | Il catasto | «Un'istanza, un catasto» vale solo per la strada della clonazione: nessun UNIQUE su `istanze_utilities.catasto_unita_immobiliare_id` |
| S12 ✔︎ | I reseller | `resellers.codice` è NOT NULL e nessun trigger lo genera (è la lacuna che i vettori avevano fino ad agosto). `resellers_billing_account` non ha né UNIQUE né esclusione: due reseller sullo stesso BA nello stesso periodo sono ammessi, e la colonna generata `validita` non è usata da nessun vincolo. `trgfn_resellers_guard_attivo` è scritto a mano perché la FK punta a `soggetti_ruoli`, e manca il verso opposto (un legame verso un reseller spento) |
| S13 | `psp` | Unica specializzazione senza blocco della cancellazione e senza lock del codice; nessuna FK punta alla tabella, quindi `psp.attivo` non ferma niente |
| S14 | `pdp.cliente_id` | COMMENT e `vw_pdp` la presentano come «cliente corrente». Da verificare chi la scrive: l'unica funzione del DB che aggiorna `pdp` è `trgfn_clienti_sync_stato_pdp` (R-BE2 per il lato applicativo). Sullo stesso `pdp` due presìdi dell'immutabilità, di cui il secondo non parla mai. ⚠️ Precisato nel giro 0a (§12.2): `trgfn_clienti_sync_stato_pdp` scrive solo `stato_pdp_id`, quindi nessuna funzione del DB scrive `cliente_id`; e il presidio muto è il **lock delle colonne** (`trg_pdp_a10_lock_columns_upd`), che per nome viene dopo `trg_pdp_a10_guard_upd`, non il guard |
| S15 | Quattro trigger che non fanno niente | `trgfn_istanze_utilities_normalize`, `trgfn_emittenti_fiscali_normalize`, `trgfn_resellers_normalize`, `trgfn_vettori_normalize` sono `RETURN NEW` e scattano a ogni scrittura |
| S16 | Le viste di dettaglio delle istanze | `vw_istanze_dati_precontrattuali_dettaglio` mostra come utility della riga quella del PDP: su un'istanza con più utility tutte le righe mostrano la stessa. `vw_indirizzi_dettaglio` ha un join interno che fa sparire i civici di una via che non si risolve |
| S17 | I clienti | Un cambio di `istanze_utilities.pdp_id` dopo la nascita del cliente non arriva al cliente fino alla sua prossima scrittura (la colonna dell'istanza non è bloccata). `fn_crea_cliente` rifiuta la chiave sconosciuta, `fn_update_cliente` la ignora in silenzio |
| S18 | I conti bancari | «Il conto è attivo» sta in due sedi (il guard `BEFORE` e il trigger differito dell'automazione ATTIVO, che così non parla mai per primo). «Un conto predefinito non si blocca» la tiene solo il backend. `paese` non si ricalcola al cambio di IBAN. `emittenti_fiscali_utilities.utility_id` è `bigint`, `config.utilities.id` è `integer` |
| S19 | Le FK geografiche | `ON DELETE SET NULL` su `indirizzi`, nessuna azione su `indirizzi_soggetti`: gemelle che divergono, e il SET NULL urterebbe il CHECK della forma libera |
| S20 | `trgfn_soggetti_guard_cf_piva_obbligatori` | Guarda solo `IS NULL`: una stringa vuota passa la presenza |
| S21 | Forma | Trigger senza fascia nel nome (`trg_soggetti_normalize_ins_upd`, `trg_soggetti_valida_cf_piva_dispatch_ins_upd`, `trg_dati_societari_guard_tipo_soggetto_ins_upd`, tre su `billing_account`); variabili senza `%TYPE` (`trgfn_gestori_guard`, `trgfn_risorse_umane_guard_ruolo`, `trgfn_soggetti_valida_cf_piva_dispatch`); `zeroerp_app` ha il DML sulla vista `vw_risorse_umane_dettaglio`; il codice `CODICE_NON_MODIFICABILE` senza prefisso è ancora in `config.messaggi_errore` → La parte sul DML della vista è chiusa: decisa da Tid il 2026-11-23, lavoro di `brief-db-porte-aperte-dalla-sola-guc` §5 (§19.3). Il resto resta in T11 |
| S22 | I nomi `_v2` | `fn_crea_operatore_v2` e `fn_crea_risorsa_umana_v2` non hanno più una versione accanto: è un nome rimasto. Caso analogo `fn_sync_auth_user_expired`, che ora anche riaccende. → Tutta nel brief degli accessi (T9, §17.1) |
| S23 | Lo strumento della doc | `scripts/gen_db_docs.py` non mostra i vincoli `EXCLUDE` fra i vincoli della scheda (`ex_clienti_no_overlap_stesso_pdp`, `ex_categ_cli_listini_no_overlap`): compaiono solo fra gli indici |

I rami irraggiungibili di `trgfn_clienti_set_parent_istanza` non sono qui: sono il §2.1 di
[brief-db-catena-istanze-pdp](brief-db-catena-istanze-pdp.md).

## 8. I metadati

Stato dei COMMENT dello schema al 2026-11-22 (catalogo di dbdev). Si riscrivono interi, secondo
`linee-guida-sql.md` §5d, nel giro dei metadati.

**Senza COMMENT.** 7 funzioni su 195 (le cinque `trgfn_*_gen_codice`, `trgfn_iu_clone_catasto_from_parent`,
`trgfn_indirizzi_dettaglio_protect_update`); 9 viste su 19; la tabella `risorse_umane`; 166 colonne su 551, più
fitte in `soggetti` (20 su 27), `indirizzi_dettaglio` (17 su 21), `risorse_umane` (12 su 16), `billing_account` (12
su 19), `indirizzi` (11 su 20), `soggetti_titoli_iva` (10 su 23); 273 trigger su 328.

**Con marcatori** (nomi di brief, date, id di changeSet, «§», «Tid»): 97 funzioni su 195, 9 tabelle, 4 viste, 23
colonne.

**Dicono il falso.**

| # | Dove | Che cosa |
| --- | --- | --- |
| M1 | `clienti.data_chiusura`, `clienti.periodo` | «Inclusiva», «`data_chiusura+1`»: il corpo calcola la chiusura esclusa (S1) |
| M2 | `clienti.pdp_id` | «→ `config.pdp.id`»: la tabella è `anagrafiche.pdp` |
| M3 | Tabella `billing_account` | «Storico dei codici cliente definitivi per utility» |
| M4 | Tabella `identita_digitali`, colonna `auth_user_id` | «Una sola attiva», «mapping 1:1»: gli indici unici sono per (credenziale, veste) |
| M5 | Tabella `emittenti_fiscali` | «Preferenze di numerazione, IBAN predefinito»: nessuna colonna del genere |
| M6 | Tabelle `vettori`, `resellers` | Ruolo «RES»: i codici sono `VT` e `RE`; quello dei vettori è copiato dai reseller |
| M7 | Tabella `soggetti_titoli_iva_ambiti` | «A spegnere il titolo c'è `attivo`»: con righe di ambito la disattivazione è rifiutata |
| M8 | Tabella `pdp` | «Storicizzazione obbligatoria»: `storicizza` è un booleano che si può spegnere; il NOT NULL di `meta` si chiama ancora `pdp_extra_info_not_null` |
| M9 | `fn_guard_ba_gestore_globale_storia`, i quattro guard dell'albero | «Fatture o commesse» (S2); in `trgfn_efba_guard_albero_emittente` «TRE movimenti» contro «Movimento 4» nel corpo |
| M10 | `fn_crea_cliente` | Attribuisce il rifiuto «la utility richiede il PDP» al trigger sbagliato |
| M11 | `fn_crea_risorsa_umana_v2` | «Body identico a v1 salvo…» |
| M12 | `trgfn_emittenti_fiscali_normalize`, `trgfn_resellers_normalize` | «Codice demandato a `config.sistema_codici`»: nessuna riga per i due |
| M13 | `trgfn_billing_account_guard_normalize`, `trgfn_conti_bancari_normalize` | «Normalizza il codice», «aggiorna l'audit»: i corpi non lo fanno |
| M14 | `trgfn_bank_guard_ruolo_bank_branches` e gli altri guard di ruolo | Tabella `anagrafiche.bank`; nei corpi «ID vero (nuovo o esistente)», «creazione/verifica» |
| M15 | `trgfn_soggetti_titoli_iva_movimenti_accumulatore`, `trgfn_soggetti_titoli_iva_guard_tipo_soggetto` | Citano come vive `fn_consuma_plafond_titolo_iva` e `trgfn_soggetti_guard_titoli_iva_ammessi`, che non esistono |
| M16 | `trgfn_soggetti_guard_sesso_policy`, `trgfn_soggetti_guard_forma_giuridica_natura`, `fn_scrivi_dati_societari` | Descrivono un cambio di natura fra macro-tipologie, oggi vietato |
| M17 | `fn_lookup_utilities_per_ba`, `fn_parametri_importo_utility`, `fn_guard_istanza_ba_emittente`, `fn_indirizzo_elemento`, i due `fn_tipo_indirizzo_ammesso_*` | Elenchi di lettori e di chiamanti non più veri |
| M18 | `script.fn_veste_utilizzabile` | «`CURRENT_DATE`»: il corpo usa il giorno operativo. Fuori schema, segnalato |

### 8.1 Le voci trovate nei giri 0a-0e (raccolte il 2026-11-23)

I giri 0a-0e hanno trovato altri metadati falsi. Questo elenco è la loro sede: i §x.2 dei giri rimandano qui, perché il
giro dei metadati parta da una lista e non da sei. Il «(§x.2)» di ogni riga dice il giro che l'ha trovata. La colonna «Sede» dice **dove si corregge**, e decide chi lo fa:

* **COMMENT**: un `COMMENT ON`, nel giro dei metadati;
* **corpo**: un commento dentro il corpo di una funzione, che si cambia solo con un `CREATE OR REPLACE`. Lo corregge
  il giro di codice che riscrive quella funzione; se nessun giro la tocca, resta nel giro dei metadati, che allora
  riscrive il corpo solo per il commento;
* **seed**: una riga di `80_data`, che si corregge dal CSV (`linee-guida-sql.md` §11.2), non con un `UPDATE`.

⭐ Regola per i giri di codice: il COMMENT resta attaccato alla funzione anche dopo un `CREATE OR REPLACE`. Un giro
che riscrive una funzione ne riscrive anche il COMMENT, nello stesso changeSet, e la voce si spunta qui: così nessun
COMMENT si scrive due volte.

| # | Dove | Che cosa | Sede |
| --- | --- | --- | --- |
| M9-bis | `trgfn_billing_account_link_ef`, `trgfn_efba_guard_storia_emittente` | «Fatture o commesse», come M9 (§12.2) | COMMENT |
| M19 | `fn_get_emittente_fiscale_id` | La regola dell'azienda del BA a due livelli: sono tre (§12.2) | corpo |
| M20 | `emittenti_fiscali_billing_account.emittente_soggetto_ruolo_id` | «→ `soggetti_ruoli.id`»: la FK punta a `emittenti_fiscali.soggetto_ruolo_id` (§12.2) | COMMENT |
| M21 | `trgfn_clienti_sync_utility_from_ba` | «Scrive se manca» vale per la utility, non per il ruolo, che il guard prima rifiuta NULL (§12.2) | COMMENT |
| M15-bis | `trgfn_soggetti_titoli_iva_guard_coerenza`, `fn_consuma_plafond_titolo_iva_righe` | «Il nome sceglie l'ORDINE»; «l'imponibile si legge dalla riga» (il corpo usa l'importo passato e pretende che coincida) (§13.2) | COMMENT |
| M22 | `trgfn_soggetti_titoli_iva_guard_tipo_soggetto` | Nomina come vivo `trgfn_soggetti_guard_titoli_iva_ammessi`, ritirato il 2026-11-14 (§13.2) | corpo |
| M16 | `trgfn_soggetti_guard_forma_giuridica_natura` | ⚠️ Correzione di M16: questo COMMENT non descrive il cambio di natura, ha solo un marcatore «Brief: …» (§13.2) | COMMENT |
| M23 | `indirizzi_dettaglio.storicizza` | «Default=True», quando è `false`. ✅ Riscritto dal giro 1 (`20261123-38`, §18), insieme a quelli di `indirizzi` e `config.stradario` | COMMENT |
| M24 | `fn_check_tipo_indirizzo_soggetto` | «I tipi che chi chiama vede»: le tabelle sotto non hanno RLS, nessun filtro (§14.2) | COMMENT |
| M25 | `contatti.default_context`, `contatti.is_default` | «soggetto\|ruolo\|utility», «per il soggetto»: il contesto è `istanza`, la chiave è soggetto e contesto (§14.2) | COMMENT |
| M17-bis | `fn_indirizzi_con_obbligatori`, i predicati del tipo ammesso | Marcatori di cantiere; i lettori veri (§14.2) | COMMENT |
| M26 | `vettori.soggetto_ruolo_id`, `fornitori.rating` | «Ruolo atteso: RES» (è `VT`); «0-100 o 1-5» (il CHECK è 0..100) (§15.2) | COMMENT |
| M27 | `trgfn_emittenti_fiscali_guard_codice_forma` | «`varchar(10)`»: la colonna è `varchar(32)`, il limite di 10 lo tiene il CHECK. Lo ripete il test 9 del suo pgTAP (§15.2) | corpo, pgTAP |
| M14-bis | Tre guard di ruolo | «Nuovo o esistente» nel corpo (§15.2) | corpo |
| M28 | `identita_digitali.tecnica` | «Non ha MAI il profilo SUPER_ADMIN»: nessun oggetto lo impedisce (S63) | COMMENT, o la regola con T8 |
| M29 | `fn_sync_auth_user_expired`, `maintenance.proc_sync_auth_user_expired_job`, `pgagent.pga_job.jobdesc` di `sync_auth_user_expired_daily` | «Batch notturno», «disattiva», «una volta per giorno aziendale»: è orario e riallinea nei due versi (§16.2) | COMMENT; il `jobdesc` dal changeSet che crea il job |
| M30 | `fn_crea_operatore_v2`, `trgfn_risorse_umane_guard_ruolo` | Un elenco di revisioni con nomi di brief; il guard tace il controllo del soggetto, e l'intestazione del corpo parla di fornitori (§16.2) | COMMENT, corpo |
| M31 | La sync della veste, `fn_crea_operatore_v2` | Commenti nei corpi che danno `DISABILITATO` per vivo (§16.2) | corpo |
| M32 | `config.codici_errore` | La nota di `E_PROFILO_ULTIMO_SUPER_ADMIN` (una sede sola, «post-cutover»); la `causa` vuota di `E_RISORSA_UMANA_SOGGETTO_MISMATCH` (§16.2) | seed |

Senza COMMENT, oltre all'elenco sopra: la tabella `risorse_umane` e quasi tutte le sue colonne, la vista
`vw_risorse_umane_dettaglio` (§16.2).

## 9. Ricadute su BE e FE

Il giro 0 non cambia nessun contratto: non ci sono ricadute da sviluppare. Ci sono cinque domande di censimento
(R-BE6, la sesta, è nata nel giro 0e: §16.3),
che la sessione DB non può chiudere perché non legge `backend/`, e la cui risposta decide che cosa scrivono le
pagine:

| # | Domanda al team BE/FE | Serve a |
| --- | --- | --- |
| R-BE1 | Quali endpoint, service o liste leggono `anagrafiche.vw_risorse_umane_dettaglio`, `vw_pdp` e `vw_clienti_codice_ba`? Nel DB nessuna vista né funzione le nomina | Dire nella pagina chi le legge, o proporne il ritiro |
| R-BE2 | Il backend scrive `anagrafiche.pdp.cliente_id`? | S14 |
| R-BE3 | Chi chiama `fn_check_fornitore_attivo` e `fn_guard_fornitore_attivo`? Nel DB nessun corpo plpgsql le nomina | Dire nella pagina i lettori veri |
| R-BE4 | La regola «un conto predefinito non si blocca» è solo nel service dei conti bancari? In quali punti | S18: se diventa una regola del DB, il brief dirà chi cambia per primo |
| R-BE5 | Ogni scrittura dell'app su `anagrafiche.indirizzi` e `anagrafiche.indirizzi_dettaglio` (UPDATE e DELETE, compresi i verbi di copia e le madri) passa `storicizza = true`? Quali no. E prima di una DELETE l'app riscrive la riga con `true`? Il DB guarda il flag *salvato*, che dopo ogni modifica è `false` (§14.2) | S9, Q7: la guida degli indirizzi dirà quali modifiche lasciano traccia |

### 9.1 Le risposte del team BE/FE — 2026-11-22

Censimento in sola lettura su `backend/`, `frontend/src` e i CSV di `80_data` (sessione BE, `dev/backend-tid`).
I test sono contati a parte: nessuno nomina direttamente gli oggetti delle domande.

**R-BE1 — I lettori delle tre viste.**

| Vista | Lettori | Esito per la pagina |
| --- | --- | --- |
| `vw_risorse_umane_dettaglio` | Due, di produzione. (1) Il lookup delle risorse umane: `anagrafiche_repository._risorse_umane_lookup`, `GET /api/v1/anagrafiche/risorse-umane/lookup/`, usato dal drawer della commessa. (2) La testata della commessa, per il nome del responsabile: `commesse_repository.get_commessa_testata`, `GET /api/v1/vendite/commesse/{id}/stato/` (anche in risposta alla PATCH della testata) | La pagina nomina i due lettori |
| `vw_pdp` | Nessuno: né il backend, né il frontend, né il catalogo delle liste (`ui/*.csv`) | Candidata al ritiro |
| `vw_clienti_codice_ba` | Nessuno per nome nel backend, ma **è viva**: è l'`entita_tabella` del ruolo CLIENTE in `config.tipi_ruoli`, letta in modo dinamico da `script.fn_get_entita_ruolo_detail`, a sua volta chiamata da `script.fn_get_search_detail`. Il percorso dell'app: `SearchRepository.get_search_detail` → `GET /api/v1/core/search/{id}/detail/` → il dettaglio della ricerca universale nel FE | La pagina nomina il lettore dinamico: **non** è da ritirare |

**R-BE2 — Il backend scrive `anagrafiche.pdp.cliente_id`?** No. Il backend non scrive mai su
`anagrafiche.pdp`, né direttamente né attraverso una funzione del DB. Fa solo letture (`LEFT JOIN
anagrafiche.pdp` nei repository di istanze utility, billing account e pagamenti), e nessuna legge
`pdp.cliente_id`. `fn_crea_cliente` non riceve il PDP nei suoi campi. La tabella non è in
`config.tabelle_gestibili`, quindi il pannello generico non la scrive. Lato DB l'unico che la scrive
è `trgfn_clienti_sync_stato_pdp`, e scrive solo `stato_pdp_id`.

**R-BE3 — Chi chiama `fn_check_fornitore_attivo` e `fn_guard_fornitore_attivo`?** Nessuno: né il
backend, né il frontend, né il DB, né i pgTAP. In `backend/` c'è solo un commento in
`portale/services/invito_portale_service.py`, il cui codice fa un controllo suo (`E_FORNITORE_NON_TROVATO`)
senza chiamarle. `E_FORNITORE_NON_ATTIVO` vive solo nei cataloghi errori. Candidate al ritiro. ⚠️ Il 2026-11-27 la
questione passa a [analisi-simmetria-acquisti-vendite](../../work-in-progress/analisi-simmetria-acquisti-vendite.md) §4.10 (D-18): la regola
«il fornitore bloccato non riceve ordini» si decide col cantiere acquisti.

**R-BE4 — «Un conto predefinito non si blocca».** Nel BE sta **solo** in
`ContiBancariService._guard_predefinito_bloccato`. Sullo stato risultante (in update, il payload sopra
le bandiere correnti) rifiuta `predefinito AND bloccato` col codice **generico** `E_ANAG_VALIDAZIONE`
(400), non con un codice suo. Lo chiamano quattro punti: crea e aggiorna del conto del soggetto, crea
e aggiorna del conto del ruolo. Non ci sono altre strade di scrittura su
`soggetti_conti_bancari`/`soggetti_ruoli_conti_bancari`, che non stanno in `tabelle_gestibili`. Nel FE
`ContoBancarioForm.vue` rende le due spunte alternative (spuntarne una toglie l'altra). La chiave i18n
`anagrafiche.conti_bancari.bloccato_predefinito_hint` esiste ma nessun componente la usa. A DB non c'è
nessun vincolo. **Se la regola passa al DB (S18):** serve un codice errore suo, con la policy
generata e il messaggio di ripiego; cambia per primo il DB, poi il BE ritira il guard e il codice
generico.

**R-BE5 — Le scritture sugli indirizzi passano `storicizza = true`?** **No, nessuna.** Il flag non
compare in nessuna scrittura dell'app su queste due tabelle. Né le whitelist delle colonne
(`INDIRIZZO_RUOLO_UPDATE_COLS`, le colonne ammesse di `update_indirizzo_dettaglio`) né le funzioni
chiamate lo portano.

| # | Scrittura | Percorso dell'app | `storicizza` |
| --- | --- | --- | --- |
| 1 | UPDATE `indirizzi` | `soggetti_repository.update_indirizzo_ruolo`, PATCH dell'indirizzo del ruolo | no |
| 2 | DELETE `indirizzi` | `soggetti_repository.delete_indirizzo_ruolo`, chiamata **dalla view** senza service | no |
| 3 | DELETE + INSERT `indirizzi` | `soggetti_service.replace_indirizzo_ruolo`, PUT dell'indirizzo del ruolo | no |
| 4 | UPDATE `indirizzi_dettaglio` | `indirizzi_repository.update_indirizzo_dettaglio` (`geo_service.update_indirizzo`), PATCH dell'indirizzo | no |
| 5 | INSERT `indirizzi` | le madri e i verbi di copia (`fn_crea_indirizzo_ruolo`, `fn_crea_indirizzi_ruolo`, `fn_copia_indirizzo_*`, `fn_crea_indirizzo_soggetto`, `fn_crea_cliente`/`fn_crea_fornitore`) | non serve all'INSERT; la riga nasce col default `false` |
| 6 | UPDATE `indirizzi_dettaglio` **nascosto** | `fn_get_or_create_indirizzo_dettaglio` (la riattivazione `attivo = true`), raggiunta dalle madri e dalle copie attraverso `fn_indirizzo_elemento_dettaglio` e `fn_create_indirizzo` | no |

Non verificate: le cancellazioni a cascata dovute alla cancellazione di un soggetto o di un ruolo.
Fuori dall'app, `dbops.fn_admin_merge_stradario` e `maintenance.proc_bump_indirizzi_dettaglio`: il
backend non le chiama.

⚠️ **R-BE5 smentisce la premessa di Q7**: Q7 riaperta e decisa di nuovo, in §10.

Le ricadute dei giri di codice, se nascono, si scrivono qui giro per giro, come nei brief precedenti.

## 10. Le decisioni di Tid

| # | Domanda | Proposta |
| --- | --- | --- |
| Q1 | **Il perimetro.** Questo brief tiene solo la documentazione, oppure anche i giri di codice che nascono dal vaglio di §7 e il giro dei metadati di §8? | Come le revisioni precedenti: tutto qui, in giri successivi al giro 0, ciascuno col via. Le segnalazioni che toccano un brief aperto (S1 con la gestione clienti, il parent con la catena delle istanze) vanno là |
| Q2 | **Gli oggetti senza pagina.** Una pagina per oggetto, oppure un testo solo per famiglia? | Un blocco comune per famiglia (`_<famiglia>.md`, come prevede lo standard) che racconta la regola una volta, e per ogni oggetto una pagina corta con cornice e Scopo che lo include: così ogni scheda ha la sua pagina e l'indice la sua descrizione, e la regola ha una sede sola. Lo stesso per le tre famiglie già documentate di §5 |
| Q3 | **`catasto-architettura`.** Dove va il racconto del flusso del catasto? | Una guida (`guide/catasto-delle-istanze`): è un flusso fra più tabelle e due schemi. La pagina della tabella diventa corta e rimanda lì; il link di `generazione-cliente` si aggiorna |
| Q4 | **`trgfn_emittenti_fiscali_guard_attivo`.** La pagina di un oggetto che non c'è più | Si ritira; «dove vive oggi la regola» scende nella pagina `emittenti_fiscali` |
| Q5 | **Le guide.** Quali entrano nel giro 0 | Le cinque dello schema per intero, ciascuna con la sua area; le tre toccate solo nei punti di §6 |
| Q6 | **L'ordine e il passo.** Un'area per sessione, nell'ordine C, A, B, D, E | Come in §2. La rigenerazione della doc dopo ogni area, non alla fine |
| Q7 | **Lo storico degli indirizzi (S9).** `storicizza` spento su `indirizzi` e `indirizzi_dettaglio` è voluto? | Serve prima del giro 0c: se è voluto la pagina dice «a richiesta» e la guida si corregge; se non lo è, è un difetto e la pagina lo porta in «Che cosa oggi non copre» |
| Q8 | **Il batch degli accessi (S7).** Giornaliero alle 06:00 o ogni ora? | Serve prima del giro 0e, per lo stesso motivo |

**Decise da Tid il 2026-11-22.** Q1-Q6 come proposte, con una precisazione su Q1: prima si chiude tutto il giro 0
(documentazione), e i giri che cambiano il comportamento vengono per ultimi. Q7: voluto (S9) — ⚠️ **riaperta e
decisa di nuovo il 2026-11-22, vedi sotto**. Q8: Tid non ricordava
se fosse una scelta dello sviluppo; letto nel changelog, è voluto dal 2026-10-09 (S7), quindi si corregge la
documentazione e non il job.

**Q7 riaperta — Tid, 2026-11-22: strada (b), le modifiche agli indirizzi lasciano traccia.** La prima
risposta («voluto») si appoggiava al ricordo che le scritture dell'app passino `storicizza = true`:
R-BE5 (§9.1) lo smentisce, nessuna lo fa. Oggi nessuna modifica a un indirizzo lascia traccia.
Decisione: lo storico di `indirizzi` e `indirizzi_dettaglio` diventa **continuo**, come quello di
`indirizzi_soggetti` e di `soggetti`, con la garanzia nel DB e non nei cinque punti del BE (che
dimenticherebbero il prossimo percorso di scrittura, e non coprono la riattivazione dentro
`fn_get_or_create_indirizzo_dettaglio`). **Richiesta al team DB**, come giro di codice (in coda, Q1):
le due tabelle in `config.storico_set_storicizza`, e il default di `storicizza` allineato alle altre
tabelle dello schema, più le righe esistenti; la forma la decide il team DB. **Ricadute BE:** nessuna
attesa; il BE non passa il flag. Il giro 0c scrive le pagine e la guida col comportamento di oggi
(«nessuna traccia») in «Che cosa oggi non copre», col rimando a questo giro. ✅ **Fatto (sessione DB,
2026-11-22, dopo il merge della PR #204):** il giro 0c, committato prima della risposta, scriveva «È voluto»;
corretti `manual/indirizzi.md`, `manual/indirizzi_dettaglio.md` («Che cosa oggi non copre») e la guida
`gestione-degli-indirizzi` §Storicizzazione. ✅ **Tid, 2026-11-22: anche `config.stradario`**, che aveva la
stessa regola «a richiesta»: lo storico continuo vale per tutte e tre le tabelle, e il giro di codice di Q7 porta
anche lei in `config.storico_set_storicizza`, col default e le righe esistenti. Quali scritture dello stradario
passano oggi il flag non è censito (R-BE5 copriva le due tabelle degli indirizzi): con la regola nel DB non serve.
⚠️ La pagina `config/manual/stradario.md` dice ancora «il front-end dovrà sempre impostare a true»: è fuori da
questa revisione (schema `config`), si corregge col giro di codice.

## 11. Alla chiusura

* Ogni pagina `manual/` passa i sei controlli di `standard-guide.md` con la data aggiornata; nessun link `/dbzero/…`
  o `/guide/…` morto; nessun nome citato che il catalogo non conosce.
* Ogni oggetto dello schema ha la sua pagina, e l'indice dello schema non porta più marcatori come descrizioni.
* Le sezioni «⚠️ Che cosa oggi non copre» rimaste aperte hanno ciascuna un giro o un brief che le chiude.
* Le segnalazioni di §7 sono tutte vagliate: difetto con il suo giro, oppure voluta e scritta come tale nella
  pagina. Una segnalazione che il vaglio (§17) manda in un brief vicino o in uno nuovo conta come vagliata quando
  quel brief la porta scritta, col rimando a questo.
* Il brief va in `work-done/` quando i giri sono applicati e le domande R-BE hanno risposta.
* I residui dei giri chiusi (§32) hanno ciascuno un esito: chiuso, oppure portato nel brief del suo tema.
* ✅ (2026-12-04, nel registro e in PROJECT_CONTEXT) **Debito da portare nel registro dei residui** (con la riga in
  PROJECT_CONTEXT): «`anagrafiche` sul verbo, per tutte le specializzazioni insieme». Fornitori, vettori, PSP e le altre specializzazioni oggi sono scrivibili dall'app;
  T13 non le porta al modello «una scrittura = un verbo» (D-T13-11 a, Tid, 2026-11-29, §31.5.2).

## 12. Giro 0a — l'area C, 2026-11-22 (scritto, committato)

> Spostata il 2026-11-30 in [brief-db-revisione-anagrafiche-storia](brief-db-revisione-anagrafiche-storia.md) §12, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 13. Giro 0b — l'area A, 2026-11-22 (scritto, committato)

> Spostata il 2026-11-30 in [brief-db-revisione-anagrafiche-storia](brief-db-revisione-anagrafiche-storia.md) §13, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 14. Giro 0c — l'area B, 2026-11-22 (scritto, committato)

> Spostata il 2026-11-30 in [brief-db-revisione-anagrafiche-storia](brief-db-revisione-anagrafiche-storia.md) §14, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 15. Giro 0d — l'area D, 2026-11-22 (scritto, committato)

> Spostata il 2026-11-30 in [brief-db-revisione-anagrafiche-storia](brief-db-revisione-anagrafiche-storia.md) §15, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 16. Giro 0e — l'area E, 2026-11-22 (scritto, committato)

> Spostata il 2026-11-30 in [brief-db-revisione-anagrafiche-storia](brief-db-revisione-anagrafiche-storia.md) §16, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 17. Il vaglio per temi — proposta del 2026-11-23

Le 68 segnalazioni stanno in sei tabelle (§7, 12.3, 13.3, 14.3, 15.3, 16.3). Quasi tutte sono lette sui corpi e non
provate, e mescolano difetti, scelte da dichiarare, forma e permessi. Vagliarle una per una sono 68 decisioni. Per
**tema** sono una decina, e ogni tema è già un giro di codice. Per ogni tema Tid decide **dove va** (qui, nel brief
vicino, in un brief nuovo) e l'**ordine**. Dentro un tema, il giro distingue ancora difetto da scelta voluta, riga per
riga, e scrive la scelta nella pagina.

Due regole valgono per tutti i giri:

* **Ogni segnalazione non ✔︎ entra nel suo giro con un pgTAP che costruisce il caso e lo vede rosso**, prima della
  correzione (regola zero, corollario sui test). Se il caso non si costruisce, la segnalazione non era un difetto, e
  lo si scrive.
* **I pgTAP vanno col loro tema**: i test mancanti elencati in coda a §12.3-16.3, e i rossi in baseline della
  famiglia (`create-soggetto-gestori.sql` con T7; i quattro della sync, `test-sync-auth-user-is-active-multi-role`,
  `test-fn-sync-auth-user-is-active-or`, `test-identita-digitali-unique-multi-veste`,
  `test-identita-digitali-guard-coerenza`, con T8). Non c'è un giro solo per i pgTAP.

| Tema | Segnalazioni | La più grave, sul modello | Proposta: dove va |
| --- | --- | --- | --- |
| **T1** Lo storico degli indirizzi | S9 | Nessuna modifica fatta dall'app lascia traccia | Qui. **Deciso** (Q7), è il giro 1 (§18) |
| **T2** I permessi delle viste e delle funzioni | S21 (il DML), S37 (`security_invoker`), S40, S51, S58, S68 | `fn_soggetto_primo_documento` e `fn_titoli_iva_non_ammessi_conta` sono `SECURITY DEFINER` con EXECUTE a `PUBLIC` | Qui, giro 2. Il `REVOKE` del DML sulle viste va nel loop dei grant, non in un changeSet a parte (`linee-guida-sql.md` §11.8) |
| **T3** Il cliente e il PDP | S1, S14, S16 (prima metà), S17, S34, S35, S36, S37 (`vw_pdp`); il ritiro di `vw_pdp` (R-BE1) | S1: il subentro lascia un giorno senza cliente sul PDP | **S1 in [sviluppo-gestione-clienti-v2](../../work-in-progress/sviluppo-gestione-clienti-v2.md)** (Q1). Il resto qui. La catena delle istanze resta in [brief-db-catena-istanze-pdp](brief-db-catena-istanze-pdp.md) |
| **T4** L'azienda del billing account | S2 ✔︎, S24, S25, S26, S27, S28, S29, S31 ✔︎, S32, S33 | S2: due definizioni di «storia» fanno scegliere i BA sbagliati da controllare | Qui. S27 monta su `vendite.fatture` il guard che ordini, DDT, commesse e resi hanno già: poggia su un pezzo comune già fatto, quindi il fermo allentato del 2026-10-25 lo ammette |
| **T5** Il soggetto: natura, identificativo, ruoli | S4, S20, S30, S38 ✔︎, S41, S42, S43, S52 | S38: passando dalla natura vuota si aggirano i due divieti definitivi del cambio di natura | Qui. Bloccare `soggetti_ruoli.tipo_ruolo_id` (S30) chiude anche S52 e metà di S49 |
| **T6** Lo spegnimento del soggetto e il contatto obbligatorio | S39, S45 | Un soggetto non si spegne: delle nove figlie che bloccano, sette non hanno `attivo` | **Brief nuovo**: è una decisione di modello («che cosa vuol dire spegnere un soggetto»), non una correzione |
| **T7** Indirizzi e contatti | S3 ✔︎, S8, S10, S11, S16 (seconda metà), S19, S46, S47, S48, S49, S50 | S3: un indirizzo libero esce una volta per ogni via del comune. S48: un requisito nuovo blocca la prossima scrittura di chi esiste già | Qui. ⚠️ 2026-11-23: la porta di S50 (`zeroerp.maintenance_indirizzi_dettaglio`) è la **porta 14** di `brief-db-porte-aperte-dalla-sola-guc`: ~~la regola si decide lì (D-C), e D-D propone di applicarla qui, in T7~~ ⚠️ decise da Tid il 2026-11-23: D-C **b**, D-D **a**, la porta la chiude il giro 1 di quel brief, non T7. T7 non tocca `trgfn_indirizzi_dettaglio_protect_update` |
| **T8** Ruoli d'impresa, conti, emittente | S12 ✔︎, S13, S15 (parte), S18, S53, S54, S55, S56, S57; il ritiro di `fn_check_fornitore_attivo` e `fn_guard_fornitore_attivo` (R-BE3); «un predefinito non si blocca» al DB (R-BE4) | S12: `resellers.codice` è NOT NULL e nessuno lo genera. S53: un emittente con fatture si spegne | Qui, salvo S53, che tocca tutte le tabelle di documento che puntano a `soggetti_ruoli`: ~~da decidere se è un tema proprio~~ → lo è, T12 (§17.1) |
| **T9** Gli accessi | S5, S6, S22 (⚠️ tutta, §17.1), S59-S67, R-BE6 | S59: una credenziale rimasta senza vesti resta accesa per sempre. S61: l'ultimo SUPER_ADMIN si sposta senza passare da un guard | **Brief DB nuovo sugli accessi**, che porti anche **R-4** di [piano-be-fe-accessi-credenziale-e-vesti](piano-be-fe-accessi-credenziale-e-vesti.md) (la veste revocata), che aspetta un brief DB mai scritto. S67 (lo shop nasce acceso o spento) è la stessa materia di R-4 |
| **T10** I titoli IVA | S44 | Nessuna funzione scrive i movimenti `NOTA_CREDITO`, e niente impedisce di restituire più di quanto la fattura aveva consumato | Qui, oppure col cantiere che porterà le note di credito: ~~da decidere~~ → qui (§17.1). ⚠️ 2026-12-01: in un brief suo, [brief-db-titoli-iva-restituzione-plafond](brief-db-titoli-iva-restituzione-plafond.md) (§34) |
| **T11** La forma | S15 (i quattro `*_normalize` vuoti), S21 (fasce, `%TYPE`, `CODICE_NON_MODIFICABILE`), ~~S22 (i nomi `_v2`)~~ → in T9 (§17.1) | — | Qui, per ultimo |
| fuori DB | S23 (`scripts/gen_db_docs.py` non mostra i vincoli `EXCLUDE` fra i vincoli) | — | Una correzione dello strumento della doc, quando Tid lo dice |

Già chiuse: **S7** (voluto, la doc è corretta nel giro 0e).

**L'ordine proposto** dei giri che restano qui, per gravità sul modello: T1 (giro 1), T2 (giro 2), T5, T7, T4, T8,
T3, T10, T11. ⚠️ Deciso con T12 dopo T8: §17.1.

**Le tre decisioni aperte**, con la proposta (⚠️ decise il 2026-11-23: §17.1):

| # | Domanda | Proposta |
| --- | --- | --- |
| S4 | Lo stesso codice fiscale su due soggetti con partite IVA diverse è ammesso? | Il difetto c'è comunque: il pre-controllo dei due verbi e l'indice unico dicono due regole diverse. Tid sceglie la regola; il giro T5 porta la seconda sede sulla prima |
| S64 | `ATTIVO` in `script.fn_stato_veste` vuol dire «accesa» o «utilizzabile»? | Resta «accesa», come dice il suo COMMENT, e la lista degli accessi mostra l'utilizzabilità a parte. Si decide nel brief degli accessi (T9) |
| S67 | La veste dello shop nasce accesa (COMMENT di `fn_crea_veste_portale`) o spenta, accesa dalla verifica dell'email (`architettura-multi-face-auth` §8.2)? | Nel brief degli accessi (T9), insieme a R-4: lo shop self-service non c'è ancora |

### 17.1 Decise da Tid — 2026-11-23

* **Le proposte della tabella, tutte accettate**: T2, T4, T5, T7, T8, T11 qui; T3 qui, con S1 in
  [sviluppo-gestione-clienti-v2](../../work-in-progress/sviluppo-gestione-clienti-v2.md); T6 in un brief nuovo; T9 in un brief DB nuovo sugli
  accessi, con R-4 del piano accessi (la veste **non** si tratta qui); S23 fuori DB, quando lo dice Tid. L'ordine è quello
  proposto, con T12 dopo T8: T2 (giro 2), T5, T7, T4, T8, T12, T3, T10, T11.
* **T10, i titoli IVA: qui**, come giro di questa revisione e non col cantiere delle note di credito. ⚠️ Revocato da
  Tid il 2026-12-01 per il solo T10: dopo l'analisi va in
  [brief-db-titoli-iva-restituzione-plafond](brief-db-titoli-iva-restituzione-plafond.md) (§34).
* **S4: la chiave è la coppia** CF e P.IVA, come l'indice unico `uq_soggetto_idstato_id_fiscale_univoco`. Il giro T5
  allinea il pre-controllo «già presente» di `fn_crea_soggetto_pf` e `fn_crea_soggetto_pg` all'indice. Argomento sul
  modello: i membri di un gruppo IVA hanno la stessa P.IVA e CF diversi.
* **S64, S67**: nel brief degli accessi (T9).
* **S22, i nomi `_v2`: tutta in T9**, non in T11 (Tid, 2026-11-23): sono verbi degli accessi che quel brief riscrive
  per S6 e S65, e due brief sulle stesse funzioni si pestano i piedi. Il rinomino e la sua richiesta al BE le scrive lì.
* **S53 è un tema proprio: T12, lo spegnimento dell'emittente.** La regola di Tid: **un emittente definito non si
  spegne se ha qualunque cosa associata** (un'anagrafica, un documento, un registro, una riga di qualunque tabella che
  lo nomini), non solo le figlie che oggi fermano lo spegnimento. Il giro, prima di costruire, cerca la decisione
  esistente sullo spegnimento dei ruoli (l'automazione ATTIVO, `E_ATTIVO_*`) e dice se la completa o la revoca; censisce
  le tabelle che puntano all'emittente (direttamente o attraverso `soggetti_ruoli`). Viene dopo T8 (Tid, 2026-11-23),
  che tocca gli stessi ruoli d'impresa. Il resto di S53 si divide così: il primo emittente nato spento va con T12; la
  FK mancante di `emittenti_fiscali.valuta_id` va con S29, in T4.
  ⚠️ **T12 prende anche D-T8a-6** (Tid, 2026-11-27, §25.10): `soggetti_ruoli` non ha `attivo`, e «il legame del
  ruolo vuole un ruolo acceso» si decide insieme a che cosa vuol dire un ruolo acceso.
  ⚠️ **T12 prende anche Q-DB-1 e D-U-14** di
  [brief-db-utility-gestite-dall-emittente](brief-db-utility-gestite-dall-emittente.md) §12.1 (Tid, 2026-11-28).
  Un'azienda che gestisce utility non si spegne, e il rifiuto `E_ATTIVO_BLOCK_CHILDREN_ACTIVE` dà un rimedio
  sbagliato («spegnere le righe»): la riga non si spegne, ha un `attivo` fisso a `true`. D-U-14 propone di togliere
  quella colonna, così il rifiuto diventa `…_CHILDREN_EXIST`, il cui rimedio è «togliere le righe».
  ⭐ **La proposta di Tid (2026-11-28): un'azienda che ha lavorato non si spegne, si ritira con una data**, come
  le voci di catalogo con `obsoleto_dal` (guida [uso-di-obsoleto](../../../guide/uso-di-obsoleto.md)). Da quella data
  non nasce niente di nuovo, e quello che c'è resta valido, congelato a quella data. Completa la regola di sopra, non
  la revoca. Con qualcosa associato non si spegne. `attivo` resta per l'azienda vuota creata per errore. Fatti
  (catalogo dello scratch, 2026-11-28):
  * il block generico risponde già `E_ATTIVO_BLOCK_SI_RITIRA` («si ritira con una data») quando il padre ha
    `obsoleto_dal`: su `emittenti_fiscali` basta la colonna, senza codice nuovo;
  * già oggi un'azienda con anche un solo billing account non si spegne: il collegamento del BA non ha `attivo`, e
    il block conta ogni sua riga. Lo spegnimento funziona solo su un'azienda vuota;
  * il confronto con la data operativa ha un BB, `script.fn_e_obsoleto`. Il rifiuto del nuovo su una voce ritirata
    è `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA`, ma è agganciato per relazione: va montato dove serve.

  Le domande per Tid, prima di costruire:
  * **D-T12-1 — che cosa si ferma dalla data**: i clienti nuovi, i billing account, le utility, i preventivi; e i
    documenti nuovi sui clienti che ci sono già?
  * **D-T12-2 — che cosa continua**: incassi delle fatture emesse, note di credito, chiusura dei DDT aperti,
    fatturazione dell'ultimo periodo dei contratti in corso, i job e le distinte.
  * **D-T12-3 — `attivo` dell'azienda**: resta per la sola azienda vuota (proposta), o si ritira anche lui.
  * **D-U-14** (sopra): la colonna `attivo` della riga delle utility si toglie (proposta).
  ⚠️ Vicino da leggere nel giro: [brief-db-block-attivo-e-validita](brief-db-block-attivo-e-validita.md) (il block
  e la validità delle figlie, lo stesso trigger; chiuso il 2026-11-28: il block conta anche le figlie scadute).

## 18. Giro 1 — Q7, lo storico continuo di indirizzi, civici e vie (2026-11-23, applicato, pgTAP verdi, committato)

> Spostata il 2026-11-30 in [brief-db-revisione-anagrafiche-storia](brief-db-revisione-anagrafiche-storia.md) §18, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 19. Giro 2 — T2, i permessi delle viste e delle funzioni (2026-11-23, analisi letta sul catalogo)

> Spostata il 2026-11-30 in [brief-db-revisione-anagrafiche-storia](brief-db-revisione-anagrafiche-storia.md) §19, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 20. Giro 3 — T5, il soggetto: natura, identificativo, ruoli (2026-11-23, decise da Tid; applicato, pgTAP verdi, committato il 2026-11-24)

> Spostata il 2026-11-30 in [brief-db-revisione-anagrafiche-storia](brief-db-revisione-anagrafiche-storia.md) §20, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 21. Giro 4 — T7a, gli indirizzi (2026-11-24: decisioni prese, applicato, pgTAP verdi)

> Spostata il 2026-11-30 in [brief-db-revisione-anagrafiche-storia](brief-db-revisione-anagrafiche-storia.md) §21, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 22. Giro 5 — T7b, i contatti e il catasto (2026-11-25: decisioni prese, scritto e provato sullo scratch)

> Spostata il 2026-11-30 in [brief-db-revisione-anagrafiche-storia](brief-db-revisione-anagrafiche-storia.md) §22, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 23. Giro 5-bis — il titolo IVA che chiede la partita IVA (2026-11-26: ⚠️ RITIRATO da Tid lo stesso giorno, §23.4)

> Spostata il 2026-11-30 in [brief-db-revisione-anagrafiche-storia](brief-db-revisione-anagrafiche-storia.md) §23, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 24. Giro 6 — T4, l'azienda del billing account (2026-11-26: decisioni prese, applicato, pgTAP verdi, committato; il passaggio al BE fatto, §26.1)

> Spostata il 2026-11-30 in [brief-db-revisione-anagrafiche-storia](brief-db-revisione-anagrafiche-storia.md) §24, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 25. T8 — ruoli d'impresa, conti, emittente (2026-11-26: analisi letta sul catalogo; 2026-11-27: tre giri, decisi, applicati, committati)

> Spostata il 2026-11-30 in [brief-db-revisione-anagrafiche-storia](brief-db-revisione-anagrafiche-storia.md) §25, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 26. Il ritorno del team BE/FE (2026-11-27)

> Spostata il 2026-11-30 in [brief-db-revisione-anagrafiche-storia](brief-db-revisione-anagrafiche-storia.md) §26, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 27. T12 — lo spegnimento e il ritiro dell'emittente (2026-11-29: analisi letta sul catalogo, decisioni per Tid)

> Spostata il 2026-12-01 in [brief-db-revisione-anagrafiche-storia](brief-db-revisione-anagrafiche-storia.md) §27, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 28. Q-BE-1 con D-T12-6, «il ruolo acceso», e la colonna «Ritirato dal» (2026-11-29: decise da Tid come proposte; scritto e provato sullo scratch, §28.5)

> Spostata il 2026-12-01 in [brief-db-revisione-anagrafiche-storia](brief-db-revisione-anagrafiche-storia.md) §28, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 29. Q-BE-4 — il requisito degli indirizzi della natura, gemello di quello del ruolo (2026-11-29: decise come proposte, scritto e provato sullo scratch, §29.4)

> Spostata il 2026-12-01 in [brief-db-revisione-anagrafiche-storia](brief-db-revisione-anagrafiche-storia.md) §29, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 30. Il giro BE/FE di §28.6 e §29.5 (2026-11-29: fatto e provato su `dev/backend-tid`, da committare)

> Spostata il 2026-12-01 in [brief-db-revisione-anagrafiche-storia](brief-db-revisione-anagrafiche-storia.md) §30, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 31. T13 — la gestione dei vettori e dei PSP (2026-11-29: D-T13-0 … -11 decise da Tid; il giro DB applicato, pgTAP verdi, doc rigenerata, §31.6; poi il team BE/FE, §31.7)

> Spostata il 2026-12-01 in [brief-db-revisione-anagrafiche-storia](brief-db-revisione-anagrafiche-storia.md) §31, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 32. Residui dei giri chiusi (raccolti il 2026-11-30; più quelli di T3 e dei collaudi, 2026-12-01)

Le sezioni §12-§16, §18-§31 e §33 sono in [brief-db-revisione-anagrafiche-storia](brief-db-revisione-anagrafiche-storia.md). Qui restano le voci che, in quelle
sezioni, erano ancora aperte allo spostamento (2026-11-30 e 2026-12-01), col rimando al paragrafo d'origine. Il 2026-12-01 (Tid) i residui che hanno un tema proprio sono andati al loro brief: la tabella dice dove.

| Da | Che cosa | A chi |
| --- | --- | --- |
| §18.4 | Le pagine delle tre ombre di `storico` (`storico/manual/indirizzi.md`, `indirizzi_dettaglio.md`, `stradario.md`) sono nel formato vecchio e dicono cose non vere sullo storico (per esempio «il trigger logga l'eccezione senza bloccare»: la solleva) | la revisione dello schema `storico`: ➡️ nel [registro dei residui](../../work-in-progress/registro-residui-aperti.md) (2026-12-04) |
| §20.6 | **S-T5-a**: `E_CREDENZIALE_ALTRA_PERSONA` confronta `id_fiscale_univoco_cf_piva` col codice fiscale (oggi in `anagrafiche.fn_applica_crea_operatore`, dove il corpo di `fn_crea_operatore_v2` è passato) | ➡️ spostata il 2026-12-01 in [brief-db-accessi-area-clienti](../../work-in-progress/brief-db-accessi-area-clienti.md) §5.7 |
| §22.7 | Il debito residuo dei contatti (l'unità che resta senza nessuno che la nomini; i due predefiniti nati insieme che urtano l'indice) | ➡️ spostato il 2026-12-01 in [brief-db-spegnimento-del-soggetto](brief-db-spegnimento-del-soggetto.md) §2 |
| §22.7 | Il contatto obbligatorio, `soggetti.default_contatto_id`, l'ultimo contatto cancellato, e la richiesta del BE di un codice parlante | ➡️ spostato il 2026-12-01 in [brief-db-spegnimento-del-soggetto](brief-db-spegnimento-del-soggetto.md) §2 |
| §24.8 | Le pagine fuori forma del giro 6 (§24.7) | ✅ T11, riscritte nella cornice il 2026-12-03 (§35.3) |
| §24.8 | I casi 4-7 di `test-fn-lookup-utilities-per-ba` dipendono dai dati della macchina | ✅ riscritto il 2026-12-01 sul mondo di `dbops.fn_pgtap_crea_mondo_cliente` (casi 3-7); verde sul runner (Tid) |
| §33.8 | `script.fn_codice_dominio` è `IMMUTABLE` e chiama una funzione `VOLATILE` che solleva: la volatilità è restata fuori da D-T3-7, che ha toccato solo `PARALLEL` | ⚠️ La nota era sbagliata: la funzione non chiama niente, ed era D-T3-7 a sbagliare. ✅ T11, `-04` (§35.1 punto 5) |
| §33.7, §33.8 | Da §12.3 restano senza pgTAP il lucchetto del cliente e `fn_guard_campi_ammessi` su `fn_crea_cliente` | ✅ 2026-12-01: il lucchetto in `test-clienti-fornitura-immutabile-v1` (nuovo); il guard era già provato dal caso 19 di `test-fn-crea-cliente-v1` (2026-10-18). Verde sul runner (Tid) |
| §33.8 | `DTEC` e `DISM` non li scrive nessun processo del database, e nessuno riporta un PDP in `ESE`: il guard di D-T3-3-bis presidia uno stato che si scrive a mano | parte dello sviluppo utility che porterà i processi della rete: nessun brief aperto lo copre, resta qui e va nell'archivio marcato così |
| §33.8 | `script.fn_subentro_cliente` e `fn_disdetta_cliente`: corretti dal periodo inclusivo, non toccati; il resto di S1 | [sviluppo-gestione-clienti-v2](../../work-in-progress/sviluppo-gestione-clienti-v2.md) §6 |
| §25.11 | Su dbdev 466 conti di prova stanno sulla filiale 6 «Banca Zero - Filiale Test pgTAP», con IBAN sintetici che non portano i codici della filiale: la filiale non potrà cambiare codici, né quei conti filiale | Tid: da togliere a mano, se vuole; ➡️ nel [registro dei residui](../../work-in-progress/registro-residui-aperti.md) (2026-12-04) |
| §27.8.3 | Il collaudo a video del ritiro dell'emittente (T12) | Tid; ➡️ nel [registro dei residui](../../work-in-progress/registro-residui-aperti.md) (2026-12-04) |
| §30.3 | Il collaudo a video del giro BE/FE di §30 (`f698949ec`) | Tid; ➡️ nel [registro dei residui](../../work-in-progress/registro-residui-aperti.md) (2026-12-04) |
| §31.9.2 | Il collaudo a video del giro BE/FE di T13 (`9b268af15`, PR #312) | Tid; ➡️ nel [registro dei residui](../../work-in-progress/registro-residui-aperti.md) (2026-12-04) |
| §29.4 | La baseline B-7 di Q-BE-4 (attesa: niente da allineare) | Tid, se vuole confermarla; ➡️ nel [registro dei residui](../../work-in-progress/registro-residui-aperti.md) (2026-12-04) |
| §33.7 (12) | R-BE-T3-1, il commento di `fn_update_cliente` che nomina `CLIENTE_UPDATE_ALLOWED` | ✅ fase 9, `20261203-16` (§36.6) |
| §36.6 (`-10`) | L'indice unico della sigla dell'emittente si chiama `"uq:codice"`, coi due punti: da rinominare in un giro di forma | ➡️ nel [registro dei residui](../../work-in-progress/registro-residui-aperti.md) (2026-12-04) |
| §36.6 (`-18`) | La riga `sync_auth_user_expired_daily` di `80_data/sql/dbops/processi.csv` dice «disattiva gli utenti Django la cui identita e scaduta» (il job riallinea nei due versi), e quella ritirata `sync_auth_user_active` porta il nome di un brief: il seed di `dbops`, fuori da `anagrafiche` | ➡️ nel [registro dei residui](../../work-in-progress/registro-residui-aperti.md) (2026-12-04) |
| §33.7 (12) | R-DB-T3-2, il tipo di garanzia in una tabella di codici | ➡️ spostata il 2026-12-01 in [brief-db-tipi-di-garanzia-del-cliente](brief-db-tipi-di-garanzia-del-cliente.md) |

## 33. T3 — il cliente e il PDP (2026-11-30: analisi letta sul catalogo di dbdev, decisioni per Tid)

> Spostata il 2026-12-01 in [brief-db-revisione-anagrafiche-storia](brief-db-revisione-anagrafiche-storia.md) §33, con la stessa numerazione e il testo com'era. I residui ancora aperti sono in §32.

## 34. T10 — i titoli IVA (⚠️ spostato il 2026-12-01 in un brief suo)

> Analisi, decisioni D-T10-1 … -8 e -3-bis (prese da Tid il 2026-12-01, tutte come proposte) e piano del giro stanno in
> [brief-db-titoli-iva-restituzione-plafond](brief-db-titoli-iva-restituzione-plafond.md), con la numerazione §1-§7 al
> posto di §34.1-§34.7. Tid lo ha deciso il 2026-12-01 («apri il brief nuovo e sposta il §34»), e la decisione revoca il
> «qui» del §17.1 per il solo T10. T10 completa P4, una decisione di modello, e ha un giro BE/FE suo: questa revisione non
> lo aspetta per chiudersi.

## 35. T11 — che cosa resta, riletto sul catalogo (2026-12-03)

Lettura della **struttura** (corpi, nomi dei trigger, seed degli errori) sul catalogo di dbdev, il 2026-12-03, per
sapere che cosa delle voci di T11 i giri successivi hanno già chiuso. Non è ancora l'analisi del giro: prima di
costruire si lancia `scripts/guide_coinvolte.py` sugli oggetti e si legge ciò che restituisce.

| Voce | Oggi | Resta a T11 |
| --- | --- | --- |
| S15, i `*_normalize` vuoti | `trgfn_istanze_utilities_normalize`, `trgfn_emittenti_fiscali_normalize`, `trgfn_resellers_normalize` sono ancora `RETURN NEW`, coi loro trigger `trg_<tabella>_normalize_ins_upd`. `trgfn_vettori_normalize` non c'è più (T13) | Tre funzioni e tre trigger da ritirare, con le pagine `manual/` |
| S21, i trigger senza fascia | Su `soggetti` e `dati_societari` i tre nomi citati non esistono più: hanno la fascia (`a05`, `def_`). Su `billing_account` resta `trg_billing_account_guard_normalize_ins_upd`; `audit_data_user` e `gen_tx_id` sono dell'automazione (`linee-guida-sql.md` §11.5), non si toccano | Un trigger da rinominare |
| S21, `%TYPE` | `trgfn_gestori_guard` e `trgfn_soggetti_valida_cf_piva_dispatch` sono a posto. `trgfn_risorse_umane_guard_ruolo` dichiara ancora `v_soggetto_id uuid` | Una funzione |
| S21, `CODICE_NON_MODIFICABILE` | La riga è ancora in `config.messaggi_errore`; nessun corpo di funzione la solleva. ⚠️ Riletta nell'analisi (§35.1): **è già ritirata** | Niente (§35.1) |
| §32, la volatilità | `script.fn_codice_dominio(text, text)` è `IMMUTABLE`, `PARALLEL UNSAFE`. ⚠️ Riletta nell'analisi (§35.1): `IMMUTABLE` è giusto, sbagliato è `PARALLEL UNSAFE` | L'etichetta di parallelismo (§35.1) |
| §32, le pagine del giro 6 | `script/manual/fn_check_user_can_create_ba.md`, `script/manual/fn_get_ba_emittente_sr_id.md`, `vendite/manual/famiglie_documento.md` esistono | Le tre pagine nella cornice |

**Coordinamento con [brief-db-padre-inesistente-prima-della-fk](../../work-in-progress/brief-db-padre-inesistente-prima-della-fk.md)**
(decise il 2026-12-03): **i due giri sono indipendenti**, nessuno dei due aspetta l'altro. Quel giro monta, dal
registro delle automazioni, un trigger in fase `a09` su ogni tabella con FK monocolonna. T11 non lo tocca (è un
trigger generato: `linee-guida-sql.md` §11.5), e quel giro non tocca i trigger di T11:

* i tre `*_normalize` sono `RETURN NEW`, non scrivono nessuna colonna: il loro ritiro non cambia niente per `a09`;
* `trg_billing_account_guard_normalize_ins_upd` non assegna nessuna colonna di `NEW`: legge `parent_account_id` e le
  date e rifiuta (corpo letto sul catalogo, 2026-12-03). È un guard di valore, quindi la sua fascia è `a10` o
  successiva, dopo `a09` in qualunque ordine partano i giri. Anche col nome di oggi scatta dopo `a09` (`guard` segue
  `a09` nell'ordine alfabetico).

Il giro di quel brief è già in costruzione in un'altra sessione (Tid, 2026-12-03). Ne seguono due cose pratiche per T11:
il range dei changeSet lo dà Tid, separato da quello dell'altro giro; e all'avvio di T11 la lettura dei trigger delle
tabelle toccate si rifà sul catalogo, perché i trigger `a09` potrebbero esserci già.

⚠️ La prima stesura di questo paragrafo (2026-12-03) diceva che la fascia dipendeva da quale giro partisse per primo,
e chiedeva a Tid di deciderlo: era sbagliata, scritta prima di leggere il corpo del trigger.

### 35.1 L'analisi del giro (2026-12-03, col via di Tid: «inizia, parti con 20261203-01»)

**Guide verificate** (`scripts/guide_coinvolte.py` sugli oggetti del giro). Lo script ne restituisce 21 e una nota di
dominio, ma quasi tutte nominano solo le tabelle (`billing_account`, `emittenti_fiscali`, `config.messaggi_errore`…),
che il giro non cambia. Quelle che nominano gli oggetti toccati:

* [generazione-cliente](../../../guide/generazione-cliente.md): **guida indietro** dopo il giro. Righe 39 e 471, il guard
  del padre col nome del trigger e la sua fase; riga 457, `trgfn_istanze_utilities_normalize` («Nessuna azione»), che
  si ritira. Si aggiorna nello stesso giro;
* [Messaggi-di-Errore-e-Generazione-Log](../../../guide/Messaggi-di-Errore-e-Generazione-Log.md) (riga 364,
  `fn_codice_dominio`): **coerente**, descrive che cosa fa, non come è marcata;
* le altre 19 guide e la nota `_emittente-del-billing-account`: **coerenti**, il giro non cambia niente di ciò che
  descrivono.

Orfani: `trgfn_emittenti_fiscali_normalize`, `trgfn_resellers_normalize` (si ritirano) e
`trgfn_risorse_umane_guard_ruolo` (un dettaglio interno del guard del ruolo, non un concetto del dominio).

**Le voci, una per una.**

1. **S15, i tre `*_normalize`.** Il corpo è `BEGIN RETURN NEW; END`, e nessun'altra funzione li nomina (`prosrc`,
   2026-12-03): il presidio dei riferimenti morti non vede niente da ritirare con loro. Nessun pgTAP e nessun
   changeSet di `80_data` o `90_end` li richiede. Nessuna garanzia ritirata: il corpo non cambiava la riga. La forma è
   quella del ritiro di `trgfn_vettori_normalize` (`20261128-53`, D-T13-7): trigger e funzione insieme, coi nomi
   storici dei trigger (`trg_emittenti_fiscali_ins_upd_norm`, `trg_resellers_ins_upd_norm`,
   `trg_istanze_utilities_ins_upd_clean_fields`, rinominati da `20251119-01`) tolti con `IF EXISTS`
   (linee-guida-trigger, «Un trigger si rimonta per funzione, non per nome»).
2. **S21, il trigger del padre del billing account.** La fase si sceglie da chi scrive le colonne che il guard
   legge. Il corpo legge `NEW.tx_id` (lo passa a `fn_raise_primo_motivo_se_presente`, §2.3-bis) e `NEW.codice` (nei
   payload). Li scrivono `trg_billing_account_gen_tx_id_ins_upd` (generato) e `…_a10_gen_codice_…`,
   `…_a15_codice_maiuscolo_…`. Oggi, senza fase, il guard ordina dopo tutti e tre. **Una fase `a10` lo farebbe
   girare prima di `gen_tx_id`**, e il rifiuto del padre partirebbe col `tx_id` vuoto: la fase che lascia il
   comportamento identico è **`z10`**, prima degli `AFTER` `z90`/`z95`. Il trigger nasce `BEFORE INSERT OR UPDATE`
   senza `OF`, come oggi; si tolgono con `IF EXISTS` il nome di oggi e quello storico
   (`trg_billing_account_ins_upd_guard_normalize`). Il nome della funzione: D-T11-2.
3. **S21, `%TYPE` in `trgfn_risorse_umane_guard_ruolo`.** `v_soggetto_id uuid` riceve
   `anagrafiche.soggetti_ruoli.soggetto_id`: si ancora a quella colonna. Il commento in testa al corpo dice
   «Ogni volta che inserisco/aggiorno in fornitori», ricopiato dal guard dei fornitori: con il `CREATE OR REPLACE` si
   riscrive al presente, che è lavoro della fase 9 fatto nello stesso giro.
4. **S21, `CODICE_NON_MODIFICABILE`: chiusa, non c'è niente da fare.** In `config.codici_errore` ha
   `obsoleto_dal = 2026-08-05` (sostituito da `E_CODICE_NON_MODIFICABILE`), e la riga di `config.messaggi_errore`
   resta come per **tutti** i codici ritirati (136 su 136, 2026-12-03, struttura del seed): serve a leggere i log
   vecchi. La segnalazione del 2026-11-22 l'aveva letta come un residuo; è il modello.
5. **La volatilità di `script.fn_codice_dominio`: la nota del §32 era sbagliata.** Il corpo è un `CASE` su due
   parametri, non chiama nessuna funzione e non solleva: `IMMUTABLE` è giusto. È nata `IMMUTABLE PARALLEL SAFE`
   (`20261112-25`). Il `PARALLEL UNSAFE` le è arrivato da `20261129-28` (D-T3-7, Tid 2026-11-30, «(a), tutte e
   sei»), che l'ha messa fra le sei funzioni che chiamano i rubinetti dell'errore: **era un falso positivo**. Il
   corpo nomina `fn_log_and_raise_error` solo in un commento, e il censimento e il presidio
   `script/test-parallel-safe-non-solleva-v1` cercano il nome nel testo del corpo, commenti compresi. Riletto oggi
   togliendo i commenti, delle sei solo questa non chiama nessun rubinetto. Le altre funzioni del catalogo che li
   nominano solo nei commenti sono già `UNSAFE` per conto loro, e non c'è niente da correggere. La correzione: D-T11-1.
6. **Le tre pagine del giro 6** (`script/manual/fn_check_user_can_create_ba.md`,
   `script/manual/fn_get_ba_emittente_sr_id.md`, `vendite/manual/famiglie_documento.md`): nella cornice di
   `standard-guide.md`, senza changeSet.

**Un fatto per il giro dei metadati e per l'altro brief.** Il ramo `IF NOT FOUND` del guard del padre solleva
`E_PARENT_NON_RAGGIUNGIBILE` con la nota «parent inesistente oppure fuori dal perimetro RLS». Col trigger `a09` di
[brief-db-padre-inesistente-prima-della-fk](../../work-in-progress/brief-db-padre-inesistente-prima-della-fk.md) un padre inesistente si
ferma prima, con `E_PADRE_INESISTENTE`. Quel ramo resta per il padre fuori perimetro, e la nota del corpo e del
codice d'errore va riletta a quel giro chiuso. T11 non la cambia.
✅ Preso dalla `/verifica-db` di quel giro (2026-12-03, §5.8 dell'altro brief): la nota del codice e la scheda
`manual` del guard sono riscritte, e il test 6 di `test-billing-account-guard-cf-confrontabile-v1`, rosso con la `a09`,
asserisce ora `E_PADRE_INESISTENTE`. Resta il campo `detail` nel corpo del guard («parent inesistente oppure fuori
dal perimetro RLS»), che vuole un changeSet: è materia del giro dei metadati (fase 9).

### 35.2 Le decisioni del giro

* ⚠️ *D-T11-2 della prima stesura (il ritiro di `CODICE_NON_MODIFICABILE`) è caduta: §35.1 punto 4.*
* **D-T11-1 — `script.fn_codice_dominio` torna `PARALLEL SAFE`**, e il presidio cerca i rubinetti nel corpo **senza
  i commenti**. Corregge D-T3-7 per una funzione sola, su un fatto: la lista delle sei era sbagliata, e la decisione
  sulle altre cinque resta. Proposta: **sì**, nello stesso changeSet l'`ALTER FUNCTION … PARALLEL SAFE`, e il pgTAP
  riscritto con la ragione in testa. La sola etichetta senza il presidio corretto farebbe rosso il test.
  ✅ **Decisa da Tid il 2026-12-03: sì.**
* **D-T11-2 — il nome della funzione del guard del padre.** (a) Si rinomina solo il trigger:
  `trg_billing_account_z10_guard_normalize_ins_upd`, stessa descrizione della funzione come vuole la convenzione;
  «normalize» resta nel nome, e non è vero (la sezione «NORMALIZE» del corpo è vuota). (b) Si rinominano trigger e
  funzione, `…_z10_guard_padre_ins_upd` e `trgfn_billing_account_guard_padre`, con i commenti del corpo al presente.
  Costo di (b): un pgTAP che nomina la funzione come letterale (`dbops/test-punti-canale-campo-v1`), le note di
  quattro codici in `codici_errore.csv`, le intestazioni di cinque pgTAP, la guida e la scheda `manual/`.
  Proposta: **(a)**. S21 chiedeva la fase, e (b) è un rinomino che si porta dietro tredici file per una parola.
  ✅ **Decisa da Tid il 2026-12-03: (a), solo il trigger.**

### 35.3 Il piano del giro (range `20261203-01 …`, Tid 2026-12-03)

* [x] `-01` ritiro dei tre `*_normalize`, trigger e funzioni, coi nomi storici dei trigger (2026-12-03)
* [x] `-02` il trigger del padre del billing account in `z10`, col nome storico (D-T11-2 a) (2026-12-03)
* [x] `-03` `trgfn_risorse_umane_guard_ruolo` con `%TYPE`, commento del corpo e COMMENT al presente (2026-12-03)
* [x] `-04` `script.fn_codice_dominio` `PARALLEL SAFE`; `script/test-parallel-safe-non-solleva-v1` cerca i rubinetti
  senza i commenti (D-T11-1) (2026-12-03)
* [x] La documentazione (2026-12-03):
  * cancellate le schede `manual/` dei tre ritiri, come per i vettori;
  * le schede di `billing_account`, `istanze_utilities`, `resellers` e del guard del padre, senza le voci chiuse;
  * la scheda del guard della risorsa umana: anche la voce «il ruolo che cambia tipo» era chiusa, dal lucchetto di
    `soggetti_ruoli` (`E_SOGGETTO_RUOLO_TIPO_IMMUTABILE`, giro T5);
  * la guida `generazione-cliente` e la doc BE `api_emittenti_fiscali` (la riga della normalizzazione);
  * le tre pagine del giro 6 riscritte nella cornice. `famiglie_documento` era ferma al modello di agosto: la tabella
    dei documenti non sta più sulla famiglia ma sulla sorgente (dal 2026-10-20), e le famiglie sono sei. Riscritta al
    presente dal catalogo, la storia nelle note di migrazione;
  * l'intestazione di `test-billing-account-guard-parent` col nome nuovo del trigger.

  Le sei verifiche di `standard-guide` passano su ogni pagina toccata.
* [x] Prova sullo scratch, `-01 … -04` insieme (2026-12-03): estratto eseguito e catalogo identico dopo il
  `ROLLBACK`. Pari prima e dopo:
  * `test-parallel-safe-non-solleva-v1` (1/1), `test-billing-account-guard-parent` (7/7),
    `test-billing-account-albero-un-livello-v1` (6/6), `test-rubinetto-primo-motivo-v1` (7/7);
  * `test-punti-canale-campo-v1` (18/18), `test-risorse-umane` (8/8), `test-fn-crea-risorsa-umana` (9/9),
    `test-emittenti-fiscali` (15/15), `test-istanza-nasce-col-ba-v1` (13/13);
  * `test-billing-account-guard-cf-confrontabile-v1` 6/7 prima e dopo: il caso 5 è rosso da owner per costruzione,
    perché salta la RLS, e il test lo dichiara («verde come app»).

  Pre-commit verde sui 16 file del giro.
* [x] Tid: apply di `20261203-01 … -04`, i pgTAP verdi sul runner, la doc auto-generata rigenerata (2026-12-03).
  Riletto su dbdev lo stesso giorno: i quattro id in `databasechangelog`, `script.fn_codice_dominio` `PARALLEL SAFE`,
  `trg_billing_account_z10_guard_normalize_ins_upd` montato, le tre `*_normalize` assenti; la doc di `dbzero` non
  nomina più le tre schede ritirate
* [x] Commit: `bffb41617` «DB: anagrafiche, T11 la forma della revisione», in `Tito-dev` con la PR #340 (2026-12-03)

## 36. Fase 9 — il giro dei metadati: che cosa resta (2026-12-03, letto sulla doc auto-generata)

Lettura fatta dalla sessione sul server backend (`dev/backend-tid`), senza accesso al catalogo, sulla doc auto-generata
rigenerata il 2026-12-03 dopo T11. La doc porta i COMMENT di tabelle, viste e funzioni (e il corpo delle funzioni), ma
**non** quelli di colonna, trigger, vincolo e policy: quelli si leggono sul catalogo all'avvio del giro, su `dev/db-tid`.
I numeri sono di oggetti, non di dati, e valgono a questa data.

**Guide verificate** (`scripts/guide_coinvolte.py` sugli oggetti di cui il giro riscrive il corpo: `fn_update_cliente`,
`trgfn_billing_account_guard_normalize`, i guard di ruolo, `trgfn_soggetti_titoli_iva_guard_tipo_soggetto`,
`fn_sync_auth_user_is_active`, `trgfn_identita_digitali_guard_coerenza`, `fn_applica_crea_operatore`):
`generazione-cliente`, `risorse-umane-e-accessi`, `architettura-multi-face-auth`, `gestione-conti-bancari` e le note
`_sincronizzazione-accesso`, `_titolo-iva-per-natura`. Tutte **coerenti**: il giro cambia testi di COMMENT e commenti nei
corpi, non il comportamento, e nessuna guida riporta uno dei fatti stantii qui sotto (cercati per testo). Orfani:
`fn_applica_crea_operatore` e `trgfn_gestori_guard_ruolo_gestore`, dettagli interni, non concetti del dominio.

### 36.1 Le voci di §8 e §8.1, una per una

Chiuse dai giri di codice, senza lavoro qui (lette sulla doc): M9 per `fn_guard_ba_gestore_globale_storia` (la funzione
non esiste più) e per `trgfn_efba_guard_albero_emittente` («TRE movimenti» non c'è più); M9-bis; M12 (le due funzioni
ritirate da T11); M13; M15 per `trgfn_soggetti_titoli_iva_movimenti_accumulatore`; M16 per
`trgfn_soggetti_guard_sesso_policy`; M19; M27; M29 per `fn_sync_auth_user_expired`.

Restano:

| Voce | Dove | Che cosa | Sede |
| --- | --- | --- | --- |
| M9 | `fn_guard_albero_ba_emittente` | «STORIA (fatture o commesse)», più cronaca e nomi di brief | COMMENT |
| M10 | `fn_crea_cliente` | «una utility che richiede il PDP, senza PDP, la rifiuta `trgfn_clienti_sync_pdp`»: da rileggere sul corpo chi la rifiuta; in più «Madre (2026-10-18)», «2b-2», il brief | COMMENT |
| M14, M14-bis | `trgfn_bank_guard_ruolo_bank_branches` | Il COMMENT nomina `anagrafiche.bank` | COMMENT |
| M14-bis | i sei guard di ruolo (bank, gestori, emittenti, fornitori, reseller, vettori) | «Sostituisco `NEW.soggetto_ruolo_id` con l'ID vero (nuovo o esistente)»: il guard verifica soltanto | corpo |
| M22 | `trgfn_soggetti_titoli_iva_guard_tipo_soggetto` | Il corpo nomina come vivo `trgfn_soggetti_guard_titoli_iva_ammessi` | corpo |
| M31 | `trgfn_identita_digitali_guard_coerenza`, `fn_sync_auth_user_is_active`, `fn_applica_crea_operatore` | I commenti nei corpi raccontano il ritiro di `DISABILITATO` con «rev 2026-10-02, R-DB-1»; il fatto resta, la cronaca no | corpo |
| R-BE-T3-1 | `fn_update_cliente` | Il commento sopra `c_ammesse` nomina `CLIENTE_UPDATE_ALLOWED`, ritirata dal BE | corpo |
| §35.1 | `trgfn_billing_account_guard_normalize` | Il `detail` «parent inesistente oppure fuori dal perimetro RLS di chi scrive»: col trigger `a09` il padre inesistente si ferma prima. ⚠️ È testo di un payload d'errore, non un commento: cambia ciò che il log riceve | corpo |
| M1, M2, M4-M8, M20, M21, M24-M26, M28 | colonne e tabelle (§8, §8.1) | Da rileggere sul catalogo: la doc non porta i COMMENT di colonna, e quelli di tabella citati non hanno più marcatori (M3-M8 da riverificare nel testo) | COMMENT |
| M29 | `maintenance.proc_sync_auth_user_expired_job`, il `jobdesc` del job | Da rileggere sul catalogo | COMMENT; `jobdesc` |
| M30 | `fn_crea_operatore_v2` | La funzione non c'è più col nome (è `fn_crea_operatore`, con `fn_applica_crea_operatore`): da rileggere sul catalogo | COMMENT, corpo |
| M32 | `config.codici_errore` | La nota di `E_PROFILO_ULTIMO_SUPER_ADMIN`; la `causa` vuota di `E_RISORSA_UMANA_SOGGETTO_MISMATCH` | seed (CSV) |

### 36.2 Il debito di §5d, oltre le voci M

Cercati nei COMMENT della doc i marcatori di §5d (nome di brief, `rev`, id di changeSet, data, «§», «Tid», sigle di
decisione). Il conteggio è largo: qualche riga può essere un falso positivo («giro» in `fn_get_emittente_fiscale_id`), e
si rilegge una per una al giro.

* **Funzioni con marcatori: 50.** `fn_annulla_movimento_titolo_iva`, `fn_build_indirizzo_normalizzato`,
  `fn_check_ba_coppia_emittente_omogenea`, `fn_check_titolo_iva_ambito`, `fn_consuma_plafond_titolo_iva_righe`,
  `fn_crea_auth_user`, `fn_crea_cliente`, `fn_crea_emittente_fiscale`, `fn_crea_veste_portale`,
  `fn_forma_giuridica_ammessa`, `fn_get_emittente_fiscale_id`, `fn_get_or_create_indirizzo_dettaglio`,
  `fn_guard_albero_ba_emittente`, `fn_guard_ba_cambio_emittente`, `fn_guard_cliente_chiave_unica`,
  `fn_guard_clienti_chiave_unica_di`, `fn_guard_indirizzi_obbligatori_ruolo`, `fn_guard_indirizzi_obbligatori_soggetto`,
  `fn_indirizzi_con_obbligatori`, `fn_istanza_di_altro_soggetto`, `fn_plafond_restituibile`,
  `fn_provisiona_dati_di_sviluppo`, `fn_restituisci_plafond_nota_credito`, `fn_ruolo_di_altro_soggetto`,
  `fn_scrivi_dati_societari_alla_nascita`, `fn_sync_auth_user_is_active`, `fn_titolo_iva_ammesso`,
  `fn_titolo_iva_vigente`, `fn_titolo_iva_vigente_su_natura_esiste`, `trgfn_billing_account_guard_albero_emittente`,
  `trgfn_billing_account_guard_istanza_emittente`, `trgfn_billing_account_guard_soggetto_coerenza_istanza`,
  `trgfn_categorie_clienti_listini_guard_listino`, `trgfn_clienti_guard_chiave_unica`,
  `trgfn_clienti_sync_utility_from_ba`, `trgfn_contatti_guard_contesto_soggetto`, `trgfn_dati_societari_guard_canale_fe`,
  `trgfn_emittenti_fiscali_guard_regime_conferma`, `trgfn_guard_istanza_del_ruolo`,
  `trgfn_identita_digitali_guard_natura_credenziale`, `trgfn_indirizzi_base_normalize`,
  `trgfn_indirizzi_guard_forma_libera`, `trgfn_istanze_utilities_guard_clienti_chiave`,
  `trgfn_istanze_utilities_require_utility_dichiarata`, `trgfn_soggetti_guard_dati_societari_required`,
  `trgfn_soggetti_guard_sesso_policy`, `trgfn_soggetti_titoli_iva_ambiti_guard`,
  `trgfn_soggetti_titoli_iva_guard_tipo_soggetto`, `trgfn_soggetti_titoli_iva_movimenti_guard_documento`,
  `trgfn_stiva_movimenti_guard_annullo`.
* **Tabelle:** `soggetti_titoli_iva`, `soggetti_titoli_iva_ambiti`. **Viste:** `vw_accessi_sistema`,
  `vw_dati_societari`, `vw_stiva_movimenti_dettaglio`.
* **Senza COMMENT:** le sei `trgfn_*_gen_codice` (billing account, fornitori, istanze, PSP, soggetti, vettori); la
  tabella `risorse_umane`; sei viste: `vw_indirizzi_dettaglio`, le quattro `vw_indirizzi_resolved_*`,
  `vw_risorse_umane_dettaglio`.
* **Da leggere sul catalogo:** colonne, trigger, vincoli e policy dello schema (la doc non li porta).

Fasi tardive: sette changeSet di `80_data` e `90_end` scrivono un `COMMENT ON` su oggetti di `anagrafiche`
(`20261001-17`, `20261201-08`, `20261011-03`, `20261125-45`, `20261125-46`, `20261127-47`, `20261129-14`). Una
riscrittura di quegli oggetti va in un changeSet di fase pari o successiva (§5d, «Un COMMENT scritto in una fase tardiva
vince»).

### 36.3 Le decisioni del giro (per Tid)

* **D-MD-1 — `anagrafiche` entra nel presidio `dbops/test-comment-al-presente-v1`.** §5d: uno schema entra nella lista
  quando la sua famiglia è riscritta, e questo giro è la riscrittura della famiglia. Il giro allora non si chiude sulle
  sole voci M: si chiude quando **nessun** COMMENT dello schema (tabelle, colonne, viste, funzioni, trigger, vincoli,
  policy) porta le quattro marche del presidio. Proposta: **sì**. Senza, il giro corregge una lista e il debito nuovo
  rientra senza che nessun test lo veda.
* **D-MD-2 — Gli oggetti senza COMMENT** (sei funzioni, una tabella, sei viste, più le colonne che il catalogo darà):
  si scrivono in questo giro? Proposta: **sì per funzioni, tabelle e viste**; per le colonne, quelle delle tabelle già
  riaperte dal giro (le voci M e le tabelle coi marcatori), non le 166 tutte insieme (§5d: «per famiglia, non con una
  riscrittura di massa»).
* **D-MD-3 — I commenti nei corpi** (M14-bis, M22, M31, R-BE-T3-1) vogliono un `CREATE OR REPLACE` per ciascuna delle
  dieci funzioni, col corpo preso dal catalogo e cambiato solo nei commenti. Proposta: **sì, in questo giro**: nessun
  altro giro le riapre.
* **D-MD-4 — Il `detail` del guard del padre del billing account** (§35.1): non è un commento, è il testo che arriva nel
  log col rifiuto. Proposta: **«padre fuori dal perimetro RLS di chi scrive»**, nello stesso changeSet del corpo; il
  pgTAP del guard e quello di `cf-confrontabile` si rileggono per un'asserzione sul testo.

**Decise da Tid il 2026-12-03, tutte e quattro come proposte**: D-MD-1 sì (i 95 COMMENT con le marche, §36.5, e
`anagrafiche` nel presidio); D-MD-2 funzioni, tabella e viste senza COMMENT, e le colonne delle sole tabelle che il
giro riapre; D-MD-3 sì, i dieci corpi in questo giro; D-MD-4 il `detail` diventa «padre fuori dal perimetro RLS di chi
scrive».

### 36.4 Come riparte

Il giro si fa su `dev/db-tid`, dal server DB: serve il catalogo per colonne, trigger, vincoli e policy, e per i corpi
(`pg_get_functiondef`) se un changeSet successivo alla rigenerazione ha toccato l'oggetto. Il range dei changeSet lo dà
Tid. Ordine proposto: (1) la lettura del catalogo che completa §36.1-§36.2; (2) i changeSet dei COMMENT per area (C, A,
B, D, E, come il giro 0), poi quelli dei corpi, poi il CSV di M32; (3) `anagrafiche` nella lista del presidio, che
deve passare sul catalogo provato; (4) le schede `manual/` che riportano gli stessi fatti, cercate per nome.

### 36.5 La lettura sul catalogo (2026-12-03, sessione DB su `dev/db-tid`, dbdev)

Il via di Tid: «inizia, parti con primo disponibile», range `20261203-07 …` (2026-12-03). La lettura completa
§36.1-§36.2 su ciò che la doc non porta. I numeri sono di oggetti del catalogo di dbdev, a questa data.

**Le quattro marche del presidio** (`dbops/test-comment-al-presente-v1`: brief, `rev`, id di changeSet, hash) sui
COMMENT di `anagrafiche`, con lo schema di trigger e policy preso dalla tabella come fa il presidio:

| Tipo | COMMENT | Con le marche |
| --- | --- | --- |
| funzioni | 232 | 41 |
| colonne di tabella | 366 | 17 |
| vincoli | 50 | 15 |
| policy | 12 | 8 |
| trigger | 81 | 8 |
| viste | 15 | 3 |
| tabelle | 33 | 2 |
| indici | 8 | 1 |
| tipi, colonne di vista | 8 | 0 |

Sono 95 oggetti: il lavoro che D-MD-1 chiede perché il presidio passi. Le 41 funzioni sono un sottoinsieme delle 50 di
§36.2 (là c'erano anche date e «§», che il presidio non conta). Le date, i «§» e «Tid» senza le quattro marche si
leggono a mano, oggetto per oggetto, al changeSet della sua area.

Fuori dalle funzioni, gli oggetti con le marche:

* **colonne:** `billing_account.canale_origine` (id di changeSet), le quattro `validita` (`billing_account`,
  `categorie_clienti_listini`, `resellers_billing_account`, `risorse_umane`: «rev 2026-05-14»),
  `categorie_clienti.codice_interno`, `dati_societari.codice_sdi`, `.destinatario_fe`, `.forma_giuridica_id`,
  `.pec_fatturazione`, `emittenti_fiscali.regime_fiscale_confermato_il`, `.regime_fiscale_rf`,
  `identita_digitali.tecnica`, `soggetti.cliente_pa`, `.sesso`, `.split_payment`,
  `soggetti_titoli_iva_movimenti.annulla_movimento_id`;
* **vincoli:** `chk_dati_societari_rea_coppia`, `chk_emittenti_fiscali_codice_forma`,
  `chk_emittenti_fiscali_utilities_soglie_coppia`, `chk_identita_digitali_ruolo_non_ritirato`,
  `chk_indirizzi_dettaglio_civico_positivo`, `chk_indirizzi_dettaglio_dettaglio_leggibile`,
  `chk_indirizzi_free_requirements`, `chk_indirizzi_soggetti_free_requirements`, `fk_clienti_ba_cliente`,
  `fk_emittenti_fiscali_billing_account_emittente`, `fk_idp_billing_account_coppia`, `uq_billing_account_id_cliente`,
  `uq_billing_account_id_coppia`, `uq_clienti_billing_account`, `uq_gestori_soggetto_ruolo`;
* **policy:** `rls_categorie_clienti_listini_ef_whitelist`, `rls_clienti_ef_whitelist`, `rls_clienti_self_ownership`,
  `rls_clienti_shop`, `rls_istanze_dati_precontrattuali_ef_whitelist`, e le tre `rls_soggetti_titoli_iva*_ef_whitelist`;
* **trigger:** `trg_billing_account_a20_guard_soggetto_coerenza_istanza_ins_upd`,
  `trg_billing_account_z95_guard_istanza_emittente_ins`, `trg_clienti_a10_guard_stato_date_ins_upd`,
  `trg_clienti_z90_guard_chiave_unica_ins_upd`, `trg_emittenti_fiscali_a05_guard_codice_forma_ins_upd`,
  `trg_emittenti_fiscali_ba_z90_guard_clienti_chiave_ins_upd_dlt`,
  `trg_emittenti_fiscali_ba_z95_guard_istanza_ef_ins_upd_dlt`, `trg_istanze_utilities_z90_guard_clienti_chiave_upd`;
* **tabelle, viste, indici:** `soggetti_titoli_iva`, `soggetti_titoli_iva_ambiti`; `vw_accessi_sistema`,
  `vw_dati_societari`, `vw_stiva_movimenti_dettaglio`; `uq_indirizzi_dettaglio_norm_v2`.

**Senza COMMENT:** le sei `trgfn_*_gen_codice`, la tabella `risorse_umane` e le sei viste di §36.2 (confermate);
155 colonne di tabella su 521; 330 trigger su 411.

**Le voci M di colonna e di tabella**, lette sul catalogo:

| Voce | Esito |
| --- | --- |
| M1 | Resta: `clienti.data_chiusura` «inclusiva», `clienti.periodo` «`data_chiusura+1`». ⚠️ Corretto al giro (2026-12-03): sul corpo di `trgfn_clienti_set_periodo` la chiusura è compresa (`[]`), quindi i due COMMENT dicono il vero; `periodo` si riscrive per dire chi lo scrive e quando è NULL (`-07`) |
| M2 | Resta: `clienti.pdp_id` «→ `config.pdp.id`» |
| M3 | Resta: la tabella `billing_account` «Storico dei codici cliente definitivi per utility» |
| M4 | Resta: la tabella `identita_digitali` («una sola attiva») e `auth_user_id` («mapping 1:1») |
| M5 | ✅ Chiusa: il COMMENT di `emittenti_fiscali` è stato riscritto |
| M6 | Resta per `resellers` («Ruolo RES»); ✅ chiusa per `vettori` |
| M7 | Resta: `soggetti_titoli_iva_ambiti` porta anche il nome di un brief, si riscrive intero |
| M8 | Il COMMENT della tabella `pdp` è riscritto; resta il nome del vincolo `pdp_extra_info_not_null`. Rinominarlo è DDL, non metadato: con D-MD |
| M20 | Resta: «FK → `anagrafiche.soggetti_ruoli.id`» |
| M21 | Il COMMENT è riscritto nel merito; porta «rev 2026-10-10» e il nome di un brief: si riscrive col presidio. ⚠️ Falso allarme anche nel merito (2026-12-03): `script.fn_cliente_dal_billing_account` scrive anche il ruolo che manca, nessun guard prima lo rifiuta NULL |
| M24 | Resta: «SECURITY INVOKER: i tipi presenti sono quelli che chi chiama vede» |
| M25 | ✅ Chiusa: `contatti.default_context` e `is_default` sono riscritti |
| M26 | ✅ Chiusa: `vettori.soggetto_ruolo_id` e `fornitori.rating` sono riscritti |
| M28 | Il fatto ora è vero: `trgfn_identita_digitali_guard_coerenza` e `config.trgfn_profili_accesso_bindings_guard_coerenza` lo fermano (`E_SUPER_ADMIN_SU_VESTE_TECNICA`). Il COMMENT resta da riscrivere: porta il nome di un brief e non nomina i guard |
| M29 | Resta: il COMMENT di `maintenance.proc_sync_auth_user_expired_job` («disattiva», più una cronaca) e il `jobdesc` («Disattiva … una volta per giorno aziendale»). Fuori schema, come M18 |
| M30 | ✅ Chiusa: `fn_crea_operatore_v2` non c'è più; il COMMENT di `fn_crea_operatore` non porta marche |
| M32 | Resta: la `note` di `E_PROFILO_ULTIMO_SUPER_ADMIN` dà una sede sola, mentre sul catalogo ci sono cinque guard dell'ultimo SUPER_ADMIN, e porta «post-cutover»; `E_RISORSA_UMANA_SOGGETTO_MISMATCH` ha `note` vuota (la colonna `causa` di §8.1 è `note`). Lo solleva solo `trgfn_risorse_umane_guard_ruolo` |

Fasi tardive: i sette changeSet di §36.2 restano il vincolo sull'ordine. Ogni changeSet del giro che riscrive un
oggetto toccato da uno di loro va in una fase pari o successiva.

### 36.6 Il piano del giro (range `20261203-07 … -18`, Tid 2026-12-03)

Range occupato per intero il 2026-12-03 con un file scheletro per numero (`databaseChangeLog: []`); `-19` e `-20`
restano liberi, l'altra sessione DB parte da `-21` (Tid). Lo scheletro avanzato a giro chiuso si toglie.

* [x] `-07` area C: 101 COMMENT, scritti e provati sullo scratch (2026-12-03). Le marche di funzioni, trigger, vincoli,
  policy e colonne dell'area; M2, M3, M9, M10, M20; le colonne senza COMMENT delle otto tabelle e le due
  `trgfn_*_gen_codice`. Trovati al giro, falsi senza marche: le policy `rls_clienti_self_ownership`, `rls_clienti_shop`
  e `rls_categorie_clienti_listini_ef_whitelist` nominavano funzioni che le espressioni non usano
  (`fn_scope_ba_ownership`, `fn_scope_shop_via_ba`, `fn_scope_ef_whitelist_via_listino`);
  `categorie_clienti_listini.emittente_soggetto_ruolo_id` dava la FK verso `soggetti_ruoli`, gemella di M20;
  il COMMENT di `fk_emittenti_fiscali_billing_account_emittente` era cronaca: resta il fatto (l'automazione ne genera
  `trg_emittenti_fiscali_a10_emittenti_fiscali_billing_acco_b98811`, che ferma lo spegnimento dell'azienda con
  collegamenti; ⚠️ un primo controllo per nome di trigger non lo trovava, il nome è troncato: si cerca negli argomenti).
  «STADIO 0/1/2» resta: è il vocabolario della guida `gestione-listini`, non una sigla di cantiere. Guide
  (`guide_coinvolte.py` sul file: `generazione-cliente`, `gestione-delle-istanze-utility`, `emittenti-fiscali` e le
  altre): coerenti, il giro non cambia comportamento; nessuna guida né scheda `manual/` riporta i fatti corretti
  (cercati per testo). Ogni nome citato nei testi esiste sul catalogo (124 nomi)
* [x] `-08` area A: 95 COMMENT, scritti e provati sullo scratch (2026-12-03). Le marche e, oltre il presidio, le sigle
  di decisione e di cantiere (D10, P4, B-6, D-T10-2 …) che §5d esclude lo stesso; M7 (un titolo con righe di ambito
  non si spegne: lo ferma il trigger delle figlie, come uno con movimenti); M15-bis per
  `fn_consuma_plafond_titolo_iva_righe` (usa l'imponibile dichiarato, dopo aver preteso che sia `imponibile_riga`:
  `E_TITOLO_IVA_CONSUMO_NON_INVOCABILE`); per `trgfn_soggetti_titoli_iva_guard_coerenza` M15-bis è chiusa (il COMMENT
  non dice più «il nome sceglie l'ordine»); le colonne senza COMMENT delle sei tabelle (17 su `soggetti`). Fuori:
  `dati_societari.forma_giuridica_id` (va nel `-12`, fase tardiva). Il controllo dei nomi trova un solo assente,
  `vendite.contratto`, che è il codice di un oggetto di permesso e non un oggetto del database
* [x] `-09` area B: 85 COMMENT, scritti e provati sullo scratch (2026-12-03). Le marche e le sigle (D-T7a-1, B-5 …);
  M17 e M17-bis (i lettori e i chiamanti, cercati in `prosrc` **e** in `pg_depend`: le funzioni `BEGIN ATOMIC` hanno
  `prosrc` vuoto); M24 (`indirizzi_soggetti` non ha RLS); il terzo motivo di `fn_crea_indirizzo_ruolo` (la natura);
  `fn_crea_operatore_v2` in `fn_crea_indirizzi_operatore` (è `fn_applica_crea_operatore`); `storicizza`, che le
  tabelle degli indirizzi non hanno più; le cinque viste degli indirizzi e le colonne delle sei tabelle. Trovati al
  giro:
  * ⚠️ **Correzione del §4.3**: `indirizzi_dettaglio.indirizzo_normalizzato` **è** una colonna generata
    (`attgenerated = s`), la pagina di `vw_indirizzi_dettaglio` diceva il vero. `trgfn_indirizzi_dettaglio_normalize` le
    assegna un valore che PostgreSQL ignora. La guida `gestione-degli-indirizzi` diceva «la calcola il trigger»
    (guida indietro, corretta nello stesso giro, righe della normalizzazione).
  * ⚠️ **Segnalazione nuova, un comportamento** (via di Tid il 2026-12-03: giro a parte, §37): le due formule di `indirizzo_normalizzato` non coincidono.
    `fn_build_indirizzo_normalizzato` scrive il piano `, Piano 14`, l'espressione della colonna generata `, P14`, e
    sulla riga vale la seconda. `script.fn_check_indirizzo_duplicato` cerca con `LIKE` la stringa di `fn_build`
    dentro quella salvata, quindi **un indirizzo col piano non trova mai il suo doppione**. Provato in sola lettura su
    dbdev il 2026-12-03: la riga 19242 (`…, Scala B, P14, Int.7`) passata con i suoi valori non torna; la riga 53967,
    senza piano, torna con `exact_match` vero. Il COMMENT di `fn_build` lo dice com'è; il giro dei metadati non cambia
    comportamento. Proposta: una formula sola (l'espressione della colonna legge la stessa regola, o `fn_build` si
    allinea), e il corpo del normalize smette di assegnare la colonna generata. È un giro di codice, col suo pgTAP
    rosso prima.
  * `trgfn_indirizzi_sync_geoloc`, che il §4.3 dava fra le pagine che reggono, non esiste più; nessun oggetto del
    database calcola `civic_geoloc`, `street_geoloc` o `geoloc` (il normalize porta `geoloc` a NULL col dettaglio).
  Guide (`guide_coinvolte.py` sul file): `gestione-degli-indirizzi` indietro sulla colonna generata, corretta;
  `riclassificazione-vie`, `gestione-dei-contatti`, `catasto-delle-istanze` e le schede `manual/` di
  `proc_bump_indirizzi_dettaglio` e `proc_bump_toponomastica` coerenti (descrivono l'effetto della riscrittura, vero
  anche con la colonna generata). Ogni nome citato nei testi esiste sul catalogo (123 nomi)
* [x] `-10` area D: 41 COMMENT, scritti e provati sullo scratch (2026-12-03). Le marche (il vincolo della sigla
  dell'emittente, i due EXCLUDE dei conti d'incasso, le soglie del minimo, `fn_crea_emittente_fiscale`, il guard della
  conferma del regime, `resellers_billing_account.validita`, `regime_fiscale_confermato_il`); M6 (`resellers`: il ruolo è
  `RE`); M14 per tutta la famiglia: i sette guard di ruolo e i loro sette trigger, che verificano soltanto. Quattro
  COMMENT di trigger dicevano «se non esiste lo genera», uno nominava `script.fn_check_ins_soggetto_ruolo`, che non
  esiste; quello della banca nominava `anagrafiche.bank`. I tre `trgfn_*_gen_codice` (fornitori, vettori, PSP) e le
  colonne di audit di `psp`, `gestori` ed `emittenti_fiscali_utilities`. Fuori: `regime_fiscale_rf` (va nel `-12`); il
  guard `trgfn_identita_digitali_guard_conto_azienda`, dell'altra sessione (`-27`). Il controllo dei nomi passa anche
  sui 274 COMMENT dell'area che il giro non riscrive: nessun altro nome morto. Fatto di forma, segnalato e non toccato:
  l'indice unico della sigla dell'emittente si chiama `"uq:codice"`, coi due punti (da rinominare in un giro di forma).
  Guide: `soggetti-e-ruoli-anagrafici`, `emittenti-fiscali`, `gestione-conti-bancari` e la nota `_guard-di-ruolo`
  coerenti (la nota dice già «non crea il ruolo»)
* [x] `-11` area E: 33 COMMENT, scritti e provati sullo scratch (2026-12-04). La tabella `risorse_umane`, che non
  aveva COMMENT, con le sue colonne (la `validita` con «rev») e il trigger del guard di ruolo; la vista
  `vw_risorse_umane_dettaglio`, che non lo aveva; le marche di `vw_accessi_sistema`, `fn_crea_auth_user` (nominava
  anche `fn_crea_operatore_v2`, che non esiste), `fn_notify_cambio_reparto`, `fn_sync_auth_user_is_active`,
  `trgfn_identita_digitali_guard_natura_credenziale`; il COMMENT della procedura del job
  `maintenance.proc_sync_auth_user_expired_job` (M29: «disattiva», più la cronaca), qui e non nel `-18`, perché
  `85_pgagent` senza pgAgent si segna eseguita senza girare. **Le vesti** (Tid, 2026-12-04: «completa tutte le
  modifiche»): la tabella `identita_digitali` (M4: «una sola attiva»), `soggetto_ruolo_id`, `auth_user_id` («mapping
  1:1»), `attivo`, `valido_dal` (il default è il giorno operativo), `valido_al`, `tecnica` (le marche; M28: il divieto
  del SUPER_ADMIN lo dicono i due guard), i due indici dell'operatore (nominavano l'indice ritirato) e
  `fn_crea_veste_portale`, scritti come sono oggi: il COMMENT dice che i tipi `CLIENTE_PORTALE` e `SHOP_CUSTOMER`
  sono ritirati e che oggi il BB crea solo la veste del fornitore. Il giro «la veste cliente per azienda»
  ([brief-db-accessi-area-clienti](../../work-in-progress/brief-db-accessi-area-clienti.md) §5.13, lotti D ed E) li riscrive dopo, col suo
  numero, partendo dal testo vivo; restano suoi le colonne e i vincoli dell'azienda e della revoca,
  `fn_guard_gestione_veste`, `fn_provisiona_dati_di_sviluppo`, `vw_accessi_altri`. **La passata larga su tutto lo
  schema** (date, «§», «Tid», sigle, «cutover», «legacy») trova, oltre all'area E, i due di `-12` e due trigger
  dell'area C con la sigla «P-1»: `trg_billing_account_z95_guard_albero_emittente_ins_upd` e
  `trg_emittenti_fiscali_ba_z95_guard_albero_emittente_ins_upd_dlt`, riscritti qui; il secondo dava una ragione falsa
  (il `default_guard` `a10` è differito e gira dopo il `z95`). Le altre righe del filtro sono codici (`RF01`) e fasce
  (`a10`, `z95`). Ogni nome citato esiste sul catalogo (53). Guide: `risorse-umane-e-accessi` e le note
  `_sincronizzazione-accesso`, `_ultimo-super-admin`, `_emittente-del-billing-account`, `_contatto-predefinito`
  coerenti
* [x] `-12` in `90_end`: `emittenti_fiscali.regime_fiscale_rf` e `dati_societari.forma_giuridica_id`, scritti da
  `80_data/20261001-17` e `90_end/20261011-03`. 2 COMMENT, scritti e provati sullo scratch (2026-12-04): tolte le
  sigle di decisione, la data del NOT NULL e il nome del brief; aggiunti i nomi di chi congela e rilegge il regime in
  fattura (`vendite.fn_snapshot_intestazione_fattura`, `vendite.fn_regime_fiscale_fattura`) e della funzione che dice
  la forma ammessa. Le altre cinque fasi tardive di §36.2 scrivono COMMENT che il giro non riscrive (i `-07 … -11`
  li citano soltanto). Guide: `emittenti-fiscali`, `soggetti-e-ruoli-anagrafici` e le note `_dati-societari`,
  `_cambio-di-natura` coerenti
* [x] `-13` i sei guard di ruolo, i commenti nel corpo (M14-bis, D-MD-3), 2026-12-04. `script.fn_guard_soggetto_ruolo`
  ritorna l'id che riceve: l'assegnazione lascia il valore scritto, e il commento «sostituisco con l'ID vero (nuovo o
  esistente)» era falso. Cambia solo il commento (controllato togliendo i commenti dai due corpi). Fuori
  `trgfn_psp_guard_ruolo_psp`, il cui commento era già vero. pgTAP `test-emittenti-fiscali` 15/15 prima e dopo
* [x] `-14` `trgfn_soggetti_titoli_iva_guard_tipo_soggetto`, il commento nel corpo (M22), 2026-12-04: il cambio di
  natura lo giudica `fn_check_cambio_natura_soggetto`; tolte le sigle e il brief. Riaprendo il corpo, la regola
  `log-tx-id-della-riga` del guardrail chiede la correzione: i due log ricevevano `NEW.tx_id`, ora `NULL::uuid`.
  pgTAP `test-soggetti-titoli-iva-tipo-soggetto-v1` 19 ok / 2 not ok, uguale prima e dopo (i due rossi sono di
  perimetro da owner)
* [x] `-15` `fn_sync_auth_user_is_active`, `fn_applica_crea_operatore`: la cronaca nei corpi (M31, e con lei le
  altre revisioni: il riuso, il consenso, il sesso senza default), 2026-12-04. Funzioni prese dagli ultimi YAML
  (`20261007-08`, `20261126-09`), corpi verificati uguali al vivo, per tenere i `%TYPE` della firma che
  `pg_get_functiondef` perde. Il codice non cambia. `trgfn_identita_digitali_guard_coerenza` fuori: il `-23` dell'altra sessione ne ha riscritto il corpo e su un
  database nuovo viene dopo; la cronaca che il corpo porta ancora («rev 2026-09-04», «2026-08-18», un brief) la
  riscrive quel giro. pgTAP
  `test-fn-crea-operatore` 12/12, `test-fn-sync-auth-user-is-active-or` 5 ok / 1 not ok, uguale prima e dopo
* [x] `-16` `fn_update_cliente`, il commento sopra `c_ammesse` (R-BE-T3-1), 2026-12-04: la lista delle chiavi sta qui
  sola. Funzione dallo YAML `20261129-25`. pgTAP `test-fn-update-cliente-v1` 23/23
* [x] `-17` `trgfn_billing_account_guard_normalize`, il `detail` (D-MD-4), 2026-12-04: «padre fuori dal perimetro RLS
  di chi scrive»; nessun pgTAP ne asserisce il testo. Con lui i commenti del corpo al presente e, per il guardrail,
  il `tx_id` di `fn_raise_primo_motivo_se_presente` (`NULL::uuid` al posto di `NEW.tx_id`). pgTAP
  `test-billing-account-guard-parent` 7/7, `test-billing-account-guard-cf-confrontabile-v1` 6 ok / 1 not ok, uguale
  prima e dopo
* [x] `-18` in `85_pgagent`: il `jobdesc` di `sync_auth_user_expired_daily` (M29), 2026-12-04: riallinea nei due
  versi, ogni ora; «una volta per giorno aziendale» è la regola di `chiusura_scadenze_daily`
* [x] Senza progressivo (2026-12-04): M32 nel CSV `codici_errore` (la nota di `E_PROFILO_ULTIMO_SUPER_ADMIN` nomina le
  sei sedi e toglie «post-cutover»; `E_RISORSA_UMANA_SOGGETTO_MISMATCH` ha la sua nota; 5 campi su ogni riga);
  `anagrafiche` nel presidio `dbops/test-comment-al-presente-v1`, anche nei controlli 7 e 8 (trigger e policy); le
  schede `manual/`: `fn_build_indirizzo_normalizzato` (il piano `P`, la formula unica, il pgTAP nuovo), i guard di
  ruolo di gestori, reseller e vettori (citavano il commento falso del corpo e «RES»), `fn_crea_auth_user` (chi la
  chiama), `fn_crea_veste_portale` (i tipi ritirati). Guida `processi-pgagent-funzionali` indietro sul job della
  sincronizzazione («daily 06:00», «disattiva le risorse umane»): corretta
* [x] Prova sullo scratch (2026-12-04): `-11 … -18` insieme, eseguiti per intero in `ROLLBACK`, catalogo identico
  dopo; il presidio passa da 5 ok / 3 not ok a 8/8
* [x] Tid: apply di `-11 … -18`, pgTAP verdi (il presidio, i test dei corpi riscritti), doc rigenerata (2026-12-04);
  commit e archiviazione dalla sessione DB (2026-12-04)

## 37. Giro a parte — una formula sola per `indirizzo_normalizzato` (2026-12-03, sessione DB)

Il via di Tid: «vai con il giro a parte e poi area D» (2026-12-03), sulla segnalazione nata al `-09` (§36.6). Numeri
`20261203-19` e `-20`: il cuscinetto fra il range del giro dei metadati (`-07 … -18`) e quello dell'altra sessione
(da `-21`), libero e senza corsa con lei.

**Il difetto.** `indirizzi_dettaglio.indirizzo_normalizzato` era una colonna generata (piano `, P3`), mentre
`fn_build_indirizzo_normalizzato` componeva la stessa stringa col piano `, Piano 3`. Il normalize assegnava la seconda,
e PostgreSQL la ignorava. `script.fn_check_indirizzo_duplicato` cerca con `LIKE` la stringa di `fn_build` dentro quella
salvata, quindi un indirizzo col piano non trovava il suo doppione (provato su dbdev, §36.6).

**La scelta, sul modello.** Due strade per una formula sola: (1) una funzione `IMMUTABLE` letta dall'espressione della
colonna e da `fn_build`; (2) la colonna torna normale e la scrive il normalize con `fn_build`, come già `via_norm` e
`civico_norm`. Scelta la (2): è il modello che il COMMENT di `fn_build` («sede unica») e la guida
`gestione-degli-indirizzi` già dichiaravano, e la (1) ha una trappola, perché un `CREATE OR REPLACE` futuro della
funzione non riscriverebbe le righe salvate. Il piano resta `P3`, la forma che le righe hanno: nessuna riga si
riscrive. ⚠️ Fatto datato, non motivo: su dbdev, a `via_norm` uguale, la stringa salvata coincide con quella di
`fn_build` corretta in tutte le righe; 151 righe su 290 hanno invece una `via_norm` vecchia (vie di prova rinominate
senza `proc_bump_indirizzi_dettaglio`), con l'una e l'altra formula.

### 37.1 Piano a spunta

* [x] `guide_coinvolte.py` sugli oggetti toccati: `gestione-degli-indirizzi` coerente con la scelta (la riga della
  normalizzazione dice di nuovo il vero: «lo scrive il trigger»; il paragrafo della stringa nomina la sede unica e il
  controllo dei doppioni); `riclassificazione-vie`, `_indirizzo-libero-o-dettaglio`, le schede `manual/` dei due bump
  coerenti (2026-12-03)
* [x] pgTAP `anagrafiche/test-indirizzo-normalizzato-formula-unica-v1`, 5 asserzioni: sullo scratch senza la
  correzione 2 ok / 3 not ok (1, 2, 4: le due stringhe, il doppione col piano, la stringa dopo il cambio di piano),
  con la correzione 5 ok (2026-12-03)
* [x] `00_schema/anagrafiche/20261203-19`: `DROP EXPRESSION` e il COMMENT della colonna. All'indietro il solo COMMENT:
  ridare l'espressione vuol dire ricreare la colonna con le viste che la leggono, e la colonna normale resta coerente
  (2026-12-03)
* [x] `20_code/anagrafiche/20261203-20`: `fn_build` scrive il piano `P`, corpo da `20261025-23` verificato uguale al
  vivo; i COMMENT di `fn_build` e del normalize (2026-12-03)
* [x] Prova sullo scratch, insieme al `-09` che gira prima: estratto verde, catalogo identico dopo il ROLLBACK
  (2026-12-03)
* [x] Tid: apply, pgTAP verdi (il nuovo e `test-fn-get-or-create-indirizzo-dettaglio`, `test-indirizzi-dettaglio-unicita-v1`,
  `test-storico-dopo-la-scrittura-v1`, che leggono la colonna), doc rigenerata (2026-12-04); commit col giro dei metadati
