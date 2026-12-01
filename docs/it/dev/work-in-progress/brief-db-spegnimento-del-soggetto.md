# Brief DB — Lo spegnimento del soggetto e il contatto obbligatorio

## ⏭️ Chi riparte — aggiornato al 2026-12-01

**Riparte: Tid, con il via al giro e il range dei changeSet.** Analisi fatta e decisioni prese (2026-12-01, §4.7):
le proposte passano tutte, D-SP-1 con la strada (c), che revoca in parte Q-5 del 2026-10-10.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | ✅ Il via all'analisi (2026-12-01) | — | — |
| 2 | sessione DB | ✅ L'analisi sul catalogo, la storia, le guide con esito, le proposte (2026-12-01) | §4 | 1 |
| 3 | Tid | ✅ Le decisioni D-SP-1 (c) … D-SP-4 (2026-12-01) | §4.7 | 2 |
| 4 | Tid | Il via al giro, e il range dei changeSet | — | 3 |
| 5 | sessione DB | Il giro: scritto, provato, applicato, committato; guide e note; la sezione «Garanzie ritirate» | §4.6 | 4 |
| 6 | team BE/FE | Il codice parlante sull'ultimo contatto cancellato, i due censimenti di lettori, la strada per spegnere | §4.6 | 5 |

**Decisioni aperte di Tid:** nessuna; il via al giro.
**Da committare:** l'analisi (§4), le decisioni (§4.7), questa testata; la voce nuova del registro dei residui.

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-01. **A chi:** Tid, team DB, team BE/FE (§2).
> **Origine:** T6 di [brief-db-revisione-anagrafiche](brief-db-revisione-anagrafiche.md) §17 (S39, S45), più il debito
> del giro T7b ([brief-db-revisione-anagrafiche-storia](../work-done/2026/brief-db-revisione-anagrafiche-storia.md)
> §22.7). Aperto il 2026-12-01 (Tid: la revisione torna alla documentazione, i temi di modello ai loro brief).
> **Brief vicini verificati** (2026-12-01): [brief-db-accessi-area-clienti](brief-db-accessi-area-clienti.md) spegne la
> veste e la credenziale, non il soggetto: S39 lo tocca dove `risorse_umane` ha `attivo`, e l'analisi deve leggere il
> suo §5.4 («che cosa vuol dire `ATTIVO`»). [brief-db-reseller](brief-db-reseller.md) ha lo spegnimento del ruolo
> reseller (`trgfn_resellers_guard_attivo`): un ruolo, non il soggetto. Nel
> [registro dei residui](registro-residui-aperti.md) nessuna voce sullo spegnimento del soggetto o sui contatti.
> Nessun brief aperto copre il tema.
> **Guide trovate** (`scripts/guide_coinvolte.py --oggetti anagrafiche.soggetti anagrafiche.contatti
> anagrafiche.trgfn_soggetti_guard_soggetto_contatti`, 2026-12-01): [gestione-dei-contatti](../../guide/gestione-dei-contatti.md),
> [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md),
> [risorse-umane-e-accessi](../../guide/risorse-umane-e-accessi.md), `generazione-cliente`,
> `gestione-delle-istanze-utility`, `gestione-pratiche`, `messaggi-audit`, `pgtap-come-si-scrive-un-test`; le note di
> dominio `_contatto-predefinito` e `_sincronizzazione-accesso`. **Guide verificate** (2026-12-01): l'esito, guida
> per guida, è nel §4.4.

## 0. Il piano da percorrere

Si spunta una voce quando è fatta, nello stesso turno, con la data.

* [x] Il brief aperto, con le segnalazioni e il debito ereditato (2026-12-01)
* [x] Il via di Tid all'analisi (2026-12-01)
* [x] L'analisi sul catalogo, la storia delle decisioni, le guide con esito, le proposte (§4, 2026-12-01)
* [x] Le decisioni di Tid (2026-12-01, §4.7)
* [ ] Il via di Tid al giro, e il range
* [ ] Il giro (o i giri): scritti, provati, applicati, committati
* [ ] La richiesta al team BE/FE (§2): fatta, verificata
* [ ] L'archiviazione in `work-done/`

