# Brief DB — Le liste figlie di un padre senza emittente: il cancello chiede una scelta che non serve

## ⏭️ Chi riparte — aggiornato al 2026-12-14

**✅ Chiuso e archiviato il 2026-12-14, senza lavoro DB. Riparte: nessuno.** Tid ha scelto la **strada B** (D-1,
§5): il segnale «il padre non ha un emittente suo» viaggia con la richiesta, e il catalogo non cambia. Scritto
dalla sessione BE/FE (§6) e collaudato a video da Tid lo stesso giorno (§7). Il nome dice «DB», ma il lavoro non
lo è stato.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ sessione BE/FE | Fatti, caso gemello, strade (2026-12-14) | §1-§4 | — |
| 2 | ✅ Tid | D-1: strada B (2026-12-14) | §5 | — |
| 3 | ✅ sessione BE/FE | La strada B, backend e frontend (2026-12-14) | §6 | — |
| 4 | ✅ Tid | Collaudo a video: il cancello sul preset e sulle versioni di uno standard, la lista degli step, la sola lettura (2026-12-14) | §7 | — |

**Decisioni aperte di Tid:** nessuna. **Committato:** no, è da committare insieme a R-C1/R-C2 sul branch BE
(`dev/backend-tid`).

**Guide verificate** (`scripts/guide_coinvolte.py --oggetti ui.lista_definizione
documenti.template_documenti_versioni pratiche.workflow_definizioni`, 2026-12-14):

* `configurazione-liste` (§«Il verso opposto: la lista senza perimetro»): **coerente con lo stato di oggi**.
  Dice che le righe «di sistema» con l'emittente vuoto (preset, modelli standard) non rendono globale una lista.
  Esclude quindi la via `perimetro_emittente = f` (§4) e deve accogliere la strada scelta;
* `gestione-pratiche`, `documenti-e-stampe`: descrivono il preset dei workflow e il template standard, non il
  cancello delle liste. Coerenti, non cambiano;
* `gestione-commesse`, `storicizzazione-tabelle`: citano gli oggetti per altro. Nessun esito.

---

## 1. I fatti (2026-12-14)

**Le liste.** Le sette liste figlie dell'editor dei workflow (`ui.lista_definizione` 120-126, da
`pratiche.definizione_step` a `pratiche.definizione_regole_generazione`) sono `multi_emittente = f`,
`perimetro_emittente = t`. Gli stessi flag li ha la lista 88 (`documenti.template_versioni`), le versioni di un
modello documento.

**Il padre.** Le liste 120-126 sono figlie di un'edizione di workflow (`pratiche.workflow_definizioni`). Il
preset di sistema ha l'emittente vuoto, e le sue righe figlie non hanno emittente. La lista 88 è figlia di un
modello documento. Lo **standard** ha l'emittente vuoto.

**Il cancello.** `perimetro_emittente.richiede_scelta_emittente`
([perimetro_emittente.py](../../../../../backend/apps/core/services/perimetro_emittente.py)) risponde «sì,
chiedi l'emittente» quando valgono tutte e quattro le condizioni:

* la richiesta non fissa un emittente;
* la lista ha un perimetro;
* la lista non è certificata multi;
* lo scope dell'utente vede più di un emittente.

Lo calcola la config della lista (`GET ui/liste/<codice>/`, chiave `richiede_scelta_emittente`), che non conosce
il padre. Le liste 120-126 stanno su `AdminAPIView`, quindi l'endpoint dei dati non ha un cancello suo. Il
pannello del FE, però, legge quella chiave. La lista 88 invece è su `DomainAPIView`
(`ApiTemplateVersioniList`, `lista_emittente_param`), e lo stesso cancello sta anche sull'endpoint dei dati.

**Il FE.** Per un padre senza emittente il FE passa `PADRE_SENZA_EMITTENTE` (`useListaStoreCore`): legge senza
parametro, e il cancello decide come per una lista senza emittente esplicito.

* Le versioni dello standard lo fanno dal 2026-10-21 (`TemplateVersioniSection`, F-4 di
  `work-done/2026/brief-db-modelli-documento-standard.md`).
* L'editor dei workflow lo fa da R-C2 (`definizioneEditor.emittenteLista`).

## 2. Che cosa succede a video, e la correzione di R-C1-DB

Un super-admin su «Tutti» apre il preset di un workflow, oppure uno standard:

1. il pannello chiede di scegliere un'azienda;
2. ne sceglie una qualsiasi, e lo scope diventa di un emittente solo;
3. le righe compaiono: sono figlie del padre, che non ha emittente, e la scelta non le filtra.

Il collaudo del template standard l'ha provato e l'ha dato per **riuscito** il 2026-10-21 (§11.5.3, punto 3:
«anche da super admin su "Tutti" dopo aver scelto un'azienda»).

La formula di R-C1-DB nel piano, «non c'è un emittente da scegliere», è quindi **sbagliata**: un emittente da
scegliere c'è, ma la scelta non serve. Per chi guarda il preset, l'azienda scelta non c'entra niente con quello
che vede. Il difetto è di modello, non di funzionamento: la lista ha un perimetro, mentre questo padre no.

## 3. Che cosa non blocca

* Il collaudo C-4 si può fare anche oggi. Sul preset, da «Tutti», si sceglie un'azienda e si va avanti, come per
  lo standard.
* Su un'edizione **di un emittente** non cambia niente: il cancello chiede l'azienda, ed è giusto, perché le
  righe sono di quell'emittente.
* L'utente con un emittente solo non vede mai il cancello.

## 4. Le strade

Le due strade servono anche la lista 88, che ha la stessa forma: si sistemano insieme.

**A. Sul catalogo (DB).** Il catalogo dichiara che una lista è **figlia**, e che il perimetro lo prende dal
padre: se il padre non ha emittente, non c'è niente da scegliere. Servono:

* una colonna o un valore nuovo in `ui.lista_definizione`;
* il seed delle liste 88 e 120-126;
* il pgTAP del vincolo con `multi_emittente`.

Il catalogo, però, non conosce il padre di una richiesta. La config dovrebbe comunque ricevere «il padre non ha
emittente» dalla richiesta. Il DB, da solo, dice soltanto che la lista **può** avere un padre senza emittente.

**B. Sulla richiesta (BE/FE, niente DB).** La config della lista ha già un parametro che scioglie il cancello:
l'emittente esplicito, che fa uscire la funzione dal primo ramo. Le servirebbe un secondo segnale, «il padre
non ha un emittente suo». Il FE lo manderebbe con `PADRE_SENZA_EMITTENTE`, e `richiede_scelta_emittente`
avrebbe un ramo in più: *la richiesta dice che le righe non hanno emittente*. Come l'emittente esplicito, non è
un permesso: le righe che si vedono le decidono scope e RLS.

* **Contro:** chiunque può mandare il segnale anche su una lista di righe che un emittente ce l'hanno. Vedrebbe
  le righe di tutti gli emittenti del suo scope senza scegliere, cioè lo stesso effetto di un bollino spento.
  L'emittente esplicito ha già questa forma, e la guida la accetta (il bollino «non è un permesso»).
* **Pro:** non tocca il catalogo, e serve qualunque lista figlia futura senza un seed.
* Per la lista 88 il segnale va riconosciuto **anche** dal cancello dell'endpoint dei dati
  (`guard_lista_per_codice`), che risponde dalla stessa funzione.

**Esclusa: `perimetro_emittente = f` sulle otto liste.** Lo esclude la guida `configurazione-liste`: le righe
di sistema non rendono globale una lista. Su un'edizione di un emittente aprirebbe il cancello quando serve.

**Lasciare com'è** resta una scelta legittima: lo standard vive così dal 2026-10-21, e la sua guida non lo
segnala come un difetto.

## 5. Decisioni per Tid

**D-1. Quale strada.**

* **A**: il lavoro è DB, il seed delle otto liste più il BE della config.
* **B**: il lavoro è BE/FE, e questo brief va chiuso come «non DB». È la strada che consiglio: il fatto
  («questo padre non ha emittente») lo sa la richiesta, non il catalogo, e A lo deve far arrivare comunque
  dalla richiesta.
* **Lasciare com'è**: si chiude il brief e si toglie la riga 7 dal piano.

Qualunque strada si scelga, la sezione «Il verso opposto» di `configurazione-liste` riceve una riga sul padre
senza emittente.

**Decisa il 2026-12-14: strada B.**

## 6. Che cosa è stato scritto (2026-12-14)

**Backend**

| File | Cosa |
| --- | --- |
| `core/services/perimetro_emittente.py` | `PARAM_PADRE_SENZA_EMITTENTE`, `padre_senza_emittente_da_query` (un valore solo, e solo `1`), il quarto ramo di `richiede_scelta_emittente`, il parametro di `guard_lista_per_codice` |
| `core/api/base_views.py` | `lista_padre_senza_emittente_ammesso` (default `False`): il cancello dell'endpoint dei dati legge il segnale solo dalle view che lo dichiarano, e mai sul ramo dell'assistente AI |
| `ui/api/views.py`, `ui/services/ui_service.py` | la config di ogni lista legge il segnale (OpenAPI compreso) |
| `documenti/api/views.py` | `ApiTemplateVersioniList` dichiara il segnale ammesso |

Le liste 120-126 stanno su `AdminAPIView`, senza cancello sull'endpoint dei dati: a loro basta la config.

**Frontend**

| File | Cosa |
| --- | --- |
| `core/composables/useListaStoreCore.js` | `PARAM_PADRE_SENZA_EMITTENTE`; `paramsEmittente()` manda `padre_senza_emittente=1` per `PADRE_SENZA_EMITTENTE` |
| `core/api/ui-api.js` | `getListaConfig` traduce il simbolo nel segnale |
| `ListaConfigurabile.vue`, `DrawerTabLista.vue` | `emittenteEsplicito` accetta il simbolo |
| `ListaConFormInline.vue` | passa il simbolo alla config |
| `config/components/TemplateVersioniSection.vue` | lo standard passa il simbolo alla config |

**Prova.** Backend: i test del BB (19-21), della base view (12-13), del service della config e dell'endpoint
della config; giro dei moduli toccati verde, ruff verde. Frontend: `ui-api.spec` (2), `useListaStoreCore.spec`
(34), gli spec della shell, di `StepCanaliTab` e di `DefinizioneEditorView`; 65 file e 420 test verdi, eslint
verde. Tre mutazioni provate, ognuna presa: tolto il ramo del padre nel BB; il segnale letto anche dalle view che
non lo ammettono; lo store che non manda il segnale.

⚠️ **Revisione del 2026-12-14** (`/verifica`): il giro dei moduli toccati non comprendeva
`pratiche.tests.api.test_flussi_api`, che asserisce la chiamata a `guard_lista_per_codice` per intero ed era
rosso (manca `padre_senza_emittente=False`). Allineato. Suite completa del backend (8040 test, DB vero):
restano rossi solo oggetti che questo giro non tocca — i due presidi dei codici d'errore (tre codici
`E_*_IMMUTABILE` delle utility, DB avanti rispetto a git: non si rigenera) e `pagamenti.tests.db.test_rate_lista_db`
(`E_PERMESSO_NEGATO` da `script.fn_guard_azione`, rosso anche da solo).

