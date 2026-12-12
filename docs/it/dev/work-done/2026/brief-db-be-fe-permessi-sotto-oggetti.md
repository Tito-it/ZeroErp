# Brief DB · BE · FE — Il permesso sul sotto-oggetto

## ⏭️ Chi riparte — aggiornato al 2026-12-12

**Chiuso il 2026-12-12: non riparte nessuno.** La prova a video di Tid è fatta, coi correttivi di D-SO-17 (§5.11), e la
verifica del ritorno BE/FE non ha trovato difetti (§5.12). Nessun debito nuovo. Il 2026-12-12 la prova ha trovato che lo schermo non vedeva un livello cambiato a sessione aperta: D-SO-17 è decisa e costruita (§5.11). Il passo 6-ter è chiuso il 2026-12-11: il
presidio e i tre commenti sono corretti, e la catena è provata sul DB vero coi livelli assegnati. Il passo 6 è chiuso il 2026-12-11: applicato su dbdev e scratch, verificato, pgTAP verdi e committato. Il passo 5 (BE e
FE) è costruito il 2026-12-11 e provato coi test, non ancora a video (§5.8). Il passo 4 è chiuso lo stesso giorno (§5.7). Analisi fatta il 2026-12-04 (§5), D-SO-10 … D-SO-15 decise lo
stesso giorno (§5.5). D-SO-4, D-SO-5, D-SO-6, D-SO-8 e D-SO-9 sono decise il 2026-12-04 (§3-bis); D-SO-7 è caduta con D-SO-5 (a). D-SO-1 … D-SO-3 decise il 2026-12-04 (§3); l'analisi critica dello stesso giorno ha
corretto il §1 e aperto le domande del §3-bis. Nasce dalla riscrittura di
[permessi-e-autorizzazioni-v3](permessi-e-autorizzazioni-v3.md), dormiente dal
2026-04-22 e archiviato il 2026-12-02: di quel documento resta vivo solo ciò che sta qui.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | Il via all'analisi ✅ 2026-12-04 | — | — |
| 2 | sessione DB + backend | L'analisi: le porte dei sotto-oggetti (rotte del §1, drawer, la nascita del padre), i padri di ciascuno nel modello, le guide e le note ancora senza esito (testata, «Guide verificate») ✅ 2026-12-04 | §5 | 1 |
| 3 | Tid | D-SO-10 … D-SO-15 ✅ 2026-12-04; il via al giro e il range ✅ 2026-12-11 (da `20261211-01`) | §5.5 | 2 |
| 4 | sessione DB | La tabella delle relazioni padre/figlio, vuota, con le FK verso il catalogo e i pgTAP con fixture costruite (D-SO-9 (a)); `%TYPE` in firme, `RETURNS TABLE` e variabili ✅ 2026-12-11 (`20261211-01 … -04`) | §5.7 | 3 |
| 4-bis | Tid | Il runner di `config/test-area-model-relations-v1` e `config/test-porta-override-permessi-v1` su dbdev, la doc rigenerata un'altra volta (le pagine della tabella e del guard sono nate prima delle loro pagine `manual/`, e non le includono), e il commit ✅ 2026-12-11 | §5.7 | 4 |
| 5 | team BE/FE | Le rotte con `model_permission`, la lookup degli oggetti con il padre, il drawer figlio con scope proprio, il padre/figlio nella matrice. **Prima**: riaprire il censimento delle rotte di nascita del §5.1 (b), fermo al 2026-12-04 (l'iscrizione da sé dei clienti è venuta dopo: da guardare per prima `POST iscrizioni/<id>/approva/`) ✅ 2026-12-11 | §5.8 | 4 |
| 6 | sessione DB | `indirizzo` e `contatto` entrano a catalogo (CSV), per ultimi, insieme al seed delle relazioni (anche `conto_bancario`, D-SO-6). Con loro: il guard dei figli in `fn_approva_iscrizione` ✅ 2026-12-11, costruito e applicato (`20261211-08`, `-09`) | §5.9 | 5 |
| 6-bis | Tid | `/verifica-db` in una sessione nuova ✅ 2026-12-11; l'apply su dbdev e scratch ✅ 2026-12-11; il runner dei tre pgTAP toccati, la doc rigenerata e il commit ✅ 2026-12-11 | §5.9 | 6 |
| 6-ter | team BE/FE | Togliere `indirizzo` e `contatto` da `_IN_ATTESA_DI_CATALOGO`; tre commenti indietro; la prova della catena sul DB vero ✅ 2026-12-11 | §5.10 | 6-bis |
| 6-quater | Tid | La prova a video, col copione ✅ 2026-12-12, coi correttivi di D-SO-17 e il punto 7 del §5.11; il commit del 6-ter ✅ 2026-12-11 | §5.10, §5.11 | 6-ter |
| 6-quinquies | team BE/FE | D-SO-17: i permessi riletti a sessione aperta, il «Nuovo» delle nascite spento col motivo ✅ 2026-12-12, committato (`9b82f040e`) | §5.11 | 6-quater |
| 7 | sessione DB | Verifica del ritorno BE/FE ✅ 2026-12-12; archiviazione ✅ 2026-12-12 | §5.12 | 6-quinquies |

**Decisioni aperte di Tid:** nessuna (D-SO-17 decisa il 2026-12-12, §5.11).
**Da committare:** la chiusura (§5.12: questo brief archiviato e i rimandi). Il 6-ter è in `a928bef23` (2026-12-11), il 6-quinquies in `9b82f040e` (2026-12-12); i passi 4, 5 e 6 sono committati il 2026-12-11 (§5.7, §5.8, §5.9).

> **Chi scrive:** sessione backend (`dev/backend-tid`), 2026-12-02. **A chi:** Tid; poi team DB e team BE/FE.
>
> **Brief vicini verificati** (2026-12-02, ricerca su `area_model_overrides`, `sotto-oggett`,
> `model_permission`, `fn_guard_livello`, `user_override_oggetti` in `work-in-progress/`):
>
> * [brief-db-accessi-area-clienti](../../work-in-progress/brief-db-accessi-area-clienti.md): usa `fn_guard_livello` su `cliente` per
>   le vesti del portale e dello shop. Altro tema (chi è l'utente), nessun sotto-oggetto.
> * Nessun altro.
>
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti config.area_model_overrides
> script.fn_guard_livello script.fn_resolve_livello_oggetto script.fn_livello_con_tetto_area
> config.user_override_oggetti`, 2026-12-02):
>
> * `architettura-permessi-e-autorizzazioni`: §3 (tetto d'area), §4.3 (quando un oggetto entra a
>   catalogo) e §7.4 (il verbo) **coerenti**; §12 **guida indietro** (dava la gerarchia «con UX ad
>   albero», scartata il 2026-09-05): corretta in questo giro. Il bisogno del brief è nella §12.
> * `pgtap-come-si-scrive-un-test`, `risorse-umane-e-accessi`: coerenti, non toccate.
> * `script.fn_livello_con_tetto_area` non la cita nessuna guida: è un dettaglio interno della catena
>   del §3, che la guida nomina dalle sue sedi (`fn_get_permessi_effettivi_*`). Non è una guida che manca.
>
> ⚠️ **Le due verifiche sopra precedono D-SO-3** (il perimetro dei tre sotto-oggetti, 2026-12-04).
> Rilanciate il 2026-12-04 (analisi critica) con le tre tabelle:
>
> * **Brief vicini**: [brief-db-accessi-area-clienti](../../work-in-progress/brief-db-accessi-area-clienti.md) ora tocca
>   `anagrafiche.contatti`: per GR-I-4 un'email fra i contatti di un privato verificato apre da sé un
>   conto con un'altra azienda, cioè chi scrive un contatto concede di fatto un accesso. Il permesso
>   sul contatto ha quindi un peso di sicurezza. [analisi-email-documenti-stampati](../../work-in-progress/analisi-email-documenti-stampati.md)
>   legge i contatti per i destinatari: solo lettura, nessun conflitto.
> * **Guide e note senza esito**, da dare al passo 2: `gestione-degli-indirizzi`,
>   `gestione-dei-contatti`, `soggetti-e-ruoli-anagrafici`, `automazione-db`; `_indirizzi-obbligatori`,
>   `_indirizzo-libero-o-dettaglio`, `_tipo-indirizzo-ammesso`, `_contatto-predefinito`.
>   `_indirizzi-obbligatori` e la regola «il soggetto nasce con almeno un contatto» sono già all'origine di D-SO-4.
> * Orfano: `script.fn_get_user_object_permissions_map`, dettaglio interno della catena come sopra.

---

## 1. Il bisogno

Oggi un oggetto a catalogo è **piatto**: un override vale sull'oggetto ovunque compaia, con il tetto
della sua area (guida §3). Non si può dire «TUTTO sul cliente, BLOCCATO sugli indirizzi del cliente»,
perché indirizzi e contatti non sono a catalogo e il loro drawer eredita lo stato di chi lo apre.

Fatto al 2026-12-02: `IndirizziSoggettoDrawer` e `ContattiSoggettoDrawer` leggono il readonly con
`useInjectReadonly` (ereditano). `IndirizziSoggettoDrawer` si apre da `SoggettoDrawer`,
`SottoDrawerRuolo` (cliente, fornitore…), `SoggettiView`, `SoggettoPreviewBadges`, `MagazzinoDrawer`
e `DocumentoIndirizziDrawer` (vendite). (`TitoliIvaSoggettoDrawer`, aggiunto qui dall'analisi critica, lo cita
solo in un commento: verificato nel §5.2.) Le scritture
di indirizzi e contatti non passano da un verbo DB con guard: `anagrafiche` non è sul verbo (residuo nel
registro), quindi il permesso sul figlio lo applicheranno solo BE e FE. È un limite noto, non un
difetto di questo brief.

Fatto al 2026-12-04 (struttura, dalla doc auto-generata e dal codice):

* **Gli indirizzi sono due tabelle**, non un oggetto: `anagrafiche.indirizzi_soggetti` è del soggetto
  (`soggetto_id NOT NULL`), `anagrafiche.indirizzi` è del ruolo (`soggetto_ruolo_id NOT NULL`: cliente,
  fornitore…). `anagrafiche.contatti` è del soggetto (`soggetto_id NOT NULL`) e, se valorizzato, anche
  del ruolo (`soggetto_ruolo_id` nullable). `IndirizziSoggettoDrawer` lavora su tutte e due le tabelle
  di indirizzi.
* ⚠️ *Superato: vedi il punto seguente (analisi critica, 2026-12-04).* ~~**Le rotte degli indirizzi
  dichiarano la sola area**: `IndirizziView`, `IndirizziDetailView`, `IndirizziCheckDuplicatoView`
  (`anagrafiche/api/views_indirizzi.py`) hanno `area_funzionale = "anagrafiche"` senza
  `model_permission`, come le rotte dei contatti del ruolo (§4).~~
* **Le rotte dei sotto-oggetti** (2026-12-04, dal codice). Le tre rotte di `api/v1/anagrafiche/indirizzi/`
  citate sopra **non sono degli indirizzi di soggetto e ruolo**: lavorano su
  `anagrafiche.indirizzi_dettaglio` (`IndirizziRepository.list_indirizzi_dettaglio`), lo stradario dei
  civici condiviso da soggetti, ruoli, istanze, PDP, magazzini e catasto. **Restano fuori dal
  perimetro**: un `BLOCCATO` sull'indirizzo del cliente non deve chiudere lo stradario. Le rotte vere:

  | Rotte | Tabella | Dichiarano oggi |
  | --- | --- | --- |
  | `ruoli/<id>/indirizzi/…`: `RuoloIndirizziView`, `…DetailView`, `…TipiView`, `…CopiaView`, `RuoloIndirizziSoggettoCopiaView` | `indirizzi` | solo l'area |
  | `soggetti/<id>/indirizzi/…`: `SoggettiIndirizziView`, `…DetailView`, `…TipiView`, `…CopiaView` | `indirizzi_soggetti` | `soggetto` |
  | `soggetti/<id>/contatti/…`: `SoggettiContattiView`, `…DetailView`, `SoggettiContattoPredefinitoView` | `contatti` | `soggetto` |
  | `ruoli/<id>/contatti/…`: `RuoloContattiView`, `…DetailView`, `RuoloContattoPredefinitoView` | `contatti` | solo l'area |

  Le due rotte di copia leggono una tabella di indirizzi e scrivono l'altra: con l'oggetto unico
  `indirizzo` (D-SO-5 (a)) toccano un oggetto solo. La nascita del
  soggetto (`SoggettiService.create_soggetto`) e del ruolo (`assign_ruolo`, con la copia degli
  obbligatori) scrivono gli indirizzi dalla rotta del padre (D-SO-4).
* ⭐ **Il precedente: `anagrafiche.conto_bancario`**. È già un sotto-oggetto piatto a catalogo, con rotte
  sotto `soggetti/<id>/` e `ruoli/<id>/`. In `backend/apps/core/tests/test_catalogo_oggetti_rotte.py` il
  perimetro del `soggetto` lo esclude con un lookahead negativo, e il suo ha un perimetro proprio.
  Indirizzi e contatti seguono lo stesso schema e lo stesso presidio: perimetri, `_IN_ATTESA_DI_CATALOGO`,
  `READONLY_MODELS` del FE, test 0 … 6. Il test 5 confronta il FE solo per `model_name`.
* ⚠️ Le «porte» da cui un figlio si apre (sopra: soggetto, ruolo, magazzino, documento) **non sono i
  suoi padri**: con D-SO-1(b) il padre è quello del modello (la FK), e i drawer sono solo vie d'accesso.

## 2. Ciò che è già deciso e non si riapre

* **Il tetto d'area** (chiuso il 2026-10-04,
  [brief-db-permessi-tetto-area](brief-db-permessi-tetto-area.md)): un permesso
  specifico può solo restringere quello della sua area.
* **La forma della schermata** (Tid, 2026-09-05): niente albero né componente nuovo. Se la gerarchia
  si vede, si innesta su `MatriceOverride` dentro il pannello per area (`ElencoDettaglio`).
* **Quando un oggetto entra a catalogo** (guida §4.3): solo quando **tutte** le porte che applicano il
  livello lo chiedono. Le porte sono le rotte BE (`model_permission`), i pulsanti FE
  (`useReadonlyMode(area, oggetto)` nel drawer figlio) e, se il dominio scrive con un verbo,
  `script.fn_guard_livello` nel verbo (guida §7.4). Il guard funziona anche su un oggetto non ancora
  a catalogo (vale la sua area, `script.fn_area_di_oggetto`): l'ordine resta **porte prima, catalogo
  dopo**, e un oggetto in attesa sta in `_IN_ATTESA_DI_CATALOGO`
  (`backend/apps/core/tests/test_catalogo_oggetti_rotte.py`).

## 3. Decisioni di Tid

* ✅ **D-SO-1 — Gerarchia di presentazione, non di permesso** (Tid, 2026-12-04: opzione **b**).
  Il figlio è un oggetto piatto come gli altri, con il suo override e il solo tetto d'area (guida §3);
  il padre serve a raggrupparlo nella matrice. Un `BLOCCATO` sull'indirizzo vale da qualunque drawer
  lo si apra.
  Scartata (a), il padre come tetto in più: se il padre lo dichiara chi apre il drawer, la stessa riga
  risponde in modo diverso secondo la porta, e il blocco si aggira aprendola da quella più permissiva
  (contro la §3: l'area la decide `fn_area_di_oggetto`, mai il chiamante). La variante con il padre
  letto dalla riga (indirizzo → `soggetto_ruolo` → tipo di ruolo) non ha quel difetto, ma porta la
  risoluzione dall'oggetto alla riga: non è stata scelta.
  Ne segue: niente contesto del padre su rotte, drawer e `permessi-effettivi`; la catena di
  risoluzione resta com'è.
* ✅ **D-SO-2 — Il legame in una tabella di relazione** (Tid, 2026-12-04: opzione **B**),
  `config.area_model_relations` (padre, figlio), più padri per figlio. Scartata (A), la colonna su
  `config.area_model_overrides`, che dà un padre solo. I padri sono quelli del modello (§1): un
  indirizzo di ruolo sta sotto ogni oggetto di ruolo (cliente, fornitore…), un contatto sotto il
  soggetto e il ruolo. Come `config.area_model_overrides`, la possiede il CSV.
* ✅ **D-SO-3 — Il perimetro del primo giro: indirizzi e contatti insieme** (Tid, 2026-12-04).
  Entrano i tre sotto-oggetti `anagrafiche.indirizzi_soggetti`, `anagrafiche.indirizzi` e
  `anagrafiche.contatti`, in un giro solo: tabella delle relazioni, rotte, drawer e matrice si toccano
  una volta. Scartati gli indirizzi senza i contatti (più giri sugli stessi punti) e un tipo di
  indirizzo senza l'altro (lo stesso drawer applicherebbe due livelli diversi). Nessun altro figlio:
  il billing account resta fuori (guida §4.3, il suo permesso è quello del cliente).
  ⚠️ Precisato da D-SO-5 (a) e D-SO-6 (2026-12-04): le tre tabelle diventano **due oggetti** a catalogo,
  `indirizzo` (le due tabelle di indirizzi) e `contatto`. Il conto bancario, già a catalogo, entra nella
  tabella delle relazioni sotto soggetto e ruolo.
  ⚠️ La seconda metà della domanda (per un figlio aperto da un'altra area, il permesso di `anagrafiche`
  o del padre) è chiusa da D-SO-1(b): vale l'oggetto con il tetto della sua area, da qualunque area lo
  si apra.

## 3-bis. Domande aperte dall'analisi critica (2026-12-04)

Le tre decisioni del §3 lasciano aperti dei punti di modello. Vanno chiusi prima dell'analisi del
passo 2, perché ne cambiano il perimetro. Nessuna revoca D-SO-1 … D-SO-3.

* ✅ **D-SO-4 — Il padre che nasce scrive i figli** (Tid, 2026-12-04: **(a)**). La rotta del soggetto nuovo scrive i suoi
  indirizzi, quella del ruolo nuovo i suoi. Il DB pretende gli indirizzi obbligatori
  (`_indirizzi-obbligatori`) e almeno un contatto (`trgfn_soggetti_guard_soggetto_contatti`, differito).
  Con D-SO-1(b), un operatore con `TUTTO` sul cliente e `BLOCCATO` sui suoi indirizzi ricade in uno
  di due casi:
  * (a) **non crea il cliente**: la nascita chiede il livello di scrittura anche sui figli che scrive;
  * (b) **la nascita scrive i figli a nome del padre**; dopo la nascita, ogni modifica passa dal livello
    del figlio. Il caso è dichiarato e limitato a ciò che il padre deve avere per nascere.

  (b) riapre per un momento solo il difetto per cui D-SO-1(a) è stata scartata (la porta del padre
  scavalca il figlio). (a) è coerente con D-SO-1(b), ma lega la creazione del padre al livello del figlio.
  ✅ **Deciso (a)**: il blocco sul figlio vale da qualunque porta, anche da quella della nascita. Chi non
  può scrivere gli indirizzi (o i contatti) non crea il soggetto né il ruolo che li deve avere. Le rotte di
  nascita verificano anche il livello di scrittura dei figli che scrivono.
* ✅ **D-SO-5 — Gli indirizzi sono un oggetto o due?** (Tid, 2026-12-04: **(a)**). D-SO-3 scarta «un tipo di indirizzo senza
  l'altro» perché «lo stesso drawer applicherebbe due livelli diversi». Ma con due oggetti distinti il
  drawer, che lavora su tutte e due le tabelle, applica comunque due livelli.
  * (a) **un oggetto `indirizzo`** sopra le due tabelle: il catalogo usa nomi di modello, non tabelle.
    Un livello per drawer, e D-SO-7 sparisce;
  * (b) **due oggetti** (`indirizzo_soggetto`, `indirizzo_ruolo`): il drawer applica un livello per sezione.

  ✅ **Deciso (a)**: per chi assegna il permesso «gli indirizzi» sono una cosa sola. Con la
  scelta va il nome a catalogo dei sotto-oggetti (proposti: `indirizzo`, `contatto`).
* ✅ **D-SO-6 — Il conto bancario va sotto i suoi padri nella matrice?** (Tid, 2026-12-04: **sì**). È già un sotto-oggetto
  piatto (§1). Se indirizzi e contatti si raggruppano sotto soggetto e ruolo e lui no, la matrice
  mostra due schemi diversi per lo stesso caso. Entrare costa una riga di CSV in
  `config.area_model_relations`, nessuna porta da toccare. Il billing account resta fuori (guida §4.3).
  ✅ **Deciso: sì.** Le sue relazioni entrano nel seed del passo 6 con quelle di `indirizzo` e `contatto`.
* ⚠️ **D-SO-7 — Le rotte di copia: caduta** (2026-12-04). Valeva solo con D-SO-5 (b): con l'oggetto unico
  `indirizzo` le rotte di copia toccano un oggetto solo. Il testo resta come vicolo chiuso.
  ~~(vale solo con D-SO-5 (b))~~ `SoggettiIndirizziCopiaView` e
  `RuoloIndirizziSoggettoCopiaView` leggono un oggetto e ne scrivono un altro, mentre la permission class
  conosce un oggetto per rotta. **Proposta**: la rotta dichiara l'oggetto che scrive e verifica la
  `LETTURA` sull'altro.
* ✅ **D-SO-8 — Quali FK fanno il padre** (Tid, 2026-12-04: **solo l'appartenenza**). «Il padre è la FK» (§1, D-SO-2) prende alla lettera
  anche `istanza_utility_id` (indirizzi, contatti) e `unita_organizzativa_id` (contatti).
  ✅ **Deciso**: il padre è la FK di **appartenenza** (`soggetto_id`, `soggetto_ruolo_id`). Siccome
  `soggetto_ruolo_id` porta al ruolo e non a «cliente», i padri sono tutti gli oggetti di ruolo a
  catalogo (oggi `cliente`, `fornitore`, `vettore`); un tipo di ruolo che entra a catalogo dopo porta con
  sé le sue relazioni.
* ✅ **D-SO-9 — Quando entra il seed delle relazioni** (Tid, 2026-12-04: **(a)**). Il passo 4 semina le relazioni prima che i figli
  entrino a catalogo (passo 6). Se `config.area_model_relations` punta con FK a
  `config.area_model_overrides`, il seed del passo 4 non trova le righe dei figli.
  * (a) **la tabella nasce vuota al passo 4** (struttura, FK, pgTAP con fixture costruite), e il seed
    entra al **passo 6** insieme alle righe di catalogo;
  * (b) chiavi naturali `(app_label, model_name)` **senza FK**, seed al passo 4.

  ✅ **Deciso (a)**: tiene la FK ed è coerente con «porte prima, catalogo dopo». ⛔ I changeSet e i pgTAP
  del passo 4 usano `%TYPE` (`config.area_model_overrides.id%TYPE` e simili) in firme, `RETURNS TABLE` e
  variabili, mai il tipo scritto a mano.

## 4. I lavori, per lato

Si precisano con l'analisi (passo 2); qui c'è solo la mappa.

* **DB**: la tabella `config.area_model_relations` (D-SO-2), con il seed delle relazioni nel CSV, e i
  pgTAP; il catalogo per ultimo (passo 6). La catena di risoluzione (`fn_resolve_livello_oggetto`,
  `fn_get_user_object_permissions_map`, `fn_get_permessi_effettivi_oggetti`) non cambia (D-SO-1(b)).
* **BE**: `model_permission` su **tutte** le rotte che leggono o scrivono il sotto-oggetto, comprese
  le rotte degli indirizzi (§1, la tabella del 2026-12-04: non le rotte di `indirizzi/`, che sono dello
  stradario); `GET /api/v1/amm-software/lookup/model-overrides/` con il padre. I perimetri nuovi in
  `test_catalogo_oggetti_rotte.py`, sul modello di `conto_bancario` (§1). La nascita del padre secondo
  D-SO-4.
  ⚠️ Rilevato il 2026-12-02 (verifica di brief-db-spegnimento-del-soggetto): le tre rotte dei contatti del
  ruolo (`RuoloContattiView`, `RuoloContattiDetailView`, `RuoloContattoPredefinitoView`, in
  `anagrafiche/api/views_contatti_ruolo.py`) dichiarano la sola `area_funzionale`, senza `model_permission`:
  oggi le decide il livello dell'area `anagrafiche`, e un'eccezione d'oggetto non conta. Le rotte del
  contatto del soggetto dichiarano `("anagrafiche", "soggetto")`. Con D-SO-1(b) ogni rotta dichiara
  l'oggetto che tocca (il contatto, non il soggetto né il ruolo). Il contatto è nel perimetro (D-SO-3):
  si scrive con il giro, non prima.
* **FE**: il drawer figlio passa da `useInjectReadonly` a `useReadonlyMode(area, oggetto)`; la matrice
  mostra il figlio sotto il padre.

⚠️ La mappa sopra si precisa nel §5 (analisi del 2026-12-04): i lavori per lato stanno nel §5.6.

## 5. L'analisi (passo 2, 2026-12-04)

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-04, col via di Tid. Le rotte, i drawer e le guide sono
> letti dal codice e dalla doc del giorno; nessun file BE/FE toccato. Le decisioni nuove (D-SO-10 … D-SO-15) sono
> nel §5.5.

### 5.1 Le porte del backend

Oggi nessuna rotta chiede `indirizzo` o `contatto`. Le rotte di `api/v1/anagrafiche/indirizzi/` restano fuori:
sono dello stradario (`vw_indirizzi_dettaglio`, `fn_create_indirizzo`). C'è un'omonimia da sapere: la loro lista si
chiama `anagrafiche.indirizzi` (`lista_codice`, `RicercaFull`).

**(a) Le rotte del figlio.** Sono le 15 rotte della tabella del §1. Tutte passano a `indirizzo` o `contatto`
(D-SO-5 (a)). Due letture attraversano le tabelle, ma senza cambiare oggetto:
* `GET ruoli/<id>/indirizzi/`, al livello 3 della cascata, legge `vw_indirizzi_resolved_soggetto`;
* `GET ruoli/<id>/contatti/` legge in cascata istanza → ruolo → soggetto.

Con l'oggetto unico `indirizzo`, la copia `ruoli/<id>/indirizzi-soggetto/<isid>/copia/` tocca un oggetto solo.
Debito trovato: il `DELETE` di `RuoloIndirizziDetailView` chiama il repository dalla view, senza passare dal service.

**(b) Le rotte di nascita del padre** (D-SO-4 (a)):

| Rotta | Dichiara | Figli che scrive |
| --- | --- | --- |
| `POST soggetti/` | `soggetto` | il contatto, **sempre** (il soggetto nasce con un contatto); gli indirizzi del soggetto |
| `POST soggetti/<id>/ruoli/` | `soggetto` | gli indirizzi del ruolo (con la copia degli obbligatori) |
| `PATCH soggetti/<id>/` | `soggetto` | gli indirizzi del soggetto e dei ruoli, **solo** col cambio di natura |
| `POST clienti/`, `fornitori/`, `vettori/` | l'oggetto del ruolo | il contatto (se dato) e gli indirizzi del ruolo |
| `POST api/v1/pagamenti/psp/` | `pagamenti.psp` | il contatto (se dato) e gli indirizzi del ruolo |
| `POST amm-software/operatori/`, `…/processi/<codice>/identita/` | `AdminAPIView` | soggetto e contatto. Solo super admin, che scavalca i livelli: **nessun lavoro** |

`fn_crea_emittente_fiscale` e `fn_crea_billing_account` non scrivono figli. Il comando `crea_primo_amministratore`
e `fn_provisiona_dati_di_sviluppo` non hanno rotta.

**(c) Le rotte del padre che restituiscono i figli:**
* `GET soggetti/<id>/` porta `contatti` e `indirizzi` nel payload, come il suo gemello, il tool AI `dettaglio_soggetto`;
* `POST soggetti/<id>/cambio-natura/motivi/` porta `indirizzi_mancanti`.

Le schede di cliente, fornitore, vettore e PSP, le liste e gli export **non** portano figli.

**(d) Gli altri domini che leggono i figli:**
* `vendite`: le rotte degli indirizzi dei cinque documenti, che chiedono l'oggetto del documento, e
  `riempi_indirizzo_default` alla nascita dei documenti. Leggono `anagrafiche.indirizzi` e fanno lo snapshot.
  La pipeline dei lotti fa lo snapshot degli indirizzi della fattura come azione di processo;
* `portale`: `GET clienti|fornitori/<id>/stato-accessi/` legge l'`email_suggerita` dai contatti;
* shop, pratiche, documenti, ui, acquisti, catalogo e storico non leggono i figli. Magazzino usa solo lo stradario.

**Come risolve la catena** (`core/api/permissions.py`, `ZeroERPPermission.valuta`). La classe ha **un solo**
`model_permission`, e `<metodo>_permission` è un'azione di processo, non un oggetto. Non esiste un controllo «chiedi
il livello X sull'oggetto Y». I mattoni ci sono già: `PermissionResolver.get_livello_oggetto` (che legge
`script.fn_resolve_livello_oggetto`, col tetto) e `cache_permessi_richiesta(request)`. Un controllo scritto nel corpo
della view non lo vedono né il presidio `_difetto` né il filtro dei tool AI (`valuta_accesso_endpoint`), che leggono
solo gli attributi dichiarati: da qui D-SO-14.

**Il presidio** (`test_catalogo_oggetti_rotte.py`). Il perimetro del `soggetto` cattura oggi
`soggetti/<id>/contatti|indirizzi/…`, che passano perché chiedono `soggetto`. Nessun perimetro cattura invece
`ruoli/<id>/indirizzi|indirizzi-soggetto|contatti/…`, ed è per questo che le rotte `Ruolo*` con la sola area passano
in silenzio. Servono:
* due perimetri nuovi, `^api/v1/anagrafiche/(soggetti/<str:soggetto_id>|ruoli/<int:soggetto_ruolo_id>)/(indirizzi|indirizzi-soggetto)/` e lo stesso con `contatti/`;
* il lookahead del `soggetto` esteso a `contatti/` e `indirizzi/`;
* le due voci in `_IN_ATTESA_DI_CATALOGO` fino al passo 6;
* `INDIRIZZO` e `CONTATTO` in `READONLY_MODELS` (test 5).

### 5.2 Le porte del frontend

**I due drawer.**
* `IndirizziSoggettoDrawer` e `ContattiSoggettoDrawer` leggono il readonly con `useInjectReadonly`.
* Passano a `useReadonlyMode(ANAGRAFICHE, INDIRIZZO | CONTATTO)`, che fa l'OR con la catena: il figlio può solo
  restringere rispetto alla scheda che lo apre, come il conto bancario.
* ⚠️ **Trappola**: in `IndirizziSoggettoDrawer` il pulsante «Usa» (`:534`) e lo slot `extra-actions` (`:568`)
  stanno sotto lo stesso `!isReadonly` delle scritture. Con il livello del figlio, un `indirizzo` in `LETTURA`
  spegnerebbe la scelta dell'indirizzo in vendite e in magazzino. Il readonly del figlio (le scritture in
  anagrafica) va separato da quello del chiamante (la scelta). Vedi D-SO-13.

**Chi apre i drawer.**
* `SoggettiView`, `SoggettoDrawer`, `SottoDrawerRuolo` (ereditano da Clienti, Fornitori, Vettori e `PspView`),
  `SoggettoPreviewBadges`, `DocumentoIndirizziDrawer`, `MagazzinoDrawer`.
* Le voci «Gestisci indirizzi» e «Gestisci contatti» di `SoggettoDrawer`, e «Contatti» e «Indirizzi» di
  `useAzioniSottoDrawerRuolo`, non hanno un `disabled` sul blocco. Quella del conto bancario ce l'ha
  (`auth.isObjectBlocked`).
* `TitoliIvaSoggettoDrawer` cita il drawer degli indirizzi solo in un commento, e non scrive figli: ⚠️ il §1 va
  letto così.

**Le nascite** (D-SO-4 (a)). Con un figlio che non è `TUTTO`, il «Salva» in creazione va spento, con il motivo:
* `SoggettoDrawer` in creazione (contatto obbligatorio, indirizzi) e in modifica col cambio di natura
  (`IndirizziMancantiForm`);
* le sue entrate da altre aree (`SoggettoResolver`, da cliente, fornitore, specializzazione, emittente, operatore e
  `PraticaDrawer`);
* la nascita dei ruoli (`useNascitaRuolo`, `NascitaRecapitiSezione`, in `ClienteDrawer`, `FornitoreDrawer` e
  `SpecializzazioneDrawer`).

**La matrice.**
* `OperatorePermessiTab` legge `GET …/lookup/model-overrides/` (`{id, app_label, model_name, area_id, area_schema,
  area_descrizione, can_override, reason}`, nessun padre).
* Raggruppa solo per area (`oggettiPerArea`). Le righe di `MatriceOverride` / `MatriceCatalogo` sono piatte, senza
  row-group.
* La gerarchia si innesta lì (§2). Spec da estendere: `OperatorePermessiTab.spec.js`, `MatriceOverride.spec.js`.

**Due difetti trovati.**
* ⛔ `ContiBancariDrawer.vue:41` legge il blocco con `useInjectBlocked()`. Un `inject` non vede i `provide` dello
  stesso componente, quindi `AccessoBloccatoPanel` reagisce al blocco della scheda che lo apre, non a quello di
  `conto_bancario`. I pulsanti restano spenti (`isReadonly` comprende il blocco), ma i dati di un oggetto bloccato
  si vedono. La correzione: `isBlocked` lo restituisce `useReadonlyMode`. Verificato sul codice, il 2026-12-04.
  È lo schema che i due drawer nuovi copierebbero: si corregge **nello stesso giro**.
* `IndirizziSoggettoDrawer.spec.js` monta con Pinia vera senza utente, che vale `BLOCCATO`: le spec su «Aggiungi»
  diventano rosse appena il drawer legge lo store. Va preparato l'utente nella fixture.

### 5.3 Il DB: la tabella delle relazioni

> ⚠️ È la proposta del 2026-12-04. La forma costruita, con le due differenze, è nel §5.7.

Il precedente è `config.user_override_oggetti` (`20260928-02`): una FK composita
`(app_label, model_name, riservato)` verso `uq_area_model_overrides_app_model_riservato`, con `riservato`
**generata a `false`** nella figlia. È dichiarativa, senza trigger. La proposta per `config.area_model_relations`:

* colonne:
  * `padre_app_label`, `padre_model_name`, `padre_riservato` (`GENERATED ALWAYS AS (false) STORED`);
  * le tre gemelle del figlio;
  * l'audit del catalogo (`data_insert`, `user_insert`, `data_update`, `user_update`);
  * le colonne testuali con il tipo del catalogo;
* vincoli:
  * due FK composite: padre e figlio sono tutti e due a catalogo e non riservati;
  * `UNIQUE (padre, figlio)`;
  * `CHECK` padre ≠ figlio;
  * se D-SO-10 è (a), anche `area_id` nelle due FK: si aggiunge al catalogo
    `UNIQUE (app_label, model_name, riservato, area_id)`;
* il CSV ha **chiavi naturali, senza id**: `loadUpdateData` con `primaryKey` sulle quattro colonne. Una riga tolta
  esce con un `DELETE` a parte, come nel catalogo;
* il trigger `a09` dei padri esistenti salta le FK a più colonne (`dbops.fn_padri_esistenti_fk`: `PIU_COLONNE`).
  Per una tabella scritta solo dal CSV basta la FK (`23503`), come per `user_override_oggetti`. Le due FK vanno in
  `dbops.fk_index_policy` (`SENZA_INDICE`, come il precedente: catalogo di poche righe);
* GRANT: solo `SELECT` per l'app, come il catalogo (guida §4.3: non si modifica dall'applicazione);
* **nessuna notifica di cache** (il trigger `z90_notify_permessi` del catalogo): le relazioni non cambiano nessun
  livello (D-SO-1 (b)), quindi la cache dei permessi del BE non le contiene;
* lettore: la lookup BE dei model-overrides, che aggiunge a ogni riga i suoi `padri` (chiavi `app.model`). La
  catena di risoluzione non cambia;
* ⛔ `%TYPE` in firme, `RETURNS TABLE` e variabili di ogni funzione nuova (trigger di D-SO-11, fixture pgTAP).

**Il seed del passo 6** (D-SO-6, D-SO-8):

| Figlio | Padri |
| --- | --- |
| `indirizzo` | `soggetto`, `cliente`, `fornitore`, `vettore` |
| `contatto` | `soggetto`, `cliente`, `fornitore`, `vettore` |
| `conto_bancario` | `soggetto`, `cliente`, `fornitore`, `vettore` |

Il `psp` non è padre: è in un'altra area (D-SO-10 (a)).

⚠️ Il PSP è un ruolo come gli altri (`fn_crea_psp` → `fn_crea_specializzazione_ruolo`, con contatto e
indirizzi), ma è nell'area **Pagamenti** (D-T13-10), mentre i tre figli sono in Anagrafiche: da qui D-SO-10.

### 5.4 Le guide e le note: gli esiti

| Documento | Esito | Che cosa si aggiorna (nel giro che costruisce) |
| --- | --- | --- |
| `architettura-permessi-e-autorizzazioni` §4.3 | guida indietro | Un §4.3-bis su `config.area_model_relations` (la possiede il CSV, raggruppa e non limita, più padri). La regola di D-SO-4: le porte sono le rotte e i pulsanti, **comprese le rotte di nascita del padre**. La riga nel «Vedi anche». Il billing account resta com'è |
| idem §12 | guida indietro | «Permessi sotto-oggetti» esce dalle evoluzioni, perché è fatto. Si aggiorna la riga della dashboard sul padre/figlio |
| idem §13.1 | guida indietro | Il caso diagnostico: `TUTTO` sul cliente e la creazione rifiutata, per `indirizzo` o `contatto` non in `TUTTO` |
| idem §4.7, §7.4 | coerente | (§4.7: si può aggiungere l'esempio «`TUTTO` sul cliente, `BLOCCATO` sull'indirizzo») |
| `gestione-degli-indirizzi` | guida indietro | §«Azioni UI per contesto e livello»: le scritture si accendono solo con `TUTTO` su `indirizzo`. §R9 «Quando si controlla»: la regola di D-SO-4. Una frase: niente verbo con guard, il livello lo applicano BE e FE |
| `gestione-dei-contatti` | guida indietro | «Come nasce un contatto»: serve `TUTTO` su `contatto`. «Il soggetto ha almeno un contatto»: creare un soggetto chiede `TUTTO` su `contatto` |
| `soggetti-e-ruoli-anagrafici` | guida indietro | «Nasce con un verbo» e «Come nasce una specializzazione»: la regola di D-SO-4. «Contatti, indirizzi e conti: due livelli»: i tre oggetti col loro livello, raggruppati sotto soggetto e ruoli, rimando al §4.3 |
| `automazione-db`, `risorse-umane-e-accessi` | coerente | — |
| `_indirizzi-obbligatori` | coerente | Consigliata, dopo la riga 104: chi crea il titolare deve poter scrivere gli indirizzi |
| `_indirizzo-libero-o-dettaglio`, `_tipo-indirizzo-ammesso`, `_contatto-predefinito` | coerente | — |
| `frontend-standards` §«Drawer autonomo vs drawer figlio puro» (fuori elenco, l'unico che dice «segue il padre») | indietro, al team BE/FE | Il drawer degli indirizzi e quello dei contatti passano da «figlio puro» ad «autonomo». `READONLY_MODELS` (`:4273`) |
| `catalogo-building-block-frontend` (`useAzioniSottoDrawerRuolo`, `:920`) | indietro, al team BE/FE | Il blocco spegne anche «Contatti» e «Indirizzi» |

Nessun documento è contraddetto: la §12 descriveva già questo sviluppo (decisione del 2026-09-05).

### 5.5 Decisioni per Tid (passo 3)

* ✅ **D-SO-10 — Padre e figlio nella stessa area?** (Tid, 2026-12-04: **(a)**). La matrice è un pannello per area. Il PSP (Pagamenti) è un
  ruolo, padre per D-SO-8 di indirizzo, contatto e conto bancario (Anagrafiche).
  * (a) **stessa area, imposta dalla FK** (`area_id` nelle due FK, §5.3): il PSP non è padre, e i figli si vedono
    sotto soggetto, cliente, fornitore e vettore. Spostare un oggetto d'area con relazioni scritte ferma il seed,
    e il raggruppamento si ripensa;
  * (b) aree diverse ammesse: il figlio compare anche nel pannello Pagamenti, sotto il PSP, ma il suo tetto resta
    quello di Anagrafiche. Il pannello di un'area mostrerebbe un livello che quell'area non governa.

  ✅ **Deciso (a).** D-SO-8 si legge «gli oggetti di ruolo a catalogo **della stessa area**».
* ✅ **D-SO-11 — Un livello solo?** (Tid, 2026-12-04: **sì**). Un figlio non è mai padre: la matrice ha due livelli, non un albero (§2).
  ✅ **Deciso: sì**, con un trigger sulla tabella delle relazioni che rifiuta un padre che è figlio e un figlio che è
  padre. Codice nuovo nel catalogo errori, pgTAP con i due casi costruiti.
* ✅ **D-SO-12 — Il padre restituisce figli bloccati?** (Tid, 2026-12-04: **(a)**). `GET soggetti/<id>/` (e il tool AI) porta contatti e
  indirizzi.
  * (a) **la rotta del padre omette i figli** che per l'operatore sono `BLOCCATO`, con la chiave vuota;
  * (b) li porta lo stesso: il blocco vale per il drawer ma non per la scheda, contro D-SO-1(b) («da qualunque
    porta»).

  ✅ **Deciso (a).** Lo stesso vale per `indirizzi_mancanti` del cambio di natura: con `indirizzo` bloccato il cambio
  che li chiede non si può fare, per D-SO-4.
* ✅ **D-SO-13 — La scelta dell'indirizzo in un altro dominio** (Tid, 2026-12-04: **(a)**). In vendite e magazzino l'operatore **sceglie** un
  indirizzo dell'anagrafica («Usa»), e lo snapshot lo fa il DB per conto del documento.
  * (a) **la scelta segue `LETTURA` su `indirizzo`**: con `LETTURA` si sceglie ma non si modifica, con `BLOCCATO`
    il selettore è spento. L'indirizzo di default del documento lo mette comunque il DB alla nascita
    (`fn_doc_indirizzo_default`), che è una scrittura del documento;
  * (b) la scelta segue solo l'oggetto del documento: per chi ha il documento, l'indirizzo bloccato resta visibile
    nel selettore.

  ✅ **Deciso (a)**, coerente con D-SO-12. Anche l'`email_suggerita` di `stato-accessi` (portale) si omette con
  `contatto` bloccato.
* ✅ **D-SO-14 — La forma del controllo di nascita (D-SO-4)** (Tid, 2026-12-04: **(a)**).
  * (a) **dichiarativa**: un attributo della view per metodo, per esempio
    `post_figli_scritti = (("anagrafiche","indirizzo"), ("anagrafiche","contatto"))`, che `ZeroERPPermission`
    controlla in `TUTTO`, e che leggono anche il presidio `_difetto` e il filtro dei tool AI. Vale **sempre**, anche
    quando il payload non porta figli, perché la nascita del soggetto scrive sempre il contatto e quella del ruolo la
    copia degli obbligatori. Fa eccezione la `PATCH soggetti/<id>/`, dove gli indirizzi si scrivono solo col cambio
    di natura: lì il controllo è condizionato, con lo stesso BB;
  * (b) un controllo nel corpo della view o del service, caso per caso.

  ✅ **Deciso (a)**: si vede dove sta, e il presidio lo può pretendere.
* ✅ **D-SO-15 — Il figlio con più padri nella matrice** (Tid, 2026-12-04: **(b)**). `indirizzo` ha quattro padri.
  * (a) **la riga si ripete sotto ogni padre**: è la stessa voce, una modifica si vede in tutte le copie, e i
    conteggi la contano una volta;
  * (b) una riga sola, dopo i padri, con l'etichetta «di: soggetto, cliente, fornitore, vettore».

  ✅ **Deciso (b).** È più semplice da leggere, non costringe a gestire copie della stessa voce e si innesta su
  `MatriceOverride` senza row-group. Il «raggruppamento» di D-SO-1 diventa «accanto ai padri, con i padri nominati».

### 5.6 I lavori, per lato (dopo il passo 3)

**DB** (passo 4, poi 6):
* passo 4: `config.area_model_relations` (§5.3), vuota, con i vincoli di D-SO-10 e il trigger di D-SO-11; i pgTAP
  con fixture costruite (padre e figlio fuori catalogo, riservato, area diversa, autoriferimento, doppione, secondo
  livello);
* passo 6: le righe `indirizzo` e `contatto` nel CSV del catalogo (area Anagrafiche, `riservato = f`), e il seed
  delle relazioni (§5.3);
* le guide del §5.4 di competenza DB (permessi, indirizzi, contatti, soggetti e ruoli, `_indirizzi-obbligatori`),
  nel giro che costruisce.

**BE** (passo 5):
* `model_permission` `indirizzo` o `contatto` sulle 15 rotte del §1;
* il controllo di nascita (D-SO-14) sulle sette rotte del §5.1 (b), più il BB «livello su un oggetto» (regola del 2:
  nascite e `PATCH`);
* le omissioni di D-SO-12 e D-SO-13 (`SoggettiDetailView`, tool AI, `stato-accessi`);
* la lookup con i `padri`;
* il presidio: due perimetri, il lookahead del `soggetto`, `_IN_ATTESA_DI_CATALOGO`, la lettura dell'attributo di
  D-SO-14 in `_difetto`;
* debito: il `DELETE` di `RuoloIndirizziDetailView` passa dal service;
* i ripieghi degli errori: `./manage-env.sh genera_error_policies`, perché il passo 4 ha aggiunto
  `E_OGGETTO_PADRE_E_FIGLIO` (TECNICO) al catalogo. Nessuna chiave i18n: lo vede solo chi carica il seed.

**FE** (passo 5):
* i due drawer su `useReadonlyMode`, con la scelta separata dalle scritture (D-SO-13);
* `READONLY_MODELS`;
* il `disabled` sul blocco per le voci di menu (`SoggettoDrawer`, `useAzioniSottoDrawerRuolo`);
* il «Salva» delle nascite (§5.2);
* la matrice coi padri (D-SO-15);
* la correzione di `ContiBancariDrawer` (§5.2);
* la fixture dell'utente nella spec;
* `frontend-standards` e il catalogo BB FE (§5.4).

**Limite noto**, da dire nelle guide: le scritture dei figli non passano da un verbo con guard (`anagrafiche` non è
sul verbo, residuo nel registro). Il livello lo applicano solo le rotte e i pulsanti.

### 5.7 Il passo 4, costruito (2026-12-11)

| File | Che cosa |
| --- | --- |
| `00_schema/config/20261211-01` | `UNIQUE (app_label, model_name, riservato, area_id)` sul catalogo, bersaglio delle FK |
| `00_schema/config/20261211-02` | `config.area_model_relations`, vuota: due FK composite, `CHECK`, `UNIQUE` sulla coppia |
| `20_code/config/20261211-03` | il guard dei due livelli (D-SO-11), `E_OGGETTO_PADRE_E_FIGLIO` (TECNICO) |
| `90_end/20261211-04` | sola lettura per l'app, con le altre due sedi: il loop `20260205-41` e `provision_zeroerp.sql` |
| CSV | `codici_errore`, `messaggi_errore` (id 1660), `fk_index_policy` (le due FK `SENZA_INDICE`) |
| pgTAP | `config/test-area-model-relations-v1` (21 casi, fixture costruite); `config/test-porta-override-permessi-v1`, caso 3 su sei tabelle |
| Doc | pagine `manual/` della tabella e del guard, `area_model_overrides`, guida dei permessi §4.3 |

**Due differenze dalla proposta del §5.3:**

* `riservato` e `area_id` sono **una colonna sola ciascuna**, comune alle due FK, e non una per il padre e una per il
  figlio. Le regole non cambiano: «stessa area» diventa la forma della riga, e non serve un confronto fra due colonne.
  ⚠️ Per il seed del passo 6: il CSV porta **cinque** colonne, le quattro della chiave e `area_id`.
* La tabella ha un `id` tecnico, come il catalogo. Nel CSV non c'è.

**Provato** sullo scratch, in transazione annullata: 21 casi su 21; quattro mutanti (senza guard, senza l'esclusione
della riga stessa, senza un lato, FK senza area) fanno cadere i casi che li riguardano; 22 presidi trasversali senza
rossi nuovi, con le automazioni simulate. Su dbdev i CSV li ha caricati il mirror vero e il trigger di audit c'è.

**La sola lettura col ruolo dell'app**: sullo scratch non si prova, perché da proprietario i casi 4, 5, 6 e 8 di
`test-porta-override-permessi-v1` sono rossi per costruzione. ✅ Verde col runner su dbdev il 2026-12-11 (Tid).

**Guide** (§5.4): aggiornata la sola §4.3 dei permessi, con le relazioni. Le altre righe del §5.4 descrivono ciò che
fanno le rotte e i pulsanti, e si scrivono quando il passo 5 esiste: oggi direbbero il falso.

**Verificato** (`/verifica-db`, sessione nuova, 2026-12-11): nessun difetto nei quattro changeSet. Aggiunti la tabella allo
schema del §9 della guida dei permessi e, fra i lavori del BE, i ripieghi del codice nuovo (§5.6).

### 5.8 Il passo 5, costruito (2026-12-11)

**Al team DB (passo 6):**

1. Le righe `indirizzo` e `contatto` nel CSV del catalogo e il seed delle relazioni, come al §5.6. ⚠️ Nello stesso giro
   vanno tolte le due voci da `_IN_ATTESA_DI_CATALOGO` in `backend/apps/core/tests/test_catalogo_oggetti_rotte.py`: il
   presidio diventa rosso quando il CSV le ha. È un file del BE: si concorda chi lo tocca.
2. **`anagrafiche.fn_approva_iscrizione` chiede solo il livello sul cliente** (`fn_guard_livello(…, 'cliente', 'TUTTO')`),
   ma crea soggetto, contatto e indirizzi. Per D-SO-4 deve chiedere `TUTTO` anche su `indirizzo` e `contatto`. La rotta e
   il pulsante lo chiedono già, quindi oggi la differenza si vede solo chiamando il verbo fuori dall'applicazione.

**Il censimento delle nascite, riaperto.** Alle sette rotte del §5.1 (b) se ne aggiunge una, `POST iscrizioni/<id>/approva/`.
Le rotte pubbliche `api/v1/auth/iscrizione/…` fanno nascere un soggetto senza un operatore: non c'è un livello da
chiedere. Il presidio tiene il registro delle nascite (`_NASCITE`) e pretende la dichiarazione su ciascuna.

| Lato | Che cosa |
| --- | --- |
| BE, le porte | `model_permission` `indirizzo` / `contatto` sulle rotte dei figli, del soggetto e del ruolo |
| BE, le nascite | `<metodo>_figli_scritti` su `ZeroERPPermission` (D-SO-14): 403 `E_PERMESSO_NEGATO`. Assegnare un ruolo chiede il solo indirizzo, perché non scrive contatti. `PATCH soggetti/<id>/` lo chiede quando porta indirizzi |
| BE, i BB | `oggetto_concede`, `richiedi_livello_oggetto`, `oggetti_bloccati` in `core/api/permissions.py`; gli oggetti in `anagrafiche/oggetti_permesso.py` |
| BE, le omissioni | scheda del soggetto (rotta e tool AI), `indirizzi_mancanti` del cambio di natura, `email_suggerita` di `stato-accessi` |
| BE, il resto | `padri` nella lookup degli oggetti; il `DELETE` dell'indirizzo del ruolo passa dal service; policy degli errori rigenerate |
| FE, i drawer | indirizzi e contatti con lo scope proprio; la scelta «Usa» separata dalle scritture; con `BLOCCATO` la lista non si chiede |
| FE, chi li apre | BB `useFigliSoggetto`: voci, badge e pulsanti spenti **col motivo**; «Salva» delle nascite e «Approva» spenti col motivo; «Scegli» del magazzino |
| FE, la matrice | il figlio ha una riga sola, dopo i padri, con «di: …» (D-SO-15) |

**Due cose oltre la lettera delle decisioni:**

* la scheda del soggetto omette anche i **conti bancari** bloccati: D-SO-12 nomina contatti e indirizzi, ma il conto ha lo
  stesso livello proprio e usciva dalla stessa rotta;
* `SoggettoPreviewBadges` azzerava tutti i conteggi se una sola delle tre letture falliva: ora ognuna va per conto suo.

**Difetto corretto:** `ContiBancariDrawer` leggeva il blocco del padre invece del proprio (§5.2). Lo stesso errore era nel
template di `frontend-standards`, da cui era stato copiato.

**Che cosa vede l'operatore finché manca il passo 6:** senza le righe a catalogo `indirizzo` e `contatto` valgono come
l'area Anagrafiche. Chi non ha un livello suo sul soggetto, e crea solo ruoli di Anagrafiche, non vede differenze. Due
casi cambiano da subito, e discendono dalle decisioni (corretto dalla `/verifica` del 2026-12-11: qui c'era scritto
«niente di diverso»):

* **un livello proprio su `soggetto`** non vale più per i suoi contatti e indirizzi, che prima chiedevano `soggetto` e
  ora seguono l'area (D-SO-1 (b), il padre non limita). Con l'area in `TUTTO` e il soggetto in `LETTURA`, i recapiti
  del soggetto ora si scrivono; con il soggetto `BLOCCATO`, le loro rotte ora rispondono;
* **creare un PSP** chiede anche `TUTTO` su `indirizzo` e `contatto`, cioè sull'area Anagrafiche (D-SO-4 (a)): chi ha
  `TUTTO` solo su Pagamenti non lo crea più.

Il conto bancario è già a catalogo, e le sue regole valgono da subito.

✅ **D-SO-16 — La scelta «Usa» si controlla anche nel backend** (Tid, 2026-12-11: **(a)**). Emersa dalla `/verifica`:
D-SO-13 (a) spegneva il selettore solo a video, e il `POST …/indirizzi/` dei cinque documenti di vendita chiedeva il
solo livello del documento. Ora, con `origine_indirizzo_id` nel corpo, la factory comune
(`indirizzi_documento_views.py`) chiede `LETTURA` su `indirizzo`, altrimenti 403 `E_PERMESSO_NEGATO`. L'una-tantum non
lo chiede: i dati li porta chi chiama. Scartata la (b), il solo pulsante con il limite scritto nella guida.

**Estesa al magazzino** (Tid, 2026-12-11): `POST` e `PATCH` di `magazzini/` chiedono la stessa `LETTURA` quando il corpo
porta `indirizzo_dettaglio_id` (`views_anagrafiche.py`). Il corpo porta il civico, che è stradario, ma il gesto è la
stessa scelta. ⚠️ Per crearne uno l'indirizzo è obbligatorio: finché `indirizzo` non è a catalogo vale l'area
Anagrafiche, quindi chi ha il solo Magazzino, con Anagrafiche `BLOCCATO`, non crea magazzini. A video era già così.

**Limite noto.** Il livello lo applicano le rotte e i pulsanti (§5.6). Con l'indirizzo `BLOCCATO` lo schermo non può
dire quali indirizzi mancano a un cambio di natura: lo rifiuta il DB al salvataggio.

**Guide e note** (§5.4): tutte le righe «guida indietro» sono aggiornate, più `architettura-multi-face-auth` §8.2 (chi
approva un'iscrizione), `api.md` e i manuali delle API toccate. `_identificativo-fiscale`, uscita dall'ultimo giro di
`guide_coinvolte.py`, è coerente: parla dei campi fiscali del soggetto, che restano sotto il livello del soggetto.

**Provato:**

* backend: 1442 test di `anagrafiche` (API e service), `core` (API e presidio), `portale` (service) e assistente AI, verdi;
  sul DB vero, `anagrafiche.tests.db`, `portale.tests.db` e gli override per oggetto, verdi; mypy senza rilievi;
* frontend: 482 test di `anagrafiche`, `amministrazione`, `magazzino` e `vendite/_shared`, verdi; lint e guard puliti;
* ⚠️ **non provato a video**, e non provabile per intero prima del passo 6: un livello su `indirizzo` o `contatto` oggi non
  si può assegnare. Va nel passo 7.

### 5.9 Il passo 6, costruito (2026-12-11)

| File | Che cosa |
| --- | --- |
| `80_data/sql/config/area_model_overrides.csv` | `anagrafiche.contatto` e `anagrafiche.indirizzo`, area Anagrafiche, non riservati. Le carica il mirror che c'è (`20260928-03`) |
| `80_data/sql/config/area_model_relations.csv` | nuovo: 12 relazioni, i tre figli sotto `soggetto`, `cliente`, `fornitore` e `vettore` |
| `80_data/changelog/20261211-08` | il mirror delle relazioni, a chiave naturale. Gira dopo quello del catalogo |
| `20_code/anagrafiche/20261211-09` | `fn_approva_iscrizione` chiede `TUTTO` anche su `indirizzo` e `contatto` |
| pgTAP | `anagrafiche/test-iscrizione-v1` (casi 53 … 55), `config/test-catalogo-oggetti-override-v1` (13), `config/test-area-model-relations-v1` (22) |
| Doc | guida dei permessi §4.3 e §12, `architettura-multi-face-auth` §8.2, le pagine `manual/` delle relazioni e di `vw_iscrizioni_azioni` |

**Il livello nel verbo vale sempre**, anche quando la domanda aggancia un soggetto che c'è già: è la regola di D-SO-14, e
la rotta fa lo stesso. Il **rifiuto** resta al solo cliente, perché non fa nascere niente. La conferma col token non ha un
operatore, quindi nessun livello.

**Gli altri verbi con guard** (censiti il 2026-12-11, `fn_guard_livello` nei corpi): nessun altro fa nascere indirizzi o
contatti. `fn_verifica_soggetto` scrive solo il segno `da_verificare`.

**Provato** sullo scratch, in transazione annullata, coi due mirror simulati dal CSV: 15 pgTAP senza rossi. Senza il guard
su `indirizzo` cade il caso 53, senza quello su `contatto` il 54; i casi che li seguono cadono di conseguenza, perché la
domanda risulta già approvata. Il render offline del caricatore vero dà 31 righe di catalogo e 12 relazioni.

**Applicato** il 2026-12-11 alle 17:28 su dbdev e scratch: il caricatore vero ha portato `indirizzo` e `contatto` a catalogo
e le 12 relazioni, e il corpo vivo di `fn_approva_iscrizione` è quello del changeSet, su tutti e due.

**Verificato** (`/verifica-db`, sessione nuova, 2026-12-11): nessun difetto nei due changeSet né nei CSV. Corretti tre
testi che il verbo aveva superato: `gestione-degli-indirizzi` e `gestione-dei-contatti` (il livello nel database lo chiede
ora l'approvazione) e `api_iscrizioni_operatore` («lo controlla il backend, non il verbo»). I tre pgTAP sono verdi col
runner su dbdev (Tid, 2026-12-11).

**Guide verificate** per il passo 6 (`scripts/guide_coinvolte.py`, 2026-12-11; contano quelle che parlano del catalogo degli
oggetti o dell'approvazione): `architettura-permessi-e-autorizzazioni`, `architettura-multi-face-auth`,
`gestione-degli-indirizzi`, `gestione-dei-contatti` erano indietro, aggiornate; `risorse-umane-e-accessi`,
`soggetti-e-ruoli-anagrafici`, `_copia-indirizzo` coerenti. Le altre dell'elenco escono per oggetti che il passo non tocca.

**A Tid (6-bis):** ✅ fatto il 2026-12-11: il runner, la pagina di `fn_approva_iscrizione` rigenerata, il commit. Il `ci_apply`
non serve: nessuna tabella, trigger o privilegio nuovo.

**Al team BE/FE (6-ter):**

1. In `backend/apps/core/tests/test_catalogo_oggetti_rotte.py` togliere `("anagrafiche", "indirizzo")` e
   `("anagrafiche", "contatto")` da `_IN_ATTESA_DI_CATALOGO`. ⚠️ Il CSV cambia per primo: da quel momento
   `test_il_registro_in_attesa_non_ha_righe_gia_a_catalogo` è rosso, finché le due righe non escono. È un rosso atteso.
2. Tre commenti indietro, nello stesso giro: `backend/apps/anagrafiche/db/iscrizioni_operatore_repository.py` (testata, «Chi
   può decidere») e `test_catalogo_oggetti_rotte.py` (perimetro `cliente`, la riga delle iscrizioni) dicono che i verbi
   chiedono il solo cliente: `fn_approva_iscrizione` chiede anche `indirizzo` e `contatto`. In
   `frontend/src/core/constants.js` il commento di `CONTATTO` mette il PSP fra i padri: nelle relazioni non c'è (D-SO-10).
3. La prova a video, ora che il livello si può assegnare: `indirizzo` e `contatto` nella matrice, dopo i padri e con
   «di: …»; `BLOCCATO` e `LETTURA` sul figlio con `TUTTO` sul cliente (schede, nascite, «Approva», la scelta «Usa»).

Guide del §5.4: la riga «Indirizzi e contatti a catalogo» è uscita dalle evoluzioni (§12 della guida dei permessi), perché è
fatta.

### 5.10 Il passo 6-ter, e la prova a video (2026-12-11)

**Fatto** (le richieste 1 e 2 del §5.9):

* `_IN_ATTESA_DI_CATALOGO` è vuoto: nessun oggetto in attesa. Il presidio `test_catalogo_oggetti_rotte` è verde (9 test);
* corretti i commenti di `iscrizioni_operatore_repository.py`, `test_catalogo_oggetti_rotte.py` e `constants.js`.

**La catena, provata sul DB vero** (dbdev, da `zeroerp_app`, in transazione annullata, con azienda, operatore e cliente
costruiti). L'operatore ha `TUTTO` su Anagrafiche e sul cliente; i livelli su `indirizzo` e `contatto` li scrive il verbo
del SUPER_ADMIN; le rotte sono chiamate nel processo, senza middleware né browser.

| Livello del figlio | Scheda del soggetto | Lettura del figlio (soggetto e ruolo) | Scrittura del figlio | Nascita di cliente e soggetto, «Approva» | `fn_guard_livello` in `TUTTO` |
| --- | --- | --- | --- | --- | --- |
| `TUTTO` su tutti e due | li porta | 200 | permessa | permessa | passa |
| `LETTURA` su tutti e due | li porta | 200 | 403 | 403 `E_PERMESSO_NEGATO` | rifiuta |
| `BLOCCATO` su uno solo | omette quello, porta l'altro | 403 su quello, 200 sull'altro | 403 su quello, permessa sull'altro | 403 `E_PERMESSO_NEGATO` | rifiuta quello |
| `BLOCCATO` su tutti e due | omette tutti e due | 403 | 403 | 403 `E_PERMESSO_NEGATO` | rifiuta |

La `PATCH` del soggetto che porta indirizzi è un 403 quando `indirizzo` non è `TUTTO`. ⚠️ «Permessa» vuol dire che la
chiamata supera il permesso: la scrittura non è stata eseguita. Non provati qui: la scelta «Usa» di vendite e magazzino
e l'`email_suggerita`, che hanno i loro test.

**Il copione a video (Tid).** Serve un operatore di prova che non sia SUPER_ADMIN (per lui vale sempre `TUTTO`), con
`TUTTO` su Anagrafiche, Vendite e Magazzino. I livelli si cambiano nella scheda dei permessi dell'operatore; dopo ogni
cambio si ricarica la pagina con l'operatore di prova.

1. **La matrice**, area Anagrafiche. `indirizzo`, `contatto` e `conto_bancario` hanno una riga sola ciascuno, dopo i padri,
   con «di: …» e i quattro padri (cliente, fornitore, soggetto, vettore). Il livello si salva e resta alla riapertura.
2. **`indirizzo` in `LETTURA`**, cliente in `TUTTO`:
   * gli indirizzi del cliente si aprono, senza aggiungere, modificare né eliminare;
   * in un documento di vendita l'indirizzo si sceglie ancora («Usa»), e in un magazzino anche;
   * in un cliente e in un soggetto nuovi il «Salva» è spento, col motivo «Serve il permesso di scrittura anche su: …»;
   * in una domanda d'iscrizione «Approva» è spento con lo stesso motivo (lista e dettaglio), «Rifiuta» no.
3. **`indirizzo` in `BLOCCATO`**, cliente in `TUTTO`:
   * nella scheda del soggetto, nelle voci di menu e nei badge gli indirizzi sono spenti, col motivo «…: accesso bloccato per
     il tuo utente.»; i contatti restano aperti, coi loro conteggi;
   * nel magazzino la scelta dell'indirizzo è spenta, col motivo.
4. **`contatto` in `BLOCCATO`**, `indirizzo` in `TUTTO`: lo stesso, a parti invertite.
5. **`conto_bancario` in `BLOCCATO`**: il drawer dei conti non mostra dati (il difetto corretto al passo 5).
6. **Il ritorno**: tolti i livelli, tutto torna scrivibile.

**Corretto nello stesso giro** (Tid, 2026-12-11), emerso dalla prova della catena. Con un reparto senza profilo sull'area, ogni
403 per livello insufficiente usciva `E_REPARTO_SENZA_PROFILO`, anche quando il livello veniva da un'eccezione personale
(sull'oggetto, con l'area concessa, oppure sull'area stessa). Ora quel codice esce solo se l'area non l'ha configurata nessuno, né
col profilo né con un'eccezione valida; negli altri casi è il diniego generico. `PermissionResolver.area_configurata` prende il
posto di `has_profilo_applicabile_per_area`; i quattro casi sono in `core/tests/db/test_area_configurata_db.py`. Aggiornati i
manuali `permissions_resolver`, `zeroerp_permission`, `error-handling-api` e `fn_get_profili_accesso_applicabili`. Guide
(`guide_coinvolte.py`): `architettura-permessi-e-autorizzazioni`, `risorse-umane-e-accessi` e `architettura-multi-face-auth` coerenti,
nessuna descrive il messaggio del diniego.

### 5.11 La prova a video, primo rilievo: il livello cambiato a sessione aperta (2026-12-12)

**Il fatto** (Tid, operatore `pochi`, copione punto 2). In «Nuovo cliente» il «Salva» era acceso con `indirizzo` in `LETTURA`;
il `POST anagrafiche/clienti/` è tornato 403 `E_PERMESSO_NEGATO` (`figlio_non_scrivibile`), a dati già tutti caricati.

**La causa non è il drawer.** Il DB risponde giusto (`fn_get_user_object_permissions_map`: `anagrafiche.indirizzo = LETTURA`), e
`ClienteDrawer` spegne il «Salva» con `nascita.motivoPermesso`. Ma il frontend legge i livelli **una volta**, dal profilo di `/me/`,
e il livello è stato cambiato **dopo** l'ultima lettura, senza ricaricare la pagina (UTC, da `dbops.request_log` e dalla riga
dell'eccezione): ultimo `GET /me/` 09:52:50, eccezione su `indirizzo` scritta 09:59:30, `POST` rifiutato 10:05:12. Fino al 403 lo
schermo ha visto il livello dell'area, `TUTTO`.

**È un difetto del modello, non della prova**: un livello cambiato a sessione aperta lo vede il backend subito, lo schermo solo
al ricaricamento. Vale per ogni pulsante che si spegne su un livello, non solo per le nascite. Lo stesso problema, per gli
obblighi della credenziale, è già risolto: al 403 dell'obbligo `api.js` rilegge il profilo (`portaAllObbligo`).

✅ **D-SO-17 — Lo schermo e il livello cambiato a sessione aperta** (Tid, 2026-12-12: **(a) + (b) + (c)**).

* (a) **al 403 di un livello il frontend rilegge il profilo**, prima di consegnare l'errore al gesto: il drawer resta aperto
  coi dati, e il «Salva» si spegne col motivo;
* (b) **lo rilegge all'apertura di una nascita** e quando la pagina torna in primo piano;
* (c) **chi non può far nascere non comincia**: il «Nuovo» delle liste e il «Crea nuovo» della ricerca del soggetto sono
  spenti, col motivo;
* (d) scartata: lasciar nascere il cliente senza scrivere gli indirizzi a chi non li scrive. Revocava D-SO-4 (a) del
  2026-12-04, e la nascita del ruolo copia comunque gli indirizzi obbligatori.

**Costruito** (2026-12-12, solo FE: il backend applicava già il livello):

| Dove | Che cosa |
| --- | --- |
| `stores/auth.js` | `aggiornaPermessi()`: rilegge `/core/me/` (solo il profilo: lingua, tema e preferiti restano del login), una alla volta; fallita, lascia il profilo di prima. Ascolta `visibilitychange` e `focus`, non più di una rilettura ogni 10 secondi. `fetchProfile` e lei leggono da una sede sola, `leggiProfilo` |
| `core/api.js` | al 403 `E_PERMESSO_NEGATO` o `E_REPARTO_SENZA_PROFILO` rilegge i permessi, poi consegna l'errore. Gli altri 403 no |
| `useListaConfigurabilePage` | l'opzione `newMotivo`: il «Nuovo» resta, spento, col motivo nel tooltip |
| liste di clienti, fornitori, soggetti, specializzazioni (vettori, PSP) | `newMotivo: motivoNascita` |
| `SoggettoResolver` | «Crea nuovo» spento col motivo; all'apertura rilegge i permessi |
| `useFigliSoggetto` | `aggiornaPermessi()`, chiamata da `useNascitaRuolo.avvia`, `SoggettoDrawer` in creazione e `SoggettoResolver` |
| `test/permessi.js` | coi livelli fissati dal test la rilettura non legge niente: con `core/api` finto avrebbe adottato la risposta finta |

**Provato:** 269 test vitest dei moduli toccati e dei loro consumatori, verdi; nuovi i casi 15-16 di `stores/auth.spec.js`,
il 5 di `core/api.spec.js`, il 7 di `useListaConfigurabilePage.spec.js` e il 5 di `useFigliSoggetto.spec.js`. Lint e guard
puliti. ⚠️ Non provato a video.

**Guide** (`guide_coinvolte.py`, 2026-12-12): `architettura-permessi-e-autorizzazioni` §3 e `soggetti-e-ruoli-anagrafici`
(la nascita) erano indietro, aggiornate; catalogo BB FE aggiornato (`useAuthStore`, `api`, `useListaConfigurabilePage`,
`useFigliSoggetto`, `SoggettoResolver`), l'indice non cambia. `gestione-degli-indirizzi` e `gestione-dei-contatti` coerenti:
dicono che il livello lo applicano backend e pulsanti, non quando lo schermo lo rilegge.

**Il copione, punto 7** (Tid). Con l'operatore di prova collegato e la sua pagina aperta sulla lista clienti:

1. da un'altra finestra, `indirizzo` in `LETTURA`;
2. tornati alla pagina dell'operatore, senza ricaricare: il «Nuovo» dei clienti è spento, col motivo nel tooltip;
3. riportato `indirizzo` in `TUTTO` e tornati alla pagina: il «Nuovo» si riaccende;
4. con la pagina già su «Nuovo cliente» e il livello tolto da un'altra finestra: il «Salva» prende il 403 una volta,
   e subito dopo è spento col motivo, coi dati ancora nel drawer.

### 5.12 Il passo 7: la verifica del ritorno BE/FE e la chiusura (sessione DB, 2026-12-12)

**La prova a video** (Tid, 2026-12-12): fatta col copione del §5.10 e col punto 7 del §5.11, dopo i correttivi di
D-SO-17. Esito riferito da Tid: passata.

**Il 6-ter** (`a928bef23`), letto contro le richieste del §5.9: nessun difetto. `_IN_ATTESA_DI_CATALOGO` è vuoto, i tre
commenti dicono ciò che fanno i verbi e le relazioni. `PermissionResolver.area_configurata` legge le stesse due fonti dei
passi 3 e 4 di `script.fn_resolve_livello_area` (l'eccezione d'area valida alla data operativa, poi l'ereditato di
`fn_get_permessi_ereditati_aree`), e decide solo il messaggio del diniego, mai il livello.

**D-SO-17** (`9b82f040e`): solo frontend, nessuna richiesta al DB. Il backend restava la porta; lo schermo ora rilegge il
profilo al 403 di un livello, all'apertura di una nascita e al ritorno in primo piano. Un punto guardato: la rilettura
aspetta la sua stessa chiamata se `/core/me/` rispondesse con un 403 di livello. Non può, per costruzione: la rotta è
`skip_area_check` e `ogni_veste`, senza `model_permission`. Se un giorno `/me/` prendesse un livello, la rilettura si
fermerebbe su sé stessa.

**Il residuo, e perché non apre un brief:**

* il `DELETE` dell'indirizzo del ruolo che saltava il service (§5.1) è chiuso al passo 5;
* il limite noto, le scritture dei figli che non passano da un verbo con guard (§5.6), è il residuo «`anagrafiche` sul
  verbo» del registro dei residui aperti (revisione di `anagrafiche`), e le guide lo dicono già;
* nessuna decisione aperta.

**La suite intera** alla chiusura: i pgTAP li lancia Tid prima del commit; Django e vitest li fa girare la CI del commit.

**Archiviato** il 2026-12-12 in `work-done/2026/`, coi rimandi corretti (`PROJECT_CONTEXT`, `mappa-concentrica`, il suo
changelog, `permessi-e-autorizzazioni-v3`).
