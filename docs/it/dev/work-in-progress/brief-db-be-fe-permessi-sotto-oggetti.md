# Brief DB · BE · FE — Il permesso sul sotto-oggetto

## ⏭️ Chi riparte — aggiornato al 2026-12-02

**Riparte: Tid, con le decisioni D-SO-1 … D-SO-3 e il via** (aperto, non iniziato). Nasce dalla
riscrittura di [permessi-e-autorizzazioni-v3](../work-done/2026/permessi-e-autorizzazioni-v3.md), dormiente
dal 2026-04-22 e archiviato il 2026-12-02: di quel documento resta vivo solo ciò che sta qui.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | D-SO-1 … D-SO-3; il via all'analisi | §3 | — |
| 2 | sessione DB + backend | L'analisi: le porte di `indirizzo` e `contatto` (rotte, drawer, eventuali verbi), i padri da cui ciascuno si apre, guide con esito | §4 | 1 |
| 3 | Tid | Le decisioni dell'analisi; il via al giro e il range | — | 2 |
| 4 | sessione DB | La struttura padre/figlio, la risoluzione con il padre, pgTAP | §4 | 3 |
| 5 | team BE/FE | Le rotte, la lookup degli oggetti con il padre, il drawer figlio con scope proprio, il padre/figlio nella matrice | §4 | 4 |
| 6 | sessione DB | Il sotto-oggetto entra a catalogo (CSV), per ultimo | §4 | 5 |
| 7 | sessione DB | Verifica del ritorno BE/FE; archiviazione | — | 6 |

**Decisioni aperte di Tid:** D-SO-1 … D-SO-3 (§3).
**Da committare:** questo brief, l'archiviazione della v3, la §12 della guida.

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

* **D-SO-1 — Gerarchia di permesso o solo di presentazione.**
  (a) *Permesso*: il livello del figlio è anche limitato da quello del padre (un tetto in più, sotto
  quello d'area); serve sapere da quale padre si arriva. (b) *Presentazione*: il figlio è un oggetto
  piatto come gli altri, col solo tetto d'area; il padre serve a raggrupparlo nella matrice.
  Con (a) la stessa rotta degli indirizzi risponde in modo diverso secondo il padre: rotte e drawer
  devono portare il contesto del padre.
* **D-SO-2 — Come si dichiara il legame.** (A) una colonna del padre su `config.area_model_overrides`:
  un padre solo per figlio. (B) una tabella di relazione `config.area_model_relations` (padre, figlio):
  più padri per figlio. Il modello ha già figli con più padri (§1).
* **D-SO-3 — Il perimetro del primo giro.** Quali sotto-oggetti: `anagrafiche.indirizzo`,
  `anagrafiche.contatto`, altri. E se, per un figlio che si apre anche da un'altra area (gli indirizzi
  del magazzino, quelli del documento), il permesso è quello di `anagrafiche` o del padre.

## 4. I lavori, per lato

Si precisano dopo D-SO-1 … D-SO-3; qui c'è solo la mappa.

* **DB**: la struttura scelta in D-SO-2, con il seed delle relazioni nel CSV del catalogo; con D-SO-1(a),
  la catena di risoluzione con il tetto del padre (oggi `fn_resolve_livello_oggetto`,
  `fn_get_user_object_permissions_map`, `fn_get_permessi_effettivi_oggetti`) e i pgTAP; il catalogo
  per ultimo (passo 6).
* **BE**: `model_permission` su **tutte** le rotte che leggono o scrivono il sotto-oggetto;
  `GET /api/v1/amm-software/lookup/model-overrides/` con il padre; `permessi-effettivi` dell'operatore
  con il padre, se D-SO-1(a).
  ⚠️ Rilevato il 2026-12-02 (verifica di brief-db-spegnimento-del-soggetto): le tre rotte dei contatti del
  ruolo (`RuoloContattiView`, `RuoloContattiDetailView`, `RuoloContattoPredefinitoView`, in
  `anagrafiche/api/views_contatti_ruolo.py`) dichiarano la sola `area_funzionale`, senza `model_permission`:
  oggi le decide il livello dell'area `anagrafiche`, e un'eccezione d'oggetto non conta. Le rotte del
  contatto del soggetto dichiarano `("anagrafiche", "soggetto")`. Quale oggetto dichiarare lo dice D-SO-2:
  non si scrive prima.
* **FE**: il drawer figlio passa da `useInjectReadonly` a `useReadonlyMode(area, oggetto)`; la matrice
  mostra il figlio sotto il padre.
