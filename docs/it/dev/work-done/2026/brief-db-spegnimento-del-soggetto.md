# Brief DB — Lo spegnimento del soggetto e il contatto obbligatorio

## ⏭️ Chi riparte — aggiornato al 2026-12-02

**Chiuso e archiviato il 2026-12-02.** D-SP-BE-1 = «no» (Tid): l'interfaccia non spegne il soggetto, e la guida
lo dice (§7.3). Il §5.3 è fatto e provato sul DB vero (§7). Nessun residuo.
Il giro `20261201-16` … `-29` è applicato, `db-ci-apply` fatto, pgTAP verdi, doc rigenerata (§6.3).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | ✅ Il via all'analisi (2026-12-01) | — | — |
| 2 | sessione DB | ✅ L'analisi sul catalogo, la storia, le guide con esito, le proposte (2026-12-01) | §4 | 1 |
| 3 | Tid | ✅ Le decisioni D-SP-1 … D-SP-4 (2026-12-01), rivedute dalla revisione critica (§4.10, 2026-12-02) | §5.1 | 2 |
| 4 | Tid | ✅ Il via al giro (2026-12-02), range `20261201-16` … `-29` | — | 3 |
| 5 | sessione DB | ✅ Il giro scritto e provato sullo scratch, guide e note, la sezione «Garanzie ritirate» (2026-12-02) | §6 | 4 |
| 5-bis | Tid | ✅ Il migrate del giro, `db-ci-apply`, i pgTAP del §6.3, la doc rigenerata (2026-12-02) | §6.3 | 5 |
| 5-ter | sessione DB | ✅ Il commit del giro e del brief (2026-12-02) | §6.1 | 5-bis |
| 6 | team BE/FE | ✅ I codici nell'envelope, i censimenti dei lettori, la risposta sulla strada per spegnere (2026-12-02) | §7 | 5-ter |
| 7 | Tid | ✅ D-SP-BE-1 = «no» (2026-12-02): la strada per spegnere dall'interfaccia non si costruisce | §7.3 | 6 |
| 8 | team BE/FE | ✅ La guida aggiornata, la suite Django, l'archiviazione (2026-12-02) | §7.3 | 7 |

**Decisioni aperte di Tid:** nessuna.
**Da committare:** il lavoro BE del §7 (branch `dev/backend-tid`): policy rigenerate, due ripieghi, il test
`test_spegnimento_soggetto_db`, il test del predefinito senza la colonna ritirata, un commento del repository; la
riga della guida (§7.3), l'archiviazione, PROJECT_CONTEXT e i rimandi dei brief vicini.

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-01. **A chi:** Tid, team DB, team BE/FE (§2).
> **Origine:** T6 di [brief-db-revisione-anagrafiche](../../work-in-progress/brief-db-revisione-anagrafiche.md) §17 (S39, S45), più il debito
> del giro T7b ([brief-db-revisione-anagrafiche-storia](brief-db-revisione-anagrafiche-storia.md)
> §22.7). Aperto il 2026-12-01 (Tid: la revisione torna alla documentazione, i temi di modello ai loro brief).
> **Brief vicini verificati** (2026-12-01): [brief-db-accessi-area-clienti](../../work-in-progress/brief-db-accessi-area-clienti.md) spegne la
> veste e la credenziale, non il soggetto: S39 lo tocca dove `risorse_umane` ha `attivo`, e l'analisi deve leggere il
> suo §5.4 («che cosa vuol dire `ATTIVO`»). [brief-db-reseller](../../work-in-progress/brief-db-reseller.md) ha lo spegnimento del ruolo
> reseller (`trgfn_resellers_guard_attivo`): un ruolo, non il soggetto. Nel
> [registro dei residui](../../work-in-progress/registro-residui-aperti.md) nessuna voce sullo spegnimento del soggetto o sui contatti.
> Nessun brief aperto copre il tema.
> **Guide trovate** (`scripts/guide_coinvolte.py --oggetti anagrafiche.soggetti anagrafiche.contatti
> anagrafiche.trgfn_soggetti_guard_soggetto_contatti`, 2026-12-01): [gestione-dei-contatti](../../../guide/gestione-dei-contatti.md),
> [soggetti-e-ruoli-anagrafici](../../../guide/soggetti-e-ruoli-anagrafici.md),
> [risorse-umane-e-accessi](../../../guide/risorse-umane-e-accessi.md), `generazione-cliente`,
> `gestione-delle-istanze-utility`, `gestione-pratiche`, `messaggi-audit`, `pgtap-come-si-scrive-un-test`; le note di
> dominio `_contatto-predefinito` e `_sincronizzazione-accesso`. **Guide verificate** (2026-12-01): l'esito, guida
> per guida, è nel §4.4.

## 0. Il piano da percorrere

Si spunta una voce quando è fatta, nello stesso turno, con la data.

* [x] Il brief aperto, con le segnalazioni e il debito ereditato (2026-12-01)
* [x] Il via di Tid all'analisi (2026-12-01)
* [x] L'analisi sul catalogo, la storia delle decisioni, le guide con esito, le proposte (§4, 2026-12-01)
* [x] Le decisioni di Tid (2026-12-01, §5.1)
* [x] La revisione critica delle decisioni, chiusa da Tid (§4.10, 2026-12-02)
* [x] Il via di Tid al giro, e il range: `20261201-16` … `-29`, occupato con uno scheletro per numero (2026-12-02)
* [x] Il giro scritto e provato sullo scratch (§6, 2026-12-02)
* [x] Il giro applicato da Tid (migrate e `db-ci-apply`), i pgTAP del §6.3 verdi, la doc rigenerata (2026-12-02)
* [x] Il commit del giro (2026-12-02)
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
| [gestione-dei-contatti](../../../guide/gestione-dei-contatti.md) §«Il soggetto ha almeno un contatto», §«Il contatto predefinito» | **coerente** con il catalogo di oggi: i due buchi li dichiara con un ⚠️, come limiti e non come scelte. Con D-SP-2 resta **indietro** (si aggiorna nel giro); con D-SP-3 la frase sul puntatore è **contraddetta** (decide Tid, sotto) |
| [soggetti-e-ruoli-anagrafici](../../../guide/soggetti-e-ruoli-anagrafici.md) §«Un soggetto non si disattiva finché ha figli», §«Il ruolo acceso» | **coerente** oggi («oggi nessun soggetto arriva a spegnersi» è scritto come conseguenza, non come scelta). **Contraddetta** da D-SP-1: «Il soggetto non conta, perché è acceso per costruzione» cade |
| [risorse-umane-e-accessi](../../../guide/risorse-umane-e-accessi.md) §sincronizzazione («Lo spegnimento del soggetto non chiama la sync, ma non si raggiunge») | **coerente** oggi; **contraddetta** da D-SP-1: il caso si raggiunge, la sync va montata |
| nota [_sincronizzazione-accesso](../../../dbzero/anagrafiche/_sincronizzazione-accesso.md) («Il soggetto spento») | come la guida sopra |
| nota [_contatto-predefinito](../../../dbzero/anagrafiche/_contatto-predefinito.md) §«Il soggetto punta al suo predefinito» | **coerente** oggi («non si svuota mai» è descritto); **contraddetta** da D-SP-3 |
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
* ⚠️ *(rivista da Tid, §4.8: non vale; decide il §5.1)* **(c) proposta: il soggetto è l'interruttore dei ruoli che non ne hanno uno.** Blocca solo il ruolo con una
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

