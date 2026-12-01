# Brief DB — Lo storico dei documenti parte dall'emissione

## ⏭️ Chi riparte — aggiornato al 2026-12-01

**Riparte: Tid**, con l'ok ad aprire un tema che tocca tutte le famiglie di documenti (D-E-0, regola di
`AGENTS.md`) e con le decisioni D-E-1 … D-E-3 (§4). Il brief è **aperto, non iniziato**: nessuno sviluppo, nessun
range di changeSet. Nasce alla chiusura di
[brief-db-storico-scrivibile-dall-app](../work-done/2026/brief-db-storico-scrivibile-dall-app.md) (giro 3, §5.3 e
R-5 di §5.8), per decisione di Tid del 2026-12-01.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | D-E-0: l'ok al tema su tutte le famiglie di documenti | §4 | — |
| 2 | team DB | L'analisi: il fatto della fattura (D-E-1), il censimento dei lettori lato DB, le guide | §3, §5 | 1 |
| 3 | Tid | D-E-1 … D-E-3 | §4 | 2 |
| 4 | team BE/FE | La richiesta: chi legge lo storico di un documento in bozza | §6 | 2 |
| 5 | team DB | Il giro: changeSet, pgTAP, prova sullo scratch, guida e nota | §5 | 3, 4, via di Tid e range |
| 6 | Tid | Apply, pgTAP col runner, doc rigenerata; commit, push e PR | — | 5 |
| 7 | team DB | Archiviazione in `work-done/` | — | 6 |