## 1. Le segnalazioni (dalla revisione di `anagrafiche`, lette sui corpi il 2026-11-22)

| # | Che cosa |
| --- | --- |
| S39 | **Un soggetto non si spegne.** Al COMMIT deve avere un contatto (`trgfn_soggetti_guard_soggetto_contatti`), e delle nove figlie che bloccano la disattivazione solo `risorse_umane` e `soggetti_titoli_iva` hanno `attivo`: le altre bloccano finché esistono. Una società di capitali non può togliere i dati societari; un ruolo nominato da un documento non si cancella. Da leggere come un tema solo |
| S45 | **Il contatto obbligatorio.** Cancellare l'ultimo contatto passa (il guard scatta solo sulle scritture del soggetto), e dopo ogni modifica del soggetto è rifiutata qualunque cosa cambi. `soggetti.default_contatto_id` non si svuota mai; cancellare il contatto puntato è rifiutato al COMMIT dalla FK differita. Ogni scrittura del predefinito del contesto `soggetto` riscrive il soggetto e ne fa scattare tutti i trigger. Da leggere con S39 |

Sono letture del corpo del 2026-11-22: l'analisi le riverifica sul catalogo di oggi, perché i giri T5, T7a, T7b, T8 e
T12 hanno toccato soggetti, ruoli e contatti.

## 2. Il debito ereditato

Dal giro T7b (§22.7 dell'archivio, 2026-11-25; il confine con T6 accettato da Tid lo stesso giorno: T7b tiene la regola
del predefinito e la lettura, T6 il resto):

* **il contatto obbligatorio** (`trgfn_soggetti_guard_soggetto_contatti`, «almeno un contatto», S45 e la riga di S8 che
  lo nomina), **il puntatore** `soggetti.default_contatto_id` (che non si svuota mai e a ogni scrittura riscrive il
  soggetto) e **l'ultimo contatto cancellato**;
* **la richiesta del BE** (2026-11-26): la cancellazione dell'ultimo contatto del contesto del soggetto
  (`DELETE /soggetti/{id}/contatti/{contatto_id}/`) urta `fk_contatti_anagrafiche` e arriva al client come
  `400 E_DATABASE` senza frase né campo. Il BE non la traduce dal nome della FK (sarebbe una seconda sede della regola):
  aspetta il codice parlante di questo tema;
* **il debito residuo dei contatti** (⚠️ D-SP-4, §4.7: i contatti concorrenti restano qui, l'unità dell'istanza
  cancellata va nel registro dei residui): la cancellazione di un'istanza lascia la sua unità senza nessuno che la nomini; due
  contatti nati insieme in un contesto vuoto, in due transazioni, urtano l'indice del predefinito (23505) invece di
  nascere predefiniti tutti e due, e il secondo va riprovato.

## 3. Le domande per l'analisi

> ⚠️ **Risposte** (Tid, 2026-12-01): la domanda *n* è D-SP-*n* del §4.7, con l'analisi al §4.5. Nessuna era stata
> risposta prima: Q-5 (2026-10-10) si appoggiava al blocco dei ruoli senza decidere che cosa vuol dire spegnere, e il
> confine T7b / T6 (2026-11-25) le aveva lasciate a questo brief.

L'analisi le porta a Tid con una proposta ciascuna, sul modello (regola zero):

1. Che cosa vuol dire **spegnere un soggetto**: un `attivo` sul soggetto, la somma dei suoi ruoli spenti, o niente
   (il soggetto resta e si spengono i ruoli). Per ognuna delle nove figlie che bloccano: si spegne, resta, o blocca.
2. **Il contatto obbligatorio**: dove vale (alla nascita, sempre, solo per certi ruoli) e chi lo presidia, in modo che
   l'ultimo contatto cancellato risponda con un codice parlante e non con la FK differita.
3. **`soggetti.default_contatto_id`**: serve ancora accanto al predefinito per contesto della nota
   `_contatto-predefinito`, o è una seconda sede della stessa regola.