> ⚠️ **Superata dal §5.2** (2026-12-01): scritta sulla (c) di D-SP-1, che Tid ha rivisto.

Un giro DB solo: i cinque `block_deact` ritirati (D-SP-1), il blocco dei ruoli sui ruoli accesi e la vista dello
stato col soggetto (D-SP-1 c), la sync dell'accesso sul soggetto spento, il guard del contatto spostato (D-SP-2), il
puntatore ritirato con le due viste e la funzione (D-SP-3), il lucchetto del predefinito (D-SP-4); pgTAP che
**costruiscono** i casi (soggetto con figlie obbligatorie che si spegne, ultimo contatto cancellato per contesto,
predefinito spostato, credenziale spenta col soggetto); le guide e le due note nello stesso giro. Poi un passaggio
unico al BE/FE: il codice `E_SOGGETTO_NO_CONTATTI` sulla cancellazione, i due censimenti di lettori, la strada per
spegnere un soggetto dall'interfaccia (se c'è e cosa mostra).

### 4.7 Le decisioni (Tid, 2026-12-01: «accetto le proposte, D-SP-1 con la (c)»)

> ⚠️ **Il testo definitivo è nel §5.1.** Qui la prima risposta di Tid, com'era.

| # | Decisione |
| --- | --- |
| D-SP-1 | ⚠️ **Rivista da Tid lo stesso giorno (§4.8, decisa al §4.9): la (c) non vale più**, un soggetto non si spegne con un ruolo attivo, di qualunque tipo. Testo di prima: **(c).** Il soggetto spento non entra in niente di nuovo, resta leggibile e congelato. Non bloccano più: `contatti`, `dati_societari`, `indirizzi_soggetti`, `soggetti_conti_bancari`, `soggetti_titoli_iva`. Bloccano: `risorse_umane` attive, `istanze_utilities` e `pratiche` finché esistono, e i ruoli con una specializzazione **accesa**. Il soggetto è l'interruttore dei ruoli senza specializzazione: `vw_soggetti_ruoli_stato.acceso` prende la condizione del soggetto attivo. ⛔ **Revoca parziale di Q-5 (2026-10-10)**: «un ruolo ha sempre il soggetto acceso» non vale più; il giro monta la sincronizzazione dell'accesso sullo spegnimento del soggetto (S5 di `brief-db-accessi-area-clienti`) e scrive la sezione «Garanzie ritirate» col censimento dei lettori lato DB |
| D-SP-2 | «Almeno un contatto, di qualunque contesto, sempre». Il presidio passa su `contatti` (differito, alla cancellazione e al cambio di soggetto), con `E_SOGGETTO_NO_CONTATTI` e il campo; il guard sul soggetto resta sulla sola nascita; il messaggio dice «almeno un contatto» e il ramo «con un recapito» esce dal corpo |
| D-SP-3 | `soggetti.default_contatto_id` si ritira. Le due viste e `fn_get_soggetto_dati_by_ruolo` lo leggono dal contatto predefinito del contesto del soggetto, con lo stesso nome in uscita; il punto 4 di `trgfn_contatti_set_default_contatto` esce |
| D-SP-4 | I due primi contatti concorrenti: qui, col lucchetto sulla riga del soggetto prima della domanda «il contesto ha un predefinito?». L'unità catastale lasciata da un'istanza cancellata: fuori da questo brief, nel [registro dei residui](../../work-in-progress/registro-residui-aperti.md) (§«L'unità catastale lasciata da un'istanza cancellata») |

Nessuna decisione successiva nel brief o nei vicini corregge le proposte (verificato il 2026-12-01).

### 4.8 Le domande di Tid sulle decisioni, e che cosa dice la storia (2026-12-01)

Tid ha chiesto, dopo il §4.7: (1) un soggetto non si spegne con un ruolo **attivo**, di qualunque tipo, non solo cliente
e fornitore; e che cosa sarebbe il ritiro (`obsoleto_dal`); (2) se la cancellazione dei contatti era stata permessa
proprio per poter spegnere il soggetto; (3) se il puntatore del soggetto aveva uno scopo; (4) il problema dei contatti
concorrenti si risolve qui.

**(1) Il ruolo attivo.** La regola di Tid è la (b) del §4.5, ed è quella che regge su Q-5: **«un ruolo acceso ha
sempre il soggetto acceso»**. Q-5 non si revoca, si precisa: un ruolo **spento** può avere il soggetto spento, e i
lettori che Q-5 ha ripulito vedono il soggetto spento solo coi ruoli già spenti. Restano da fare la sincronizzazione
dell'accesso sul soggetto spento (S5: la veste di un ruolo spento può essere ancora accesa) e la condizione del
soggetto in `vw_soggetti_ruoli_stato`, che costa poco e la rende vera anche da sola.

⚠️ **Il controesempio, sul modello**: i ruoli **senza interruttore** (venditore, distributore, processo automatico,
gestore) sono accesi finché esistono (`vw_soggetti_ruoli_stato`: `specializzazione IS NULL → acceso`), e un ruolo
che un documento nomina non si cancella: `vendite.ordini.agente_soggetto_ruolo_id` nomina il ruolo venditore. Un
agente che ha un ordine non si spegnerebbe mai, nemmeno dopo aver smesso di lavorare. **D-SP-1-R**:

* **(i)** si accetta: i ruoli senza interruttore bloccano finché esistono; si spegne il soggetto che non li ha, o che
  può cancellarli. Si scrive nella guida come limite.

**Il ritiro (`obsoleto_dal`)** non è proposto. È l'altra forma di «non più»: la riga **resta accesa** per ciò che ha
in corso e **non si propone per il nuovo**. Esiste su `emittenti_fiscali` (un'azienda ritirata incassa e rettifica, ma
non apre contratti nuovi), sui conti bancari, sugli articoli e sulle voci di catalogo; il blocco lo riconosce
(`E_ATTIVO_BLOCK_SI_RITIRA`: «non si spegne, si ritira con una data»). Sul soggetto vorrebbe dire «un ex cliente con
scadenze aperte resta in uso per incassarle, ma non si sceglie per un ordine nuovo»: oggi lo fa già lo stato del
**ruolo** (il cliente spento, il fornitore bloccato), che è il livello giusto, perché lo stesso soggetto può restare
fornitore mentre smette di essere cliente. Un ritiro del soggetto sarebbe una seconda sede della stessa domanda.

**D-SP-1-F — le figlie che non bloccano.** I nove blocchi non nascono da una decisione sul soggetto: li genera
l'automazione `ATTIVO` (`dbops.fn_run_automations_attivo`, dal 2026-01-13) per ogni FK verso una tabella con
`attivo`. ⛔ Un trigger generato non si tocca con un DDL (`linee-guida-sql` §11.5): la strada è una riga in
`dbops.automazione_attivo_eccezioni`. **Il precedente c'è**: le righe di composizione di `ui` (Tid, 2026-11-08,
`brief-db-revisione-dbops` §23.12): «è una parte, non un'entità che dipende dal padre; senza attivo il padre non si
spegnerebbe mai; spegnere il padre spegne le parti». Contatti, dati societari e indirizzi sono la stessa cosa:
D-SP-1-F **completa** quella decisione, non ne prende una nuova.

⚠️ L'eccezione toglie **due** trigger, il blocco e il «richiede il padre attivo»: i contatti, i dati societari e gli
indirizzi di un soggetto spento si potranno ancora **modificare** (il congelamento del §4.5 cade per loro). Il
precedente lo accetta per le parti. Le strade:

* **(i)** l'eccezione come per `ui`: il soggetto spento tiene le sue parti modificabili (si corregge il telefono di
  un ex cliente);
* **(ii)** un'eccezione «solo blocco», che l'automazione oggi non ha: una variante del building block, per tenere il
  congelamento.

Proposta: la (i), che non costruisce niente di nuovo. Le figlie sono `contatti`, `dati_societari`,
`indirizzi_soggetti`, `soggetti_conti_bancari` (il legame al conto, con le sue date) e `soggetti_titoli_iva` (ha già
un `attivo`: blocca solo il titolo vigente; resta come oggi, se Tid preferisce, perché un titolo acceso su un soggetto
spento non serve a nessuno).

**(2) La cancellazione dei contatti e lo spegnimento: nessuna decisione li lega.** I contatti si sono sempre potuti
cancellare: nessun guard sulla cancellazione è mai esistito. D-T7b-2 (2026-11-25) ha scritto «cancellare l'ultimo
contatto del contesto passa» per un altro motivo: nessuna promozione automatica del predefinito. E la strada non
avrebbe funzionato: tolti tutti i contatti, è la scrittura dello spegnimento stesso (un `UPDATE` del soggetto) a
fermarsi su `E_SOGGETTO_NO_CONTATTI`. D-SP-2 non toglie niente che fosse stato deciso.

**(3) Il puntatore aveva due scopi, tutti e due già passati ad altri** (git, 2025):

| Data | Che cosa | Commit |
| --- | --- | --- |
| 2025-05-02 | `default_contatto_id NOT NULL`: era **il contatto obbligatorio** (il soggetto non nasceva senza); e `script.fn_get_contatto_fallback` lo usava come ultimo livello per scegliere il contatto da usare | `2217f57dc` (baseline) |
| 2025-06-20 | `NOT NULL` tolto (il soggetto si scrive prima dei suoi contatti) e, **nello stesso commit**, nasce il guard «almeno un contatto»: lo scopo 1 passa al guard | `694fdb944` |
| 2025-06-24 | La scelta del contatto da usare passa a `is_default` (`fn_get_contatti`): lo scopo 2 esce dal puntatore | `b36dc2cf0`, `5f9c1ab3b` |
| da allora | Lo scrive solo il trigger del predefinito; lo espone `fn_get_soggetto_dati_by_ruolo` (profilo utente: «ogni FK del soggetto è esposta») e lo citano le due viste | — |

D-SP-3 resta: il ritiro non toglie uno scopo, toglie una copia rimasta dopo che gli scopi sono passati altrove. Il
profilo utente (BE/FE) lo riceve ancora con lo stesso nome, letto dal contatto.

**(4)** Confermato: i due primi contatti concorrenti si risolvono in questo giro (D-SP-4).

### 4.9 D-SP-1 decisa (Tid, 2026-12-01: «(i) per tutte e due»)

> ⚠️ **Il testo definitivo è nel §5.1**, con tutte le altre decisioni.

| # | Decisione |
| --- | --- |
| D-SP-1 | Il soggetto spento non entra in niente di nuovo e resta leggibile. **Un ruolo acceso blocca lo spegnimento, di qualunque tipo** (`vw_soggetti_ruoli_stato.acceso`); bloccano anche le `risorse_umane` attive e, finché esistono, `istanze_utilities` e `pratiche`. Q-5 (2026-10-10) **non si revoca, si precisa**: «un ruolo acceso ha sempre il soggetto acceso». Il giro monta la sincronizzazione dell'accesso sullo spegnimento del soggetto (S5 di `brief-db-accessi-area-clienti`) e la condizione del soggetto in `vw_soggetti_ruoli_stato` |
| D-SP-1-R | **(i)**: i ruoli senza interruttore (venditore, distributore, processo automatico, gestore) bloccano finché esistono. Si scrive nella guida `soggetti-e-ruoli-anagrafici` come **limite**: un agente nominato da un ordine non si spegne |
| D-SP-1-F | **(i)**: `contatti`, `dati_societari`, `indirizzi_soggetti`, `soggetti_conti_bancari`, `soggetti_titoli_iva` entrano in `dbops.automazione_attivo_eccezioni` sulla FK verso `soggetti`, col motivo delle parti (completa la decisione del 2026-11-08, `brief-db-revisione-dbops` §23.12). Il ritiro dei trigger già generati lo fa l'automazione, non un DDL (§11.5). Le parti di un soggetto spento restano modificabili: si dichiara nelle guide |

