# Brief DB — Lo spegnimento di un padre e le figlie scadute: il BLOCK dell'automazione ATTIVO e la validità

## ⏭️ Chi riparte — aggiornato al 2026-11-28

**Riparte: nessuno, il brief è chiuso e archiviato** (2026-11-28). D-BV-0 deciso da Tid: **A**, il modello resta
(§4.5). Il BLOCK che conta anche le figlie scadute è la regola di `attivo` (Q35 (c), 2026-11-12; guida «uso di
obsoleto»), e i casi del §1 si risolvono col ritiro del padre. Nessun changeSet.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ sessione DB | L'analisi: la decisione esistente, le coppie, le guide, il verso opposto (2026-11-28) | §4 | — |
| 2 | ✅ Tid | D-BV-0 **A**; il ritiro del conto in un brief nuovo (2026-11-28) | §4.6 | — |
| 3 | ✅ sessione DB | La guida dei conti bancari riscritta; il brief nuovo del ritiro del conto; l'esito a D-R-4 del reseller (2026-11-28) | §4.6 | — |
| 4 | ✅ sessione DB | Archiviazione in `work-done/` (2026-11-28) | — | — |

**Decisioni aperte di Tid:** nessuna. D-BV-1 … D-BV-3 non si prendono (strada B scartata, §4.6).
**Da committare:** questo brief, archiviato; la guida dei conti bancari; il brief nuovo del ritiro del conto; il
brief del reseller (D-R-4).