4. Il debito residuo dei contatti (§2, terzo punto): qui o nella regola del predefinito.

## 4. L'analisi (sessione DB, 2026-12-01, sul catalogo di dbdev)

Il via all'analisi è di Tid, 2026-12-01. Tutto è letto su `pg_trigger`, `pg_constraint`, `pg_get_functiondef` e
`pg_depend`, non dagli YAML. Nessun conteggio di righe entra negli argomenti.

### 4.1 Che cosa esiste già

| Oggetto | Che cosa garantisce | Prova |
| --- | --- | --- |
| `soggetti.attivo` (`boolean NOT NULL DEFAULT true`) | l'interruttore del soggetto **c'è già**: la domanda 1 non chiede una colonna, chiede che cosa vuol dire e quando si raggiunge | — |
| 9 trigger `trg_soggetti_a10_<figlia>_block_deact_upd` (`dbops.trgfn_prevent_deactivate_if_children`, `BEFORE UPDATE OF attivo`) | `attivo` passa a false solo senza figlie; con l'`attivo` della figlia contano le righe attive (`E_ATTIVO_BLOCK_CHILDREN_ACTIVE`), senza contano finché esistono (`E_ATTIVO_BLOCK_CHILDREN_EXIST`) | pgTAP del BB in `dbops` |
| 9 trigger `trg_<figlia>_a10_soggetti_require_attivo_ins_upd` (differiti) | una figlia si scrive solo su un soggetto attivo: il soggetto spento è **congelato** (le figlie si cancellano, non si scrivono) | idem |
| `anagrafiche.trgfn_soggetti_guard_soggetto_contatti` (differito, `INSERT` e **ogni** `UPDATE` del soggetto) | al COMMIT il soggetto ha un contatto predefinito o con un recapito, di qualunque contesto: siccome ogni contesto con contatti ha il suo predefinito, vuol dire «almeno un contatto». `E_SOGGETTO_NO_CONTATTI` | nessun pgTAP lo prova di proposito; due fabbriche lo hanno urtato (`test-identita-tecnica`, `test-fn-crea-utente-tecnico`) |
| `anagrafiche.trgfn_contatti_guard_predefinito` | il predefinito non si toglie e non si cancella con altri contatti accanto (`E_CONTATTO_PREDEFINITO_OBBLIGATORIO`, `…_DA_SOSTITUIRE`); l'ultimo contatto **del contesto** si cancella | `test-contatto-predefinito-per-contesto-v1` (casi 8-10, sul contesto del ruolo) |
| `anagrafiche.trgfn_contatti_set_default_contatto` (`BEFORE`) | mette il segno; quando il predefinito è del contesto del soggetto fa `UPDATE anagrafiche.soggetti SET default_contatto_id` | idem |
| `soggetti.default_contatto_id` + `fk_contatti_anagrafiche` (`DEFERRABLE INITIALLY DEFERRED`, nessuna azione `ON DELETE`) | il puntatore al predefinito del contesto del soggetto | nessun pgTAP sul puntatore cancellato |
| `uq_contatti_predefinito_contesto` (`NULLS NOT DISTINCT WHERE is_default`) | uno e un solo predefinito per contesto: il predefinito del soggetto **è già leggibile da `contatti`** | `test-contatto-predefinito-per-contesto-v1` |

Lettori di `soggetti.attivo` (`pg_depend` sulla colonna, e `prosrc` per alias): `vw_soggetti_ruoli_dettaglio`,
`vw_risorse_umane_dettaglio`, `script.fn_veste_utilizzabile`, `script.fn_get_soggetto_dati_by_ruolo`; lo scrive
solo `fn_provisiona_dati_di_sviluppo`. Lettori di `default_contatto_id`: le stesse due viste e
`fn_get_soggetto_dati_by_ruolo`; lo scrive solo `trgfn_contatti_set_default_contatto`. Nessun pgTAP lo asserisce,
salvo `test-contatti-soggetto-cliente`.

### 4.2 Le segnalazioni, riverificate sui corpi di oggi