Con queste, il piano del §4.6 cambia così: niente revoca di Q-5 e niente «soggetto interruttore dei ruoli»; le figlie
escono per eccezione dichiarata; la sezione «Garanzie ritirate» del giro censisce i lettori di «un soggetto con
contatti, dati societari, indirizzi è acceso» (oggi nessuno la dichiara) e di `soggetti.default_contatto_id` (D-SP-3).

### 4.10 La revisione critica delle decisioni (sessione DB e Tid, 2026-12-01 e 2026-12-02)

Rilettura del §5.1 sul catalogo di dbdev (`pg_get_viewdef`, `pg_trigger`, `pg_constraint`, la guida
`soggetti-e-ruoli-anagrafici` §«Il ruolo acceso»). Le risposte di Tid accanto.

| # | Che cosa si è trovato | Tid (2026-12-01) |
| --- | --- | --- |
| R1 | ⛔ **Il cliente non ha interruttore**: `vw_soggetti_ruoli_stato` non ha CL né BANK_B fra le specializzazioni, e li dà accesi finché esistono (lo stato è del singolo cliente, non del ruolo). Il §4.5 (b) li metteva fra i ruoli con interruttore: errato. I ruoli senza interruttore sono sei (CL, BANK_B, VE, DI, PROC_AUTO, GE), non quattro; e l'argomento del §4.8 contro il ritiro («lo fa lo stato del ruolo, il cliente spento») cade per il cliente | **Si accetta il limite**: il soggetto è un censimento di pochi dati anagrafici e può non spegnersi mai; il «non più» sta sul cliente, che ha la data di fine attività e lo stato. D-SP-1-R si corregge coi sei ruoli |
| R2 | ⛔ `istanze_utilities` e `pratiche.pratiche` bloccano finché esistono, anche cessate o chiuse: il soggetto che ne ha avuta una non si spegne, per costruzione. Il §5.1 non lo dichiarava | **Limite dichiarato**, come R1: il soggetto che ha avuto un'istanza o una pratica, anche cessata o chiusa, non si spegne |
| R3 | ⛔ **Il ruolo si riaccende sul soggetto spento**: nessuna specializzazione (`fornitori`, `vettori`, `psp`, `emittenti_fiscali`, `resellers`) richiede il soggetto attivo; solo `risorse_umane`, per la FK diretta. La condizione del soggetto nella vista nasconde il caso, non lo impedisce | **Si presidia, per tutti i ruoli**: un ruolo si accende (nasce acceso, o passa ad acceso) solo su un soggetto acceso |
| R4 | ⚠️ Il guard «un ruolo acceso blocca» che legge `vw_soggetti_ruoli_stato.acceso`, con dentro la condizione del soggetto, se è AFTER o differito vede il soggetto già spento e non ferma niente | **Deve funzionare sulle regole stabilite**: il guard legge lo stato della specializzazione (o la nascita, per i ruoli senza interruttore), mai un `acceso` che dipende dal soggetto stesso |
| R5 | ⚠️ `soggetti_titoli_iva` ha `attivo`: il precedente di `ui` (righe di composizione **senza** `attivo`) non la copre, e in eccezione ammetterebbe un titolo IVA acceso, anche nuovo, su un soggetto spento | **Esce da D-SP-1-F**: i titoli IVA restano col blocco e il «richiede il padre attivo» generati |
| R6 | ⚠️ Per `soggetti_ruoli` il §5.2 mette la FK in eccezione e rimonta a mano il «richiede il padre attivo»: una copia del building block generato, cioè la (ii) di D-SP-1-F costruita fuori dal BB | **Variante del building block**: un'eccezione «solo blocco» nell'automazione `ATTIVO`; per `soggetti_ruoli` esce il blocco generato e il «richiede il padre attivo» resta generato |
| R7 | ⚠️ Il guard differito di D-SP-2 ha una gara: due transazioni cancellano ciascuna l'ultimo contatto di un contesto diverso, ciascuna vede ancora quello dell'altra, il soggetto resta senza contatti. Il lucchetto di D-SP-4 copre solo l'inserimento | **Il lucchetto anche qui**: il guard prende la riga del soggetto `FOR UPDATE` prima di contare |
| R8 | ⚠️ D-SP-2 allinea il messaggio al corpo («almeno un contatto»): nessun `CHECK` su `contatti` chiede un recapito, la regola si soddisfa con un contatto che ha solo un nome. L'alternativa è il corpo allineato al messaggio («almeno un contatto con un recapito») | **Resta la (a), «almeno un contatto»**, verificato sul controesempio: `script.fn_applica_crea_utente_tecnico` crea il soggetto del processo automatico con un contatto predefinito **senza canali**, di proposito («un processo canali non ne ha»). La regola chiede un riferimento, non la raggiungibilità |

Minori, da correggere nel giro: Q-5 «si precisa» è una **revoca parziale** (ammette un ruolo spento col soggetto
spento) e si chiama così; `fn_veste_utilizzabile` non legge lo stato del ruolo, quindi la veste di un fornitore spento
resta utilizzabile finché il soggetto è acceso (resta di S5, `brief-db-accessi-area-clienti`); il §4.3 data il guard dei
contatti al 2025-11, il §4.8 al 2025-06-20 (`694fdb944`): vale la seconda.

## 5. Le decisioni, tutte (definitive al 2026-12-01)

Prese da Tid il 2026-12-01 in quattro passaggi (§4.7, §4.8, §4.9, la revisione critica del §4.10); qui il testo che
vale. Nessuna decisione successiva, nel brief o nei vicini, le corregge.

### 5.1 Le decisioni

