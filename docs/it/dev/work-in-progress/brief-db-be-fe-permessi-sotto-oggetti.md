# Brief DB · BE · FE — Il permesso sul sotto-oggetto

## ⏭️ Chi riparte — aggiornato al 2026-12-04

**Riparte: Tid, con il via all'analisi** (aperto, non iniziato). D-SO-1 … D-SO-3 decise il
2026-12-04 (§3). Nasce dalla riscrittura di
[permessi-e-autorizzazioni-v3](../work-done/2026/permessi-e-autorizzazioni-v3.md), dormiente dal
2026-04-22 e archiviato il 2026-12-02: di quel documento resta vivo solo ciò che sta qui.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | Il via all'analisi | — | — |
| 2 | sessione DB + backend | L'analisi: le porte di `indirizzi_soggetti`, `indirizzi` e `contatti` (rotte, drawer, eventuali verbi), i padri di ciascuno nel modello, guide con esito | §4 | 1 |
| 3 | Tid | Le decisioni dell'analisi; il via al giro e il range | — | 2 |
| 4 | sessione DB | La tabella delle relazioni padre/figlio con il seed, pgTAP | §4 | 3 |
| 5 | team BE/FE | Le rotte con `model_permission`, la lookup degli oggetti con il padre, il drawer figlio con scope proprio, il padre/figlio nella matrice | §4 | 4 |
| 6 | sessione DB | Il sotto-oggetto entra a catalogo (CSV), per ultimo | §4 | 5 |
| 7 | sessione DB | Verifica del ritorno BE/FE; archiviazione | — | 6 |

**Decisioni aperte di Tid:** nessuna (resta il via, passo 1).
**Da committare:** l'aggiornamento del 2026-12-04 (questo brief, la §12 della guida).

> **Chi scrive:** sessione backend (`dev/backend-tid`), 2026-12-02. **A chi:** Tid; poi team DB e team BE/FE.
>
> **Brief vicini verificati** (2026-12-02, ricerca su `area_model_overrides`, `sotto-oggett`,
> `model_permission`, `fn_guard_livello`, `user_override_oggetti` in `work-in-progress/`):
>
> * [brief-db-accessi-area-clienti](brief-db-accessi-area-clienti.md): usa `fn_guard_livello` su `cliente` per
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

---

## 1. Il bisogno

Oggi un oggetto a catalogo è **piatto**: un override vale sull'oggetto ovunque compaia, con il tetto
della sua area (guida §3). Non si può dire «TUTTO sul cliente, BLOCCATO sugli indirizzi del cliente»,
perché indirizzi e contatti non sono a catalogo e il loro drawer eredita lo stato di chi lo apre.

Fatto al 2026-12-02: `IndirizziSoggettoDrawer` e `ContattiSoggettoDrawer` leggono il readonly con
`useInjectReadonly` (ereditano). `IndirizziSoggettoDrawer` si apre da `SoggettoDrawer`,
`SottoDrawerRuolo` (cliente, fornitore…), `SoggettiView`, `SoggettoPreviewBadges`, `MagazzinoDrawer`
e `DocumentoIndirizziDrawer` (vendite). Le scritture di indirizzi e contatti non passano da un verbo
DB con guard.

Fatto al 2026-12-04 (struttura, dalla doc auto-generata e dal codice):

* **Gli indirizzi sono due tabelle**, non un oggetto: `anagrafiche.indirizzi_soggetti` è del soggetto
  (`soggetto_id NOT NULL`), `anagrafiche.indirizzi` è del ruolo (`soggetto_ruolo_id NOT NULL`: cliente,
  fornitore…). `anagrafiche.contatti` è del soggetto (`soggetto_id NOT NULL`) e, se valorizzato, anche
  del ruolo (`soggetto_ruolo_id` nullable). `IndirizziSoggettoDrawer` lavora su tutte e due le tabelle
  di indirizzi.
* **Le rotte degli indirizzi dichiarano la sola area**: `IndirizziView`, `IndirizziDetailView`,
  `IndirizziCheckDuplicatoView` (`anagrafiche/api/views_indirizzi.py`) hanno `area_funzionale =
  "anagrafiche"` senza `model_permission`, come le rotte dei contatti del ruolo (§4).
* ⚠️ Le «porte» da cui un figlio si apre (sopra: soggetto, ruolo, magazzino, documento) **non sono i
  suoi padri**: con D-SO-1(b) il padre è quello del modello (la FK), e i drawer sono solo vie d'accesso.

## 2. Ciò che è già deciso e non si riapre

* **Il tetto d'area** (chiuso il 2026-10-04,
  [brief-db-permessi-tetto-area](../work-done/2026/brief-db-permessi-tetto-area.md)): un permesso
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
  ⚠️ La seconda metà della domanda (per un figlio aperto da un'altra area, il permesso di `anagrafiche`
  o del padre) è chiusa da D-SO-1(b): vale l'oggetto con il tetto della sua area, da qualunque area lo
  si apra.

## 4. I lavori, per lato

Si precisano con l'analisi (passo 2); qui c'è solo la mappa.

* **DB**: la tabella `config.area_model_relations` (D-SO-2), con il seed delle relazioni nel CSV, e i
  pgTAP; il catalogo per ultimo (passo 6). La catena di risoluzione (`fn_resolve_livello_oggetto`,
  `fn_get_user_object_permissions_map`, `fn_get_permessi_effettivi_oggetti`) non cambia (D-SO-1(b)).
* **BE**: `model_permission` su **tutte** le rotte che leggono o scrivono il sotto-oggetto, comprese
  le rotte degli indirizzi (§1); `GET /api/v1/amm-software/lookup/model-overrides/` con il padre.
  ⚠️ Rilevato il 2026-12-02 (verifica di brief-db-spegnimento-del-soggetto): le tre rotte dei contatti del
  ruolo (`RuoloContattiView`, `RuoloContattiDetailView`, `RuoloContattoPredefinitoView`, in
  `anagrafiche/api/views_contatti_ruolo.py`) dichiarano la sola `area_funzionale`, senza `model_permission`:
  oggi le decide il livello dell'area `anagrafiche`, e un'eccezione d'oggetto non conta. Le rotte del
  contatto del soggetto dichiarano `("anagrafiche", "soggetto")`. Con D-SO-1(b) ogni rotta dichiara
  l'oggetto che tocca (il contatto, non il soggetto né il ruolo). Il contatto è nel perimetro (D-SO-3):
  si scrive con il giro, non prima.
* **FE**: il drawer figlio passa da `useInjectReadonly` a `useReadonlyMode(area, oggetto)`; la matrice
  mostra il figlio sotto il padre.