* **S39 regge.** Le nove figlie: `contatti`, `dati_societari`, `indirizzi_soggetti`, `soggetti_conti_bancari`,
  `soggetti_ruoli`, `istanze_utilities`, `pratiche.pratiche` bloccano finché esistono (le ultime due hanno uno
  `stato_id`, non un `attivo`, e il BB non lo legge); `risorse_umane` e `soggetti_titoli_iva` contano le righe attive.
  ⭐ **Il difetto è sul modello, non sui dati**: tre delle figlie che bloccano finché esistono sono anche
  **obbligatorie** per un altro guard (il contatto per `trgfn_soggetti_guard_soggetto_contatti`, i dati societari per
  `trgfn_soggetti_guard_dati_societari_required` dove la natura li pretende, gli indirizzi obbligatori per
  `trgfn_soggetti_guard_indirizzi_required`). Una figlia obbligatoria che blocca lo spegnimento rende il soggetto
  **non spegnibile per costruzione**: non c'è una sequenza di scritture che ci arrivi.
* **S45 regge**, e la si precisa:
  * l'ultimo contatto cancellato **di un ruolo o di un'istanza** passa, e se era l'ultimo del soggetto la prossima
    modifica del soggetto, qualunque colonna tocchi, è rifiutata con `E_SOGGETTO_NO_CONTATTI`: la regola si rompe in
    un posto e si fa pagare in un altro;
  * l'ultimo contatto cancellato **del contesto del soggetto** urta la FK del puntatore al COMMIT (`23503` →
    `E_DATABASE`, la richiesta del BE): il puntatore non si svuota mai;
  * ⚠️ **un caso in più, letto sul corpo**: il predefinito del contesto del soggetto, se è l'unico del suo contesto,
    si può **spostare** su un ruolo (`guard_predefinito` lo ammette, ramo 2). Il trigger non svuota il puntatore,
    che resta a puntare un contatto che ora è del ruolo: `default_contatto_id` dice il falso, senza nessun errore.
    Nessun pgTAP lo costruisce;
  * ogni cambio del predefinito del soggetto fa un `UPDATE` di `soggetti`: scattano tutti i suoi trigger, compresi i
    differiti (indirizzi, ruoli obbligatori, dati societari, contatti) e, dal giro dello storico continuo
    (2026-12-01), una versione nello storico del soggetto. Una scrittura sul contatto può essere rifiutata per un
    difetto del soggetto che con il contatto non c'entra;
  * il messaggio di `E_SOGGETTO_NO_CONTATTI` dice «almeno un contatto con email, telefono, cellulare o PEC», ma il
    guard accetta anche un predefinito senza recapiti: il testo dice una regola che il corpo non applica.

### 4.3 La storia delle decisioni

| Data | Decisione | Dove | Che cosa c'entra |
| --- | --- | --- | --- |
| 2026-10-10 | **Q-5**: `soggetti.attivo` non entra nella regola unica di chi si vede, ed esce il filtro `s.attivo = true` dalla lista, perché «il modello non ammette un ruolo con il soggetto spento». L'invariante la tengono `…_soggetti_ruoli_block_deact_upd` e `…_soggetti_ruoli_require_attivo`. «Se `soggetti_ruoli` avrà un suo stato, la domanda si riapre lì» | `work-done/2026/brief-db-codici-non-trovato-email-e-permessi.md` | ⛔ una proposta che spegne un soggetto con ruoli **riapre Q-5**: è la garanzia su cui la decisione poggia |
| 2026-10 | **D-3**: la condizione «soggetto attivo» entra in `fn_veste_utilizzabile`, anche se oggi non si raggiunge | `work-done/2026/brief-db-veste-utilizzabile.md` | il BB della porta è già pronto al soggetto spento |
| 2026-11 | S5 (terzo caso), S60: la sincronizzazione dell'accesso non scatta sullo spegnimento del soggetto; «non si raggiunge per costruzione: si dichiara, non si costruisce» | `brief-db-accessi-area-clienti.md` §5.4 | ⛔ se il soggetto spento diventa raggiungibile, il caso dichiarato diventa un buco: la credenziale resta accesa |
| 2026-11-25 | Il confine T7b / T6: T7b tiene la regola del predefinito e la lettura, T6 il contatto obbligatorio, il puntatore e l'ultimo contatto | archivio della revisione §22.7 | il perimetro di questo brief |