> **Brief vicini verificati:** [brief-db-reseller](../../work-in-progress/brief-db-reseller.md) D-R-4 (la stessa domanda per il legame
> reseller–BA: si decide qui, e il reseller ne prende l'esito); [brief-db-revisione-anagrafiche](../../work-in-progress/brief-db-revisione-anagrafiche.md)
> §25.7 D-T8c-9 (il vettore del DDT, risolto con un'eccezione: «la bolla è storia») e §25.10 D-T8a-12; in
> `work-done/` [brief-db-revisione-catalogo](brief-db-revisione-catalogo.md) Q31 e Q35 (§4.1).
> **Guide verificate** (`scripts/guide_coinvolte.py`, 2026-11-28): esiti in §4.2.

## 1. Il difetto

> ⚠️ **Superata dall'analisi (§4, 2026-11-28):** per il modello scritto non è un difetto ma una scelta (§4.1).
> I casi restano veri; cambia che cosa li risolve (§4.5).

`dbops.trgfn_prevent_deactivate_if_children`, il BLOCK che l'automazione ATTIVO monta su ogni padre di una FK, rifiuta
lo spegnimento se il padre ha figlie (le figlie attive, se la figlia ha `attivo`). Non guarda la validità: una figlia
con `valido_al` passato, cioè storia, ferma lo spegnimento come una viva. Casi letti sul catalogo (2026-11-27):

* `conti_bancari` ← i due legami (che non hanno `attivo`): **un conto con un legame chiuso non si spegne**;
* `soggetti` ← `soggetti_conti_bancari`: **un soggetto con un conto storico non si spegne**;
* `resellers` ← il legame reseller–BA (S57e, D-R-4).

Le coppie BLOCK con una figlia che ha `valido_al` sono una trentina; in molte la figlia ha anche `attivo`, e la
domanda è se la validità conti accanto all'attivo o solo quando l'attivo manca. Il trigger è dell'automazione: non
si riscrive con un DDL (linee-guida-sql §11.5), si cambia il BB o si dichiara un'eccezione.

## 2. Da analizzare prima di proporre

* la decisione esistente sull'automazione ATTIVO (brief in `work-done/`, guida `automazione-db`, `git log -S`): se la
  validità fu esclusa per scelta;
* l'elenco delle coppie, una per una: la figlia ha `attivo`, `valido_al`, tutte e due; che cosa garantisce oggi il
  BLOCK ai lettori del padre spento («nessuna figlia lo nomina») — è una **garanzia che si ritira**, da censire;
* il verso opposto: una figlia scaduta su un padre spento si può riaprire allungando `valido_al`, e il REQUIRE
  (`trgfn_child_requires_active_parent`) scatta solo su `INSERT` o sul cambio della FK, non sulle date;
* la data con cui si misura: il giorno operativo (`script.fn_data_operativa`), come la vista dei conti.

## 3. Le decisioni attese

* **D-BV-1** — il BB conta solo le figlie valide nel giorno operativo o dopo, quando la figlia ha `valido_al`: per
  tutte le coppie, o per quelle dichiarate in un registro;
* **D-BV-2** — il REQUIRE guarda anche il cambio delle date della figlia (il verso opposto);
* **D-BV-3** — il codice: una figlia solo storica non è più un rifiuto, una viva resta `E_ATTIVO_BLOCK_*`.

> ⚠️ Le decisioni D-BV-1 … D-BV-3 vengono dopo D-BV-0 (§4.5), e solo con la strada B, nella forma riscritta lì.

## 4. L'analisi (2026-11-28, sul catalogo dello scratch)

### 4.1 La decisione esistente: la figlia scaduta conta, ed è voluto

* **Il modello di `attivo`.** Guida [uso di obsoleto](../../../guide/uso-di-obsoleto.md), «I due concetti da non
  confondere»: `attivo` risponde a «la voce è valida?», e spegnerla vuol dire «non esiste più, per nessuno»: «da non
  usare se qualcuno la sta già referenziando: rompe i dati esistenti». Per «non la uso più per il nuovo» c'è il
  **ritiro** (`obsoleto_dal`), e il BLOCK lo dice (`E_ATTIVO_BLOCK_SI_RITIRA`). La stessa guida: il ritiro vale
  «per un articolo che è componente di un kit: la distinta lo nomina, **anche col legame chiuso**».
* **Q35 (c), Tid, 2026-11-12** ([brief-db-revisione-catalogo](brief-db-revisione-catalogo.md)
  §16.6.6). Sulla distinta la sessione aveva proposto l'eccezione (a): il legame chiuso è storia, quindi non deve
  fermare lo spegnimento. Tid l'ha **revocata** a favore di (c): un articolo nominato da una distinta, anche chiusa,
  non si spegne, si ritira. Il motivo, sul modello: «la distinta è un altro articolo che lo nomina: il BLOCK fa il
  suo lavoro e resta».
* **Q31, Tid, 2026-11-10** (stesso brief): mappature UOM e conversioni sono eccezioni intere (né block né require),
  perché sono storia **dell'oggetto stesso**, non un altro oggetto che lo nomina. Stessa forma, `automazione_attivo_eccezioni`,
  per la bolla e il vettore (D-T8c-9, «la bolla è storia»).
* **Che cosa ne viene.** Il progetto ha già due risposte alla «storia», e nessuna delle due guarda la validità
  dentro il BB: (1) la figlia è storia del padre stesso → **eccezione** della FK; (2) la figlia è un altro oggetto che
  nomina il padre → il **BLOCK resta**, e il padre che «non si usa più» si **ritira**. Contare solo le figlie valide
  (D-BV-1) è una terza risposta: **revoca** Q35 (c) per le coppie che tocca, e va dichiarata come cambio di modello.

### 4.2 Le guide

| Guida | Esito |
| --- | --- |
| [automazione-db](../../../guide/automazione-db.md) §4.2 | **coerente** col BB di oggi («se la figlia non ha `attivo`, conta qualunque figlio»; le eccezioni di storia, con la loro ragione). D-BV-1 la **contraddice**: cambio di modello |
| [uso di obsoleto](../../../guide/uso-di-obsoleto.md) | **coerente** col BB di oggi, ed è la sede della regola (§4.1). D-BV-1 la **contraddice** |
| [gestione-conti-bancari](../../../guide/gestione-conti-bancari.md) | **coerente** sul comportamento («un conto legato non si spegne … di qualunque validità»), ma lo metteva fra «Che cosa il database non tiene», come un limite: è la frase da cui il brief è nato. ✅ **Riscritta** il 2026-11-28 (§4.6) |
| [risorse-umane-e-accessi](../../../guide/risorse-umane-e-accessi.md) | **coerente**: nomina il BLOCK per la veste e il rapporto; lo spegnimento del soggetto «non si raggiunge: un soggetto con dei ruoli non si spegne» |
| [generazione-cliente](../../../guide/generazione-cliente.md) | **coerente**: nomina il solo REQUIRE (PDP e termine del cliente attivi) |

### 4.3 Le coppie (struttura, lette sul catalogo il 2026-11-28)

Trigger BLOCK montati: 452. Quelli con una figlia che ha `valido_al`: 34 (11 con la sola `valido_al`, 23 con `attivo` e
`valido_al`). Il numero è un fatto datato, non un argomento: la regola deve valere per qualunque coppia il motore monti.
Quello che conta è che le 34 coppie **non sono di un tipo solo**:

| Tipo della figlia | Che cosa dice la FK su una riga scaduta | Coppie (padre ← figlia.colonna) |
| --- | --- | --- |
| **Legame nel tempo**: la riga *è* il rapporto, e `valido_al` ne chiude il periodo | «il rapporto c'è stato» | `conti_bancari` ← `soggetti_conti_bancari`, `soggetti_ruoli_conti_bancari`; `soggetti` ← `soggetti_conti_bancari`; `categorie_clienti`, `listini` ← `categorie_clienti_listini`; `aree_funzionali` ← `user_override_aree`; `azioni_processo` ← `user_override_azioni`; `articoli` ← `articoli_componenti` (×2, deciso in Q35 (c)); `forme_giuridiche` ← `forme_giuridiche_tipi_soggetto_dettaglio`; e il legame reseller–BA, che oggi non ha un BLOCK generato (FK verso `soggetti_ruoli`) ma un guard a mano, `trgfn_resellers_guard_attivo`, che conta ogni legame |
| **Entità o documento con una vita**: `valido_al` chiude la riga, la FK resta un suo attributo | «il contratto scaduto **è** di quell'azienda, in quello stato, su quel listino» | `vendite.contratti` ← `emittenti_fiscali`, `config.sorgenti`, `stati_doc_contratti`, `listini`, `listini_versioni`; `billing_account` ← `categorie_clienti`; `template_documenti_versioni` ← `template_documenti`; `listini_versioni` ← `listini`, `stati_doc_listino_versioni`; `documenti.template_asset` ← `emittenti_fiscali` |
| **Rapporto con attributi**: la riga è un rapporto, e le altre FK ne sono gli attributi | il rapporto è storia, la qualifica o il titolo erano veri in quel periodo | `risorse_umane` ← `soggetti`, `qualifiche`, `unita_organizzative`; `soggetti_titoli_iva` ← `soggetti`, `emittenti_fiscali`, `iva`, `tipi_titolo_iva`; `listini_righe_componenti` ← `articoli` (×2), `articoli_componenti`, `iva`, `listini_versioni`; `promo_articoli` ← `articoli`, `unita_misura` |

⛔ Per la seconda riga D-BV-1 «per tutte le coppie» è **sbagliato sul modello**, non solo rischioso: un contratto
scaduto resta di quell'azienda e in quello stato, e chi lo rilegge (storia, ristampa, fatturazione del periodo) legge
un padre che per il modello «non esiste più». La strada «per tutte le coppie» si scarta.

### 4.4 Il verso opposto e la garanzia che si ritirerebbe

* **Il REQUIRE** è un constraint trigger `AFTER INSERT OR UPDATE OF <colonna FK>` (e dell'`attivo` della figlia, se
  c'è), differito. Non scatta sulle date. **Oggi il buco non esiste**: con il BLOCK che conta ogni figlia, un padre
  spento non ha figlie (attive) da riaprire. Nasce **solo** se si allenta il BLOCK: allora una figlia scaduta su un
  padre spento si riapre allungando `valido_al`, e nessuno la ferma. D-BV-2 non è una decisione a parte: è il prezzo
  di D-BV-1, e lo stesso predicato («la figlia conta») deve stare in un punto solo, letto dal BLOCK e dal REQUIRE.
* **La garanzia** che il BLOCK dà oggi ai lettori: «un padre spento non è nominato da nessuna figlia (attiva)». Con
  D-BV-1 diventa «non è nominato da nessuna figlia **valida da oggi in poi**». I lettori da censire sono quelli che
  leggono la figlia **nel passato** e poi il padre col suo `attivo`: le funzioni «alla data» (per esempio
  `catalogo.fn_distinta_alla_data`), le viste della storia, le ristampe. Il censimento lato DB si fa coppia per coppia
  nel giro, solo con B; quello applicativo va al team BE/FE.
* **La data:** `valido_al` è incluso (`validita` è `'[]'`): «valida oggi o dopo» è `valido_al IS NULL OR valido_al >=
  script.fn_data_operativa()`, il giorno nel fuso dell'azienda.

### 4.5 La decisione per Tid: D-BV-0

* **A — il modello resta (proposta).** Il BLOCK conta anche le figlie scadute, come oggi e come dice Q35 (c). I tre
  casi del §1 non sono un difetto del BB, ma padri a cui manca il **ritiro**:
  * il **conto bancario** chiuso è proprio la semantica di `obsoleto_dal`: esiste ancora (i pagamenti e i legami
    storici lo nominano), ma non si propone e non entra in un legame nuovo. Il giro va dove sta il tema dei conti
    (T8a, ora in [brief-db-revisione-anagrafiche](../../work-in-progress/brief-db-revisione-anagrafiche.md)) o in un brief nuovo, con le
    sue decisioni: la colonna, il guard sul legame nuovo, il picker;
  * il **soggetto** con un conto storico: un soggetto con dei ruoli non si spegne comunque (guida risorse umane), e
    un soggetto che non lavora più si chiude coi suoi ruoli, non con `attivo`. Niente da costruire qui;
  * il **reseller**: D-R-4 prende «sì, un legame chiuso ferma lo spegnimento», e il reseller che non lavora più si
    ritira (la domanda passa a D-R-0 … D-R-3, nel suo brief).

  In questo brief resta: la frase della guida dei conti bancari riscritta come modello (con il rimedio), e
  l'archiviazione. Nessun changeSet.
* **B — il BB si allenta per i legami dichiarati.** Revoca Q35 (c) per le coppie che si dichiarano (le distinte
  comprese, se Tid le dichiara). La forma:
  * **D-BV-1**: per le sole coppie dichiarate in un registro, il BLOCK conta le figlie con `valido_al` vuoto o non
    passato. Il registro è `dbops.automazione_attivo_eccezioni` con una colonna nuova (l'eccezione intera o le «sole
    figlie valide»), per non avere due registri della stessa coppia. Mai per la seconda riga di §4.3;
  * **D-BV-2**: il REQUIRE delle stesse coppie scatta anche sulle date della figlia, con lo stesso predicato in un
    BB solo (§4.4);
  * **D-BV-3**: quando restano solo legami validi senza `attivo`, il rimedio non è «toglierli» ma «chiuderli»: un
    codice nuovo (`E_ATTIVO_BLOCK_LEGAMI_IN_CORSO`, da catalogare), con la richiesta al BE.

  Costo: due BB dell'automazione e il loro motore (§11.5: nessuna DDL a mano sui trigger generati), la rigenerazione
  dei trigger delle coppie dichiarate, il censimento dei lettori della garanzia (§4.4), la riscrittura di tre guide.
* **Perché A.** Sul modello: `attivo` dice se una cosa esiste, la validità dice quando un rapporto valeva. Legare
  le due cose nel BB fa dire ad `attivo` una cosa diversa secondo la coppia, mentre il ritiro esiste già, è
  documentato, e il rifiuto lo indica. B ha senso solo se Tid vuole che «spento» voglia dire «non più in uso», e
  allora va rivista la guida «uso di obsoleto» prima di costruire.

### 4.6 La decisione e la chiusura (Tid, 2026-11-28)

* **D-BV-0: A.** Il BLOCK resta com'è: conta ogni figlia, anche scaduta. D-BV-1 … D-BV-3 non si prendono. ⚠️ Vicolo
  cieco da non riaprire senza rivedere prima la guida «uso di obsoleto»: «contare solo le figlie valide» revoca Q35
  (c), e per i documenti con una vita (§4.3, seconda riga) è sbagliato sul modello.
* **Il conto bancario:** il ritiro va in un brief nuovo, aperto non iniziato:
  [brief-db-ritiro-conto-bancario](../../work-in-progress/brief-db-ritiro-conto-bancario.md) (Tid, 2026-11-28).
* **La guida dei conti bancari** riscritta: il conto legato non si spegne «anche se i legami sono chiusi», con la
  ragione (la regola di `attivo`) e il rimedio (un legame vero si chiude e resta; si toglie solo se è un errore);
  fra «Che cosa il database non tiene» resta il limite vero, «un conto chiuso non si ritira».
* **Il soggetto** con un conto storico: niente da costruire (un soggetto con dei ruoli non si spegne comunque).
* **Il reseller:** D-R-4 di [brief-db-reseller](../../work-in-progress/brief-db-reseller.md) prende l'esito «sì, un legame
  chiuso ferma lo spegnimento»; il ritiro del reseller resta una domanda del suo brief.
* Nessun changeSet e nessun pgTAP: la suite intera alla chiusura non serve.