| # | Decisione |
| --- | --- |
| D-SP-1 | **Che cosa vuol dire spegnere un soggetto.** Il soggetto spento (`soggetti.attivo = false`, la colonna che c'è) non entra in niente di nuovo e resta leggibile. **Un ruolo acceso blocca lo spegnimento, di qualunque tipo**: quello con interruttore (FO, EF, RE, VT, PSP, RIS_UMANA) finché la sua specializzazione è accesa, quello senza (CL, BANK_B, VE, DI, PROC_AUTO, GE) finché esiste. Bloccano anche le `risorse_umane` attive e, finché esistono, `istanze_utilities` e `pratiche.pratiche`. ⛔ **Revoca parziale di Q-5 (2026-10-10)**: il modello ammette ora un ruolo **spento** col soggetto spento; resta «un ruolo acceso ha sempre il soggetto acceso». Il ritiro (`obsoleto_dal`) sul soggetto non si fa: il «non più» sta sul ruolo (il cliente ha la data di fine attività e lo stato) |
| D-SP-1-R | **Limite dichiarato** (§4.10 R1, R2): il soggetto è un censimento di pochi dati anagrafici, e può non spegnersi mai. Non si spegne il soggetto che ha un ruolo senza interruttore (un ex cliente, un agente nominato da un ordine), né quello che ha avuto un'istanza o una pratica, anche cessata o chiusa. Si scrive nella guida `soggetti-e-ruoli-anagrafici` come limite |
| D-SP-1-A | **Un ruolo si accende solo su un soggetto acceso, per tutti i ruoli** (§4.10 R3): la nascita del ruolo (il «richiede il padre attivo» generato su `soggetti_ruoli`, che resta) e l'accensione della specializzazione (nascita accesa o passaggio ad acceso, su ogni specializzazione con `attivo`). Con l'invariante presidiato dai due lati, `vw_soggetti_ruoli_stato` **non** prende la condizione del soggetto: non serve, e renderebbe circolare il guard dello spegnimento (R4) |
| D-SP-1-B | **Il guard dello spegnimento** (§4.10 R4) legge lo stato della specializzazione, o l'esistenza del ruolo senza interruttore: mai un `acceso` che dipende dal soggetto che si sta spegnendo |
| D-SP-1-F | **Le parti del soggetto non bloccano**: `contatti`, `dati_societari`, `indirizzi_soggetti`, `soggetti_conti_bancari` entrano in `dbops.automazione_attivo_eccezioni` sulla loro FK verso `soggetti`, col motivo delle parti; completa la decisione del 2026-11-08 sulle righe di composizione (`brief-db-revisione-dbops` §23.12). Le parti di un soggetto spento restano modificabili, e le guide lo dicono. **`soggetti_titoli_iva` resta com'è** (§4.10 R5): ha `attivo`, il blocco conta solo i titoli vigenti, e un titolo IVA non si accende su un soggetto spento. I trigger già generati li ritira l'automazione, non un DDL (`linee-guida-sql` §11.5) |
| D-SP-1-V | **L'eccezione «solo blocco»** (§4.10 R6): una variante del building block dell'automazione `ATTIVO`, che toglie il blocco generato e lascia il «richiede il padre attivo». La usa la FK `soggetti_ruoli → soggetti`; il blocco dei ruoli accesi lo dice il guard di D-SP-1-B |
| D-SP-2 | **Il contatto obbligatorio**: «almeno un contatto, di qualunque contesto, sempre». Il presidio passa su `contatti`, differito, alla cancellazione e al cambio di soggetto, con `E_SOGGETTO_NO_CONTATTI` e il campo: è il codice parlante che il BE aspetta. Il guard prende la riga del soggetto `FOR UPDATE` prima di contare (§4.10 R7: due cancellazioni concorrenti). Il guard sul soggetto resta sulla sola nascita. Il messaggio dice «almeno un contatto», e il ramo «con un recapito» esce dal corpo: la regola chiede un riferimento, non la raggiungibilità (§4.10 R8: il processo automatico nasce con un predefinito senza canali, di proposito). La cascata della cancellazione del soggetto passa |
| D-SP-3 | **`soggetti.default_contatto_id` si ritira.** I due scopi che aveva (il contatto obbligatorio, la scelta del contatto da usare) sono passati ad altri nel 2025 (§4.8): resta una copia del predefinito, ed è la copia che sbaglia. Le due viste (`vw_soggetti_ruoli_dettaglio`, `vw_risorse_umane_dettaglio`) e `script.fn_get_soggetto_dati_by_ruolo` lo leggono dal contatto predefinito del contesto del soggetto, con lo **stesso nome** in uscita; il punto 4 di `trgfn_contatti_set_default_contatto` esce, con la colonna e la sua FK |
| D-SP-4 | **I due primi contatti concorrenti** si risolvono qui: `trgfn_contatti_set_default_contatto` prende la riga del soggetto `FOR UPDATE` prima di chiedersi se il contesto ha un predefinito (lo stesso lucchetto di D-SP-2). **L'unità catastale lasciata da un'istanza cancellata** è fuori da questo brief, nel [registro dei residui](../../work-in-progress/registro-residui-aperti.md) |

### 5.2 Il giro (uno solo, al via di Tid)

* **Lo spegnimento**: la variante «solo blocco» dell'automazione (D-SP-1-V), con la sua riga per `soggetti_ruoli`; le
  quattro righe di `automazione_attivo_eccezioni` delle parti (D-SP-1-F); il guard del soggetto che blocca sui ruoli
  accesi (D-SP-1-B); la sincronizzazione dell'accesso sullo spegnimento del soggetto (S5 di
  `brief-db-accessi-area-clienti`);
* **l'accensione dei ruoli** (D-SP-1-A): il guard sulle specializzazioni con `attivo` (fornitori, emittenti fiscali,
  reseller, vettori, PSP, risorse umane), alla nascita accesa e al passaggio ad acceso; un building block solo, se le
  copie sono più d'una (regola del 2);
* **il contatto obbligatorio** (D-SP-2): il guard su `contatti` col lucchetto, il guard del soggetto sulla sola
  nascita, il messaggio;
* **il puntatore** (D-SP-3): le due viste e la funzione, il trigger del predefinito, la colonna e la FK;
* **il lucchetto** del predefinito (D-SP-4);
* **pgTAP che costruiscono i casi**: un soggetto con contatti, dati societari e indirizzi che si spegne; un ruolo
  acceso che lo ferma, con e senza interruttore; il titolo IVA vigente che lo ferma; il ruolo che non si riaccende sul
  soggetto spento; l'ultimo contatto cancellato, per contesto; due cancellazioni concorrenti degli ultimi contatti (se
  pgTAP non sa fare due sessioni, si prova il lucchetto e lo si dichiara); il predefinito spostato dal contesto del
  soggetto; la credenziale che si spegne col soggetto; due contatti nati insieme;