Il guard del contatto obbligatorio è del 2025-11 (primo pgTAP): nessun documento ne scrive il perché.

### 4.4 Le guide

| Guida o nota | Esito |
| --- | --- |
| [gestione-dei-contatti](../../guide/gestione-dei-contatti.md) §«Il soggetto ha almeno un contatto», §«Il contatto predefinito» | **coerente** con il catalogo di oggi: i due buchi li dichiara con un ⚠️, come limiti e non come scelte. Con D-SP-2 resta **indietro** (si aggiorna nel giro); con D-SP-3 la frase sul puntatore è **contraddetta** (decide Tid, sotto) |
| [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md) §«Un soggetto non si disattiva finché ha figli», §«Il ruolo acceso» | **coerente** oggi («oggi nessun soggetto arriva a spegnersi» è scritto come conseguenza, non come scelta). **Contraddetta** da D-SP-1: «Il soggetto non conta, perché è acceso per costruzione» cade |
| [risorse-umane-e-accessi](../../guide/risorse-umane-e-accessi.md) §sincronizzazione («Lo spegnimento del soggetto non chiama la sync, ma non si raggiunge») | **coerente** oggi; **contraddetta** da D-SP-1: il caso si raggiunge, la sync va montata |
| nota [_sincronizzazione-accesso](../../dbzero/anagrafiche/_sincronizzazione-accesso.md) («Il soggetto spento») | come la guida sopra |
| nota [_contatto-predefinito](../../dbzero/anagrafiche/_contatto-predefinito.md) §«Il soggetto punta al suo predefinito» | **coerente** oggi («non si svuota mai» è descritto); **contraddetta** da D-SP-3 |
| `generazione-cliente`, `gestione-delle-istanze-utility`, `gestione-pratiche`, `messaggi-audit`, `pgtap-come-si-scrive-un-test` | **coerenti**: nominano `soggetti` per altro, nessuna dice nulla dello spegnimento né del contatto obbligatorio |

### 4.5 Le proposte, una per domanda

**D-SP-1 — Che cosa vuol dire spegnere un soggetto.** Proposta: **il soggetto spento non entra in niente di nuovo e
resta leggibile, congelato**. La colonna c'è (`attivo`), il congelamento c'è (`require_attivo` sulle nove figlie):
manca la strada per arrivarci. Le figlie si dividono in due, sul significato:

| Figlia | Che cos'è | Proposta |
| --- | --- | --- |
| `contatti`, `dati_societari`, `indirizzi_soggetti` | attributi dell'identità, tre volte obbligatori | **non bloccano**: si ritira il loro `block_deact`. Restano, congelati |
| `soggetti_conti_bancari`, `soggetti_titoli_iva` | attributi (il conto, il titolo), con le loro date | **non bloccano**: restano con le loro date; un soggetto spento non fattura, e il titolo non si legge per un documento nuovo |
| `soggetti_ruoli` | i rapporti | **bloccano i ruoli accesi** (vedi sotto) |
| `risorse_umane` | il rapporto di lavoro | **blocca** se attivo, come oggi |
| `istanze_utilities`, `pratiche.pratiche` | le forniture e i processi | **bloccano** come oggi (finché esistono). Se l'istanza cessata o la pratica chiusa debbano smettere di bloccare è una domanda che il loro stato porta, e oggi il BB non legge `stato_id`: la segno, non la propongo |

Il punto difficile è **il ruolo**. Tre strade:

* **(a) il ruolo blocca sempre** (oggi). Q-5 resta intatta, ma un soggetto che ha avuto un ruolo non si spegne mai,
  perché un ruolo nominato da un documento non si cancella. Lo spegnimento serve solo al soggetto senza ruoli;