⚠️ **Già così prima, non di questo giro:** `documenti.tests.services.test_documenti_repository.
test_list_templates_applies_emittente_scope_anyarray` cade quando gira **dopo**
`core.tests.api.test_base_view_perimetro_emittente`, e passa da solo. Provato anche con i file di questo giro
riportati a HEAD: fallisce allo stesso modo, quindi è un difetto di isolamento fra i due moduli.

**Guide.** `configurazione-liste`: aggiunta «La lista figlia di un padre senza emittente» (data in testa
2026-12-14). `documenti-e-stampe` §9 («un amministratore che vede più aziende sceglie l'azienda quando configura
o genera») parla della scrittura, non della lettura delle versioni: coerente. Manuale `api_ui_liste.md`: il
parametro nuovo. Cataloghi BB: `perimetro_emittente` (BE), `useListaStoreCore` e `ListaConFormInline` (FE),
indice BE rigenerato.

## 7. Il collaudo a video (2026-12-14)

Fatto da Tid, ✅ riuscito (punti 1, 2 e 5 del C-4 del piano):

* **il cancello**: da super-admin su «Tutti», il preset di un workflow e le versioni di uno standard si aprono
  senza chiedere l'azienda; un'edizione o un modello di un'azienda come prima;
* **la lista degli step**: il clic sceglie lo step, kebab, «Nuovo», ▲▼, eliminazione;
* **la sola lettura**: niente azioni, e il clic sceglie ancora lo step.

**Rinviati alla ripresa del cantiere pratiche** (decisione di Tid): i sei tab dei figli dello step e degli archi,
e il rientro nell'editor. Stanno in `work-in-progress/gestione-pratiche-come-procedere.md` §2 e riga 7 di «Chi
riparte»: sono lavoro del cantiere pratiche, non di questo brief.