* **le guide e le note nello stesso giro**: `gestione-dei-contatti`, `soggetti-e-ruoli-anagrafici` (il limite di
  D-SP-1-R; «Il soggetto non conta» si riscrive con D-SP-1-A), `risorse-umane-e-accessi`, `automazione-db` (la
  variante «solo blocco» e le eccezioni), le note `_contatto-predefinito` e `_sincronizzazione-accesso`;
* **la sezione «Garanzie ritirate»**: «un soggetto con contatti, dati societari, indirizzi o conti è acceso», «le parti
  di un soggetto spento non si scrivono», «il soggetto porta in riga il suo contatto predefinito», «un ruolo spento ha
  il soggetto acceso» (Q-5), ciascuna col censimento dei lettori lato DB e l'esito.

⚠️ Come si scrive la variante «solo blocco» lo dice la lettura di `automazione-db` all'inizio del giro: se la strada
cambia, la si scrive qui prima di costruire.

### 5.3 La richiesta al team BE/FE (una sola, a giro chiuso)

* `DELETE /soggetti/{id}/contatti/{contatto_id}/`: l'ultimo contatto del soggetto risponde `E_SOGGETTO_NO_CONTATTI`
  (`DATO_ERRATO`) con la sua frase, al posto di `E_DATABASE`. ⚠️ **Senza campo**: la regola è sulle righe, non su
  una colonna; il soggetto è nel contesto (`soggetto_id`). L'ultimo contatto **del contesto** del soggetto, con altri
  contatti altrove, ora passa. Lo stesso codice esce da ogni strada che cancella un contatto o lo sposta su un altro
  soggetto, al COMMIT;
* lo spegnimento del soggetto con un ruolo acceso risponde `E_SOGGETTO_RUOLI_ACCESI` (`CONFLITTO_STATO`, campo
  `attivo`, la frase dice quanti e quali ruoli);
* l'accensione di una specializzazione (fornitore, azienda, vettore, PSP, reseller) su un soggetto spento risponde
  `E_RUOLO_SOGGETTO_SPENTO` (`CONFLITTO_STATO`, campo `attivo`): censisci gli endpoint che accendono o creano una
  specializzazione;
* censisci i lettori di `soggetti.default_contatto_id` letto dalla tabella (le viste e la funzione lo danno ancora,
  con lo stesso nome);
* censisci i lettori di `soggetti.attivo` e di `vw_soggetti_ruoli_stato` che contano su «un soggetto con contatti,
  indirizzi, dati societari o conti è acceso» e su «un ruolo spento ha il soggetto acceso»;
* la strada per spegnere un soggetto dall'interfaccia: se c'è, e che cosa mostra quando un ruolo acceso, un'istanza o
  una pratica la fermano.


## 6. Il giro (sessione DB, 2026-12-02)

### 6.1 Che cosa c'è

| ChangeSet | Che cosa | Decisione |
| --- | --- | --- |
| `20261201-16` | `dbops.automazione_attivo_eccezioni.solo_blocco` | D-SP-1-V |
| `-17` | `dbops.fn_attivo_fk_esclusa` risponde `ECCEZIONE_SOLO_BLOCCO` | D-SP-1-V |
| `-18` | `dbops.fn_ritira_attivo_eccezioni`: di un'eccezione solo blocco toglie il block e lascia il require | D-SP-1-V |
| `-19` | `dbops.fn_run_automations_attivo`: per un'eccezione solo blocco genera il require e salta il block | D-SP-1-V |
| `-20` | `anagrafiche.trgfn_soggetti_guard_ruoli_accesi` (BEFORE UPDATE, da acceso a spento): `E_SOGGETTO_RUOLI_ACCESI` | D-SP-1, D-SP-1-B |
| `-21` | `anagrafiche.trgfn_specializzazione_guard_soggetto_acceso`, fase `z10` su emittenti, fornitori, PSP, reseller, vettori: `E_RUOLO_SOGGETTO_SPENTO` | D-SP-1-A |
| `-22` | `anagrafiche.trgfn_soggetti_sync_auth_user_active` (AFTER UPDATE, `attivo` cambiato) | D-SP-1 (S5) |
| `-23` | il contatto obbligatorio sul soggetto solo alla nascita, senza il ramo del recapito | D-SP-2 |
| `-24` | `anagrafiche.trgfn_contatti_guard_soggetto_senza_contatti` (differito, DELETE e cambio di soggetto, col lucchetto) | D-SP-2 |
| `-25` | `anagrafiche.trgfn_contatti_set_default_contatto`: il lucchetto, e niente più puntatore | D-SP-3, D-SP-4 |
| `-26`, `-27` | le due viste di dettaglio: `default_contatto_id` dal contatto predefinito, stesso nome | D-SP-3 |
| `-28` | `script.fn_get_soggetto_dati_by_ruolo`: idem | D-SP-3 |
| `-29` | si ritirano `soggetti.default_contatto_id` e `fk_contatti_anagrafiche` (preCondition: nessuna vista la legge) | D-SP-3 |

Fuori dai changeSet: il CSV delle eccezioni ATTIVO (colonna `solo_blocco`, cinque righe nuove) e il suo mirror
`20260925-49` (la colonna nell'elenco); il catalogo degli errori (`E_SOGGETTO_RUOLI_ACCESI` e
`E_RUOLO_SOGGETTO_SPENTO` nuovi, messaggi 1584 e 1585; `E_SOGGETTO_NO_CONTATTI` riscritto, «almeno un contatto»).

Scelte di forma, scritte nelle testate: il guard dell'accensione sta in fase `z10`, perché su ogni specializzazione
un trigger senza fase (`trg_<tabella>_guard_ruolo_*`) riscrive `soggetto_ruolo_id`; la risorsa umana non lo monta,
perché il require generato sulla sua FK `soggetto_id` la lega già; i lucchetti sono `FOR NO KEY UPDATE`, che non
fermano chi scrive una figlia del soggetto; `E_SOGGETTO_NO_CONTATTI` non ha campo né bersaglio (`config.tipi_entita`
non ha il soggetto).

### 6.2 Garanzie ritirate