* **(b) blocca il ruolo acceso**, secondo `vw_soggetti_ruoli_stato`: chi ha un interruttore suo (cliente, fornitore,
  emittente, vettore, PSP, risorsa umana) va spento prima. I ruoli **senza** interruttore (venditore, distributore,
  processo automatico, gestore) sono accesi per sempre, e il soggetto che ne ha uno non si spegne;
* **(c) ⭐ proposta: il soggetto è l'interruttore dei ruoli che non ne hanno uno.** Blocca solo il ruolo con una
  specializzazione accesa; il ruolo senza interruttore si spegne con il soggetto. `vw_soggetti_ruoli_stato` dice
  `acceso = (specializzazione accesa o assente) e soggetto attivo`.

  ⛔ È una **revoca parziale di Q-5 (2026-10-10)**, e va detta così: «un ruolo ha sempre il soggetto acceso» non vale
  più. La sezione «Garanzie ritirate» del giro censisce i lettori lato DB: `vw_soggetti_ruoli_stato` (la condizione
  entra), `fn_veste_utilizzabile` (la legge già, D-3), la sincronizzazione dell'accesso (manca: serve un trigger
  `AFTER UPDATE OF attivo` su `soggetti` che riallinei le credenziali delle vesti dei suoi ruoli, il caso S5
  dichiarato in `brief-db-accessi-area-clienti` §5.4), la regola unica di chi si vede e la lista che Q-5 aveva
  ripulito (da rileggere: con (c) i ruoli del soggetto spento risultano spenti, e la regola li tratta come ogni ruolo
  spento). Al BE/FE: «censisci i lettori di `soggetti.attivo` e di `vw_soggetti_ruoli_stato.acceso` che contano su
  "il soggetto di un ruolo è acceso"».

**D-SP-2 — Il contatto obbligatorio.** Proposta: **la regola resta «sempre, almeno un contatto di qualunque
contesto»**, ma il presidio si sposta **dove la regola si rompe**:

* un trigger differito su `contatti` (`AFTER DELETE` e `AFTER UPDATE OF soggetto_id`) controlla al COMMIT il soggetto
  che il contatto lascia: senza contatti, `E_SOGGETTO_NO_CONTATTI`, col campo. È il codice parlante che il BE aspetta;
  sostituire l'ultimo contatto nella stessa transazione resta possibile. La cancellazione in cascata del soggetto
  passa (il soggetto non c'è più);
* il guard sul soggetto resta sulla **nascita** (`INSERT`) e lascia l'`UPDATE`: una modifica del soggetto non paga più
  una regola rotta altrove;
* il messaggio dice la regola che il corpo applica («almeno un contatto»), e il ramo «o con un recapito» del corpo,
  che il predefinito rende inutile, esce.

Alternative scartate nella proposta: «solo alla nascita» (il soggetto resterebbe senza contatti dopo, e allora la
regola non è una regola); «per ruolo o natura» (nessun contratto oggi la chiede: è una regola nuova, non questa).

**D-SP-3 — `soggetti.default_contatto_id`.** Proposta: **si ritira**. È una seconda sede del predefinito del contesto
del soggetto, che `contatti` dice già da sola (`is_default`, `default_context = 'soggetto'`, l'indice unico); ed è la
sede che sbaglia: non si svuota (la FK al COMMIT, la richiesta del BE), resta stantia quando il predefinito si sposta
(§4.2), riscrive il soggetto a ogni cambio. Le due viste e `fn_get_soggetto_dati_by_ruolo` lo leggono dal contatto
predefinito con un join, con lo **stesso nome di colonna** in uscita, così il contratto delle viste non cambia; il
punto 4 di `trgfn_contatti_set_default_contatto` esce. Garanzia ritirata: «il soggetto porta il suo predefinito in
riga»; al BE/FE: «censisci i lettori di `soggetti.default_contatto_id` letto dalla tabella». Con il ritiro,
cancellare l'ultimo contatto del contesto del soggetto non urta più niente, se il soggetto ha altri contatti; se era
l'ultimo del soggetto risponde D-SP-2.

L'alternativa è tenerlo e correggerlo (svuotarlo quando il predefinito esce dal contesto): due sedi che il trigger
tiene allineate, e la regola del 2 dice di no.

**D-SP-4 — Il debito residuo dei contatti.** Proposta:

* **i due primi contatti concorrenti** (23505 sull'indice del predefinito): **qui**, perché il giro tocca comunque
  `trgfn_contatti_set_default_contatto` (D-SP-3). La cura è il lucchetto prima della domanda: il trigger prende la
  riga del soggetto `FOR UPDATE` prima di chiedersi se il contesto ha un predefinito, e la seconda transazione aspetta
  e vede il primo;
* **l'istanza cancellata che lascia la sua unità senza nessuno che la nomini**: **non qui**. È delle istanze, non del
  soggetto né dei contatti: propongo una voce nel registro dei residui, se Tid conferma che non è già coperta altrove.

### 4.6 Che cosa ne viene (le proposte sono passate, §4.7)

Un giro DB solo: i cinque `block_deact` ritirati (D-SP-1), il blocco dei ruoli sui ruoli accesi e la vista dello
stato col soggetto (D-SP-1 c), la sync dell'accesso sul soggetto spento, il guard del contatto spostato (D-SP-2), il
puntatore ritirato con le due viste e la funzione (D-SP-3), il lucchetto del predefinito (D-SP-4); pgTAP che
**costruiscono** i casi (soggetto con figlie obbligatorie che si spegne, ultimo contatto cancellato per contesto,
predefinito spostato, credenziale spenta col soggetto); le guide e le due note nello stesso giro. Poi un passaggio
unico al BE/FE: il codice `E_SOGGETTO_NO_CONTATTI` sulla cancellazione, i due censimenti di lettori, la strada per
spegnere un soggetto dall'interfaccia (se c'è e cosa mostra).

### 4.7 Le decisioni (Tid, 2026-12-01: «accetto le proposte, D-SP-1 con la (c)»)

| # | Decisione |
| --- | --- |
| D-SP-1 | **(c).** Il soggetto spento non entra in niente di nuovo, resta leggibile e congelato. Non bloccano più: `contatti`, `dati_societari`, `indirizzi_soggetti`, `soggetti_conti_bancari`, `soggetti_titoli_iva`. Bloccano: `risorse_umane` attive, `istanze_utilities` e `pratiche` finché esistono, e i ruoli con una specializzazione **accesa**. Il soggetto è l'interruttore dei ruoli senza specializzazione: `vw_soggetti_ruoli_stato.acceso` prende la condizione del soggetto attivo. ⛔ **Revoca parziale di Q-5 (2026-10-10)**: «un ruolo ha sempre il soggetto acceso» non vale più; il giro monta la sincronizzazione dell'accesso sullo spegnimento del soggetto (S5 di `brief-db-accessi-area-clienti`) e scrive la sezione «Garanzie ritirate» col censimento dei lettori lato DB |
| D-SP-2 | «Almeno un contatto, di qualunque contesto, sempre». Il presidio passa su `contatti` (differito, alla cancellazione e al cambio di soggetto), con `E_SOGGETTO_NO_CONTATTI` e il campo; il guard sul soggetto resta sulla sola nascita; il messaggio dice «almeno un contatto» e il ramo «con un recapito» esce dal corpo |
| D-SP-3 | `soggetti.default_contatto_id` si ritira. Le due viste e `fn_get_soggetto_dati_by_ruolo` lo leggono dal contatto predefinito del contesto del soggetto, con lo stesso nome in uscita; il punto 4 di `trgfn_contatti_set_default_contatto` esce |
| D-SP-4 | I due primi contatti concorrenti: qui, col lucchetto sulla riga del soggetto prima della domanda «il contesto ha un predefinito?». L'unità catastale lasciata da un'istanza cancellata: fuori da questo brief, nel [registro dei residui](registro-residui-aperti.md) (§«L'unità catastale lasciata da un'istanza cancellata») |

Nessuna decisione successiva nel brief o nei vicini corregge le proposte (verificato il 2026-12-01).