**Decisioni aperte di Tid:** D-E-0 … D-E-3.
**Da committare:** il rimando all'analisi critica del fratello (Brief vicini, 2026-12-01).

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-01. **A chi:** Tid e team DB.
>
> **Brief vicini verificati** (2026-12-01, ricerca su `storico`, `trgfn_storico_generic`, `storicizz` in
> `work-in-progress/`):
> * [brief-db-storico-continuo-versioni-e-tabelle](../work-done/2026/brief-db-storico-continuo-versioni-e-tabelle.md): il fratello,
>   nato insieme. Tocca lo stesso trigger (`script.trgfn_storico_generic`) per un'altra regola, «niente versione se
>   la riga non cambia». I due giri riscrivono la stessa funzione: chi parte secondo riparte dal corpo vivo del
>   primo, e l'ordine lo dice Tid. ⚠️ Dall'analisi critica del fratello (2026-12-01, §7.4 e §7.2): chi parte primo
>   scrive **una sola sezione di decisione** «si scrive una versione?», dopo i controlli del proprietario e del
>   registro e prima dello scope, e R-5 vi aggiunge un motivo. La regola di R-5 vale solo se nessun `BEFORE UPDATE`
>   modifica `NEW` dopo lo storico: il presidio lo porta il blocco A2 del giro del fratello. ⚠️ Superato il 2026-12-01: il fratello ha un giro C che porta lo storico ad `AFTER` (F-1 **b**, Tid); questo brief parte dopo quel giro, dal corpo vivo `AFTER`.
> * `integrazione-ai-sviluppo-v2`: un campo `ai_initiated` nelle tabelle `storico.*`, sviluppo futuro. Stesse
>   tabelle, altro tema.
> * Nessun altro brief aperto parla dello storico dei documenti.
>
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti`, 12 oggetti, 2026-12-01). Esito **preliminare**, da
> confermare all'analisi:
>
> | Guida o nota | Esito |
> | --- | --- |
> | `storicizzazione-tabelle` | **indietro**, ed è lo scopo del giro: dice «finché il trigger non legge la classe, le tabelle `E` si storicizzano come le `C`, bozza compresa». Si riscrive nel giro |
> | nota `dbzero/storico/_tabelle-storico` | **indietro** sullo stesso punto, si riscrive nel giro |
> | `modello-documento-di-vendita` | da rileggere: descrive `script.fn_doc_stato_modello`, che il giro usa e forse estende (D-E-2) |
> | `documenti-e-stampe`, nota `dbzero/acquisti/_dominio-acquisti` | da rileggere: le versioni dei template e i documenti d'acquisto entrano in classe E |
> | `automazione-db`, `audit-e-tracciabilita` | da rileggere: nominano il trigger e il registro |
> | `architettura-multi-face-auth`, `architettura-permessi-e-autorizzazioni`, `fatturazione`, `gestione-dei-pagamenti`, `integrazione-ai`, `sorgente-polimorfa`, `catasto-delle-istanze`, `generazione-cliente`, `gestione-degli-indirizzi`, `presidi-e-registri-del-debito` | trovate per tabella; nessuna frase sullo storico dei documenti: **coerenti** per assenza, da confermare |

## 0. Il piano da percorrere

**Le decisioni**
- [ ] D-E-0: l'ok al tema su tutte le famiglie (Tid)
- [ ] Il fatto della fattura: che cosa la pipeline riscrive su una fattura `EMESSA` di un lotto non definitivo (§3)
- [ ] D-E-1 … D-E-3 (Tid)

**Il giro**
- [ ] Il censimento dei lettori lato DB della garanzia che si ritira (§6)
- [ ] La richiesta al BE/FE e il suo esito (§6)
- [ ] Il via di Tid e il range dei changeSet
- [ ] I pgTAP rossi sui casi di R-5: emissione, ritorno in bozza, bozza → bozza, cancellazione, righe orfane
- [ ] ChangeSet e prova sullo scratch
- [ ] Guida `storicizzazione-tabelle` e nota `_tabelle-storico`
- [ ] Apply, pgTAP col runner, doc rigenerata (Tid); commit, push e PR
- [ ] Archiviazione

## 1. Il problema, sul modello

Lo storico risponde a «com'era prima che qualcuno lo cambiasse». Un documento in bozza non è ancora un fatto:
l'impiegato aggiunge e toglie righe, i totali si ricalcolano, una bozza di fattura il reset del lotto la cancella.
Conservarne ogni passaggio riempie l'archivio di lavoro, e confonde chi lo legge. Il documento conta da quando è
**emesso**, cioè da quando diventa un impegno verso il cliente o il fornitore.

Oggi il trigger dello storico non sa niente dello stato del documento: le tabelle in classe E si storicizzano come le
C, bozza compresa.

## 2. Le decisioni già prese

* **D-S-5** (Tid, 2026-11-27): i documenti generati dai lotti si storicizzano dall'emissione. La condizione la
  guarda il DB, dallo stato del documento, non da un flag scritto dall'app.
* **D-S-10** (Tid, 2026-11-27): vale per tutti i documenti, non solo per quelli dei lotti. La condizione è un
  attributo dello stato nel vocabolario, non un elenco di codici nel trigger.
* **R-5** (Tid, 2026-12-01): la regola del trigger.
  * **Si scrive se `OLD` o `NEW` è emesso.**
  * **Bozza → emesso**: si apre la prima versione con `NEW`, valida dal momento dell'emissione. La bozza non si
    salva.
  * **Emesso → bozza**, dove il modello lo ammette: si chiude la versione aperta, e non se ne apre una nuova. La
    riemissione ne apre una nuova; nel mezzo la storia ha un vuoto, il tempo passato in bozza.
  * **Bozza → bozza**: niente.
  * **Cancellazione di un emesso**: si scrive come in classe C. Oggi la ferma il guard «si cancella solo in
    bozza», ma la regola non si appoggia al guard.
  * **Le righe** seguono la loro testata. Quando la testata non si trova più (cancellazione in cascata), la riga
    **si scrive**: nel dubbio si conserva la prova.

## 3. Fatti di struttura (catalogo di dbdev, 2026-12-01)

* **Come scrive oggi il trigger** (`script.trgfn_storico_generic`, corpo vivo). All'`INSERT` non scrive niente. Al
  primo `UPDATE` salva `OLD` come versione «da sempre» (`valid_from` 1950-01-01, operazione 1) e apre `NEW`. Dopo,
  chiude e apre a ogni `UPDATE`; al `DELETE` chiude e apre `OLD` con operazione 3. Con R-5, sulle tabelle E la prima
  versione si apre all'emissione, con la sua data.
* **Il registro «tabella → colonna di stato → vocabolario» esiste**: è `script.fn_doc_stato_modello`, il BB del
  modello del documento. Copre dieci testate di `vendite`: preventivi, offerte, contratti, ordini, DDT, resi,
  commesse, fatture, lotti, versioni di listino.
* **L'attributo «emesso» esiste già, in negativo**: ogni vocabolario di quel BB ha la colonna `iniziale`, la bozza.
  «Emesso» = «lo stato non è quello iniziale», senza un attributo nuovo. ⚠️ Da verificare all'analisi, vocabolario
  per vocabolario, che dopo `iniziale` non ci sia un altro stato che è ancora lavoro.
* **Le tabelle in classe E nel registro** `config.storico_set_storicizza` sono 25:
  * dentro il BB (le testate) o figlie di una testata del BB: `vendite.preventivi`, `ordini`, `ordini_righe`, `ddt`,
    `ddt_righe`, `ddt_righe_prelievi`, `resi`, `resi_righe`, `resi_righe_accrediti`, `resi_righe_rientri`,
    `resi_righe_rinunce`, `fatture`, `fatture_scadenze`;
  * con un vocabolario che ha `iniziale`, ma fuori dal BB: `acquisti.ordini`, `ordini_righe`, `ddt`, `ddt_righe`
    (usano `config.stati_doc_ordini` e `config.stati_doc_ddt`);
  * con lo stato in un `varchar`, senza vocabolario: `magazzino.inventari`, `inventari_righe`, `rettifiche`,
    `rettifiche_righe`, `trasferimenti`, `trasferimenti_righe`, `documenti.template_documenti_versioni`;
  * senza uno stato: `shop.ricevute`, che nasce già emessa.
* **La fattura** (`config.stati_doc_fiscale`): `DRAFT` è `iniziale`, poi `EMESSA`, `INVIATA`, `REGISTRATA`,
  `DEFINITIVA`, `ANNULLATA`. Il fiscale si congela da `INVIATA` (`congela_fiscale`). Il fatto da prendere all'analisi:
  che cosa la pipeline riscrive su una fattura `EMESSA` di un lotto non ancora definitivo.
* **Le righe trovano la testata** risalendo al padre, come fa già `dbops.fn_storico_risolvi_scope` per lo scope.

## 4. Le decisioni da prendere

* **D-E-0 — L'ok al tema.** Il tema tocca tutte le famiglie di documenti: vendite, acquisti, magazzino, template,
  shop. `AGENTS.md` vuole l'ok esplicito di Tid. Il fermo sui temi trasversali dei documenti di vendita
  (`PROJECT_CONTEXT.md`) ammette un tema che poggia su un pezzo comune già fatto: qui è `fn_doc_stato_modello`, che
  però copre solo `vendite`.
* **D-E-1 — Da quando parte lo storico della fattura.** (a) dall'emissione, `EMESSA`, come gli altri documenti;
  (b) dal congelamento del fiscale, `INVIATA`, se la pipeline riscrive ancora una fattura emessa. Si decide sul
  fatto del §3.
* **D-E-2 — I documenti fuori dal BB.** Per acquisti basta aggiungerli a `fn_doc_stato_modello`. Per magazzino e
  template lo stato è un testo: (a) il trigger legge un elenco di stati di bozza per tabella; (b) i quattro documenti
  prendono un vocabolario con `iniziale` ed entrano nel BB, che è un lavoro dei loro domini; (c) restano C finché un
  loro cantiere non li porta al modello.
* **D-E-3 — `shop.ricevute`.** Senza stato, nasce emessa: passa in classe C, oppure resta E con «sempre emessa»?

## 5. Il giro, a grandi linee

* Il trigger, per una tabella E, risolve la testata (sé stessa o il padre), ne legge lo stato tramite
  `fn_doc_stato_modello` e decide con la regola di R-5. La classe la legge dal registro, che oggi il trigger
  consulta solo per sapere se la tabella c'è.
* pgTAP rossi prima del changeSet, uno per ogni caso di R-5, su una testata e sulle sue righe, costruiti e non
  pescati.
* Guida `storicizzazione-tabelle` e nota `_tabelle-storico` riscritte sul punto.

## 6. Garanzie ritirate e richiesta al BE/FE

| Garanzia che si ritira | Lettori lato DB | Esito |
| --- | --- | --- |
| «una bozza lascia versioni» | da censire all'analisi: chi legge `storico.fatture`, `storico.ordini` e le altre E (funzioni, viste, pgTAP) | — |
| «la prima versione di una riga vale dal 1950» (sulle tabelle E diventa «dall'emissione») | `script.fn_get_snapshot_as_of`, `fn_get_record_id_as_of`: una data prima dell'emissione non trova più la versione | da censire |

Richiesta al team BE/FE, da mandare all'analisi: **«censisci chi legge lo storico di un documento, e chi conta di
trovarci la bozza o una versione valida da prima dell'emissione»** (audit, ristampa, confronti fra versioni). Non è
un elenco chiuso.

## Registro

| Data | Chi | Che cosa |
| --- | --- | --- |
| 2026-12-01 | DB | Brief aperto, non iniziato, alla chiusura di `brief-db-storico-scrivibile-dall-app` (giro 3, R-5 decisa da Tid). Fatti di struttura del §3: il registro della classe E c'è già (`fn_doc_stato_modello`, con `iniziale`), ma copre solo `vendite` |