| Oggetto | La proprietà che i lettori davano per scontata | Lettori lato DB, con l'esito |
| --- | --- | --- |
| i block ATTIVO di `contatti`, `dati_societari`, `indirizzi_soggetti`, `soggetti_conti_bancari` verso `soggetti` | «un soggetto con contatti, dati societari, indirizzi o conti è acceso» | nessun lettore la usa: i lettori di `soggetti.attivo` (`vw_soggetti_ruoli_dettaglio`, `vw_risorse_umane_dettaglio`, `script.fn_veste_utilizzabile`, `script.fn_get_soggetto_dati_by_ruolo`) espongono o chiedono l'attivo, non lo deducono dalle parti. **Non ne dipendono** |
| i require ATTIVO delle stesse quattro FK | «le parti di un soggetto spento non si scrivono» | nessuna funzione scrive una parte contando sul rifiuto; la scelta è di Tid (D-SP-1-F: si corregge il telefono di un ex fornitore). **Non ne dipendono** |
| il block ATTIVO di `soggetti_ruoli` verso `soggetti` (Q-5, revoca parziale) | «un ruolo, acceso o spento, ha il soggetto acceso» | resta «un ruolo **acceso** ha il soggetto acceso», presidiata dai due lati (`-20`, `-21`). La regola unica di chi si vede non legge `soggetti.attivo` (Q-5): il ruolo spento di un soggetto spento si tratta come ogni ruolo spento (commento di `script/test-search-regola-unica-visibile-v1` riscritto). `script.fn_veste_utilizzabile` legge già il soggetto (D-3). La sincronizzazione dell'accesso **si adegua** (`-22`) |
| `soggetti.default_contatto_id` | «il soggetto porta in riga il suo predefinito» | le due viste e la funzione del profilo **si adeguano** (`-26` … `-28`), lo scrittore pure (`-25`); `anagrafiche/test-contatti-soggetto-cliente` legge dalla vista. Nessun altro lettore (pg_depend, corpi vivi, pgTAP, 80_data) |
| il guard del contatto obbligatorio su ogni UPDATE del soggetto | «un soggetto modificato ha un contatto» | la regola ora vale sempre, dal contatto che se ne va (`-24`): la proprietà è più forte di prima, non più debole |

### 6.3 Le prove, e che cosa resta a Tid

Sullo scratch (`zeroerp_ruoli`), coi 14 changeSet in fila, i mirror simulati (eccezioni, catalogo errori) e il giro
`ci_apply` simulato in coda, in transazione annullata (2026-12-02):

* `anagrafiche/test-spegnimento-soggetto-v1` (nuovo, plan 19): **19 ok**;
* adeguati e verdi: `dbops/test-automazione-attivo-eccezioni-v1` (test 9 riscritto, test 10 nuovo: plan 10, 10 ok),
  `anagrafiche/test-contatti-soggetto-cliente` (test 7 dalla vista, 12 ok), `script/test-search-regola-unica-visibile-v1`
  (solo il commento, 17 ok);
* 21 pgTAP che toccano gli stessi oggetti, verdi prima e dopo con lo stesso conteggio;
* ⚠️ due **rossi preesistenti** sullo scratch, identici prima e dopo il giro, non di questo cantiere:
  `anagrafiche/test-identita-digitali-guard-coerenza` (la fixture pesca un soggetto, e sullo scratch ne trova uno
  senza la residenza: interrotto al test 1, quindi non prova niente) e `anagrafiche/test-sync-auth-user-is-active-multi-role`
  (test 3a: `t` contro `true`);
* guardrail delle forme, dei COMMENT, di `runOnChange`, delle DDL sui trigger generati, delle preCondition: verdi.

Non provato nel pgTAP, dichiarato: le due concorrenze (una sessione sola: si prova la forma dei lucchetti) e la
credenziale spenta col soggetto (nessuna fabbrica costruisce la veste del portale di un fornitore: si prova il
montaggio del trigger).

**A Tid:** il migrate; poi `db-ci-apply`, perché i block generati delle quattro parti e di `soggetti_ruoli` li ritira
il giro delle automazioni e non un changeSet (§11.5). Fino a quel giro sul database di sviluppo il block generato di
`soggetti_ruoli` resta, e parla dopo il guard nuovo (`a10_guard_ruoli_accesi` < `a10_soggetti_ruoli_block`). Poi i
pgTAP del giro: `anagrafiche/test-spegnimento-soggetto-v1`, `dbops/test-automazione-attivo-eccezioni-v1`,
`anagrafiche/test-contatti-soggetto-cliente`.

**Esito su dbdev** (Tid, 2026-12-02): migrate e `db-ci-apply` fatti, i pgTAP del giro verdi, la doc auto-generata
rigenerata. Riletto sul catalogo lo stesso giorno: sul soggetto restano i soli block di istanze, pratiche, risorse
umane e titoli IVA; `soggetti.default_contatto_id` non c'è più; il require generato di `soggetti_ruoli` verso
`soggetti` c'è ancora.

## 7. La risposta del team BE/FE (`dev/backend-tid`, 2026-12-02)

### 7.1 I tre codici, dalle strade del backend

I tre codici arrivano all'envelope col loro codice, la loro classe e il loro campo (`E_SOGGETTO_NO_CONTATTI` non ne
ha: la regola è sulle righe), **senza codice dedicato** nel
backend: il P0001 di `script.fn_log_and_raise_error` non è un `IntegrityError`, quindi né
`create_with_constraint_mapping` (vettore, PSP, fornitore) né `translate_db_errors` (emittente) lo coprono con un
altro codice, e lo traduce `ErrorTranslator` dal campo strutturato. Mancava la registrazione:

* `error_policies_generated.py` rigenerato dal catalogo (`E_SOGGETTO_RUOLI_ACCESI`, `E_RUOLO_SOGGETTO_SPENTO`,
  tutti e due `CONFLITTO_STATO`); nessuna classe esistente spostata, `--check` pulito;
* i due ripieghi senza segnaposto in `error_messages_fallback.py`; quello di `E_SOGGETTO_NO_CONTATTI` c'era già, e
  dice già «almeno un contatto».

La DELETE del contatto gira in autocommit (`ATOMIC_REQUESTS` spento): il guard differito parla alla fine della
`execute` stessa, e l'errore esce dalla view come ogni altro rifiuto del DB.

Provato sul DB vero in `anagrafiche/tests/db/test_spegnimento_soggetto_db.py` (5 test, transazione annullata; il
guard differito chiamato col suo `SET CONSTRAINTS … IMMEDIATE`, non `ALL`):

| Strada | Esito |
| --- | --- |
| `SoggettiService.delete_contatto` sull'unico contatto | `E_SOGGETTO_NO_CONTATTI`, 400, nessun campo, «almeno un contatto» |
| la stessa, con un contatto del ruolo di fornitore accanto | passa |
| `UPDATE soggetti SET attivo = false` con un vettore acceso | `E_SOGGETTO_RUOLI_ACCESI`, 409, campo `attivo` |
| `SpecializzazioniService(SPEC_VETTORE).aggiorna(attivo = true)` su soggetto spento | `E_RUOLO_SOGGETTO_SPENTO`, 409, campo `attivo` |
| `SoggettiService.delete_contatto_ruolo` sull'ultimo contatto rimasto, del ruolo | `E_SOGGETTO_NO_CONTATTI`, 400, nessun campo |

### 7.2 I censimenti

**Gli endpoint che creano o accendono una specializzazione** (rispondono `E_RUOLO_SOGGETTO_SPENTO` sul soggetto
spento): la nascita e la PATCH di `attivo` di fornitori (`FornitoriService`), emittenti fiscali
(`EmittentiFiscaliService`), vettori e PSP (`SpecializzazioniService`, rotte `views_vettori` e `pagamenti/views_psp`).
Il reseller **non ha endpoint**. Nessuno di questi traduce il P0001 in un altro codice.

**Gli endpoint che cancellano un contatto** (rispondono `E_SOGGETTO_NO_CONTATTI` sull'ultimo contatto del soggetto,
di qualunque contesto): `DELETE` del contatto del soggetto (`SoggettiContattiDetailView` →
`SoggettiService.delete_contatto`, provato sopra) e `DELETE` del contatto del ruolo o dell'istanza
(`RuoloContattiDetailView` → `SoggettiService.delete_contatto_ruolo`; fino al 2026-12-02 l'SQL stava nella view).
Il secondo, con D-SP-2, rifiuta quando il soggetto non ha contatti in nessun altro contesto; prima non rifiutava mai.
Tutti e due in autocommit, senza `try`: il P0001 arriva a `ErrorTranslator` come nel primo. Provato sul DB vero dal
test 5 di `test_spegnimento_soggetto_db` (`E_SOGGETTO_NO_CONTATTI`, 400); la cascata della lista del ruolo e
l'ownership della cancellazione in `tests/services/test_contatti_ruolo_service` (aggiunto dalla verifica del
2026-12-02, con lo spostamento della lista e della cancellazione dalla view al service). Nessun
endpoint sposta un contatto di soggetto (`CONTATTO_UPDATE_COLS` non ha `soggetto_id`).

| Garanzia ritirata | Lettori BE/FE | Esito |
| --- | --- | --- |
| `soggetti.default_contatto_id` letto dalla tabella | `tests/db/test_contatto_predefinito_db` (la leggeva dopo «rendi predefinito») | **si adegua**: la riga esce, il segno `is_default` è già verificato accanto. Il commento di `SoggettiRepository.rendi_predefinito_contatto` lo nominava: corretto. Le due viste e `fn_get_soggetto_dati_by_ruolo`: nessun lettore BE/FE legge il campo `default_contatto_id`. Il FE non lo nomina |
| «un soggetto con contatti, indirizzi, dati societari o conti è acceso» | nessuno: nessun file BE/FE legge `soggetti.attivo` (i `s.attivo` di magazzino, sorgenti e famiglie sono altre tabelle) | **non ne dipendono** |
| «un ruolo spento ha il soggetto acceso» | `SoggettiRepository` (lookup soggetti-ruoli, `solo_utilizzabili`): legge `vw_soggetti_ruoli_stato.utilizzabile` | **non ne dipende**: «utilizzabile» implica il ruolo acceso, e il ruolo acceso ha sempre il soggetto acceso (D-SP-1-A, presidiato dai due lati) |

Un'osservazione, non una garanzia ritirata: il ramo «senza ruolo» dello stesso lookup propone anche un soggetto
spento, su cui un ruolo nuovo non nasce (il require generato di `soggetti_ruoli`). Era vero anche prima del giro
(`soggetti.attivo` esisteva); diventa raggiungibile solo con una strada per spegnere (§7.3).

### 7.3 La strada per spegnere un soggetto — D-SP-BE-1

**Decisa da Tid il 2026-12-02: no.** La strada non si costruisce; la guida `soggetti-e-ruoli-anagrafici`
§«Lo spegnimento del soggetto» dice che l'interfaccia non spegne il soggetto. L'osservazione sul lookup dei soggetti
senza ruolo (§7.2) resta irraggiungibile dall'interfaccia, quindi non è un residuo. Sotto, l'analisi su cui si è
deciso.

**Non c'è.** `SOGGETTO_UPDATE_COLS` non ammette `attivo`, nessun endpoint lo scrive, e il FE non ha un comando: oggi
un soggetto si spegne solo dal database. Non c'è quindi niente che mostri i rifiuti di ruoli, istanze o pratiche.

Se la strada si costruisce, ecco che cosa serve:

* BE: un'azione sul soggetto (`attivo`), che lascia parlare il guard del DB (`E_SOGGETTO_RUOLI_ACCESI`, e il block
  ATTIVO di istanze, pratiche, risorse umane, titoli IVA, che parlano col loro codice). Il trigger `-22` spegne le
  credenziali delle vesti: la strada deve anche **chiudere le sessioni** e invalidare la cache dei permessi, come fa
  già la disattivazione di una veste (BB `blocca_token_sessioni`, `invalidate_user`). Il DB non lo sa fare;
* FE: il comando nel drawer del soggetto, col rifiuto letto dalla frase del DB (quanti e quali ruoli);
* il lookup dei soggetti senza ruolo (§7.2) esclude gli spenti.

Proposta: **non ora**. D-SP-1-R dice che il soggetto è un censimento e può non spegnersi mai; il «non più» sta sul
ruolo, e la strada servirebbe solo al soggetto con i soli ruoli con interruttore, tutti spenti. Se Tid dice «no», la
guida `soggetti-e-ruoli-anagrafici` §«Lo spegnimento del soggetto» dice che l'interfaccia non lo spegne, e il brief
si archivia.
