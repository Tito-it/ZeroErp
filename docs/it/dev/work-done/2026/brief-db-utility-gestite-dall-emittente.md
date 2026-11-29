# Brief DB — Le utility gestite da ciascun emittente: serve un elenco per azienda?

## ⏭️ Chi riparte — aggiornato al 2026-11-29

**Riparte: nessuno, il brief è chiuso e archiviato** (2026-11-29). I giri DB U1 … U5 sono applicati, i seguiti BE/FE
sono fatti e in `dev/db-tid` (`41aa67777`, PR #288 e #289). Alla chiusura Tid ha lanciato su dbdev la suite pgTAP
intera e `ui/test-fn-preset-di-base-v1`: verdi (2026-11-29). Il debito che resta non è di questo brief: Q-DB-1 e
D-U-14 (la colonna `attivo` della riga, il rimedio di `E_ATTIVO_BLOCK_CHILDREN_ACTIVE`) sono in T12 di
[brief-db-revisione-anagrafiche](../../work-in-progress/brief-db-revisione-anagrafiche.md); la riga di `reseller` del
registro del guard (C3) è in [brief-db-reseller](../../work-in-progress/brief-db-reseller.md).
⚠️ Il resto di questo paragrafo è del 2026-11-29, prima della chiusura. Ripartiva la sessione DB con
l'archiviazione; i seguiti BE/FE erano fatti: §12.5 già coperto, §12.8 fatto, §12.9 costruito col BB
`utility_gestita` (ok di Tid), §13.6.
⚠️ Il resto di questo paragrafo è del 2026-11-29 mattina. Ripartiva Tid, con l'ok alla forma del BB (§13.4).
⚠️ Il resto di questo paragrafo è del 2026-11-28. Ripartiva il team BE/FE, con §12.5, §12.8 e §12.9. Le due righe di catalogo di D-BE-1 (`E_UTILITY_NON_GESTITA`)
sono migrate su dbdev (verificato dalla sessione DB sul catalogo, 2026-11-28) e committate (`304d76a12`). Il giro U5
è applicato su dbdev, coi pgTAP verdi e la doc auto-generata rigenerata (2026-11-28). Sul ramo del BE, al
2026-11-28, i seguiti non sono ancora partiti: `override_attivo` è ancora proiettata nel repository della matrice e
nel drawer. Alla fine l'archiviazione, della sessione DB. Le decisioni del 2026-11-28 sono in §12.0. Q-DB-1 è
passata a T12 di [brief-db-revisione-anagrafiche](../../work-in-progress/brief-db-revisione-anagrafiche.md); Q-DB-3 è chiusa. Il lato
BE/FE di §10 è fatto e su `origin` (commit `4a868905e` e `503480ffd`, entrati in `Tito-dev` con la PR #276). Le
decisioni sono in §6 (D-U-0 … D-U-13) e in §12.0.
⚠️ Il resto di questo paragrafo è del 2026-11-27. L'analisi è fatta (§4), e Tid ha
deciso il 2026-11-27: **sì, l'elenco per azienda serve, e sta nella stessa tabella** `emittenti_fiscali_utilities`
(la riga accesa = l'utility è attiva per l'azienda; i parametri restano facoltativi). È un **cambio di modello**:
revoca la politica ibrida C del 2026-04-08 (§2). Nasce il 2026-11-27 dalla decisione D-T8c-8 di
[brief-db-revisione-anagrafiche](../../work-in-progress/brief-db-revisione-anagrafiche.md) (§25.5).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ sessione BE (in lettura sulla doc DB) | L'analisi: i lettori, i casi, le strade, le guide | §4 | — |
| 2 | ✅ Tid | D-U-0 … D-U-9 decise il 2026-11-27 | §6 | — |
| 2-bis | ✅ sessione DB | La verifica critica dell'analisi e del piano sul catalogo | §9 | — |
| 2-ter | ✅ Tid | D-U-10 (a), D-U-11 (a), D-U-12 (a), decise il 2026-11-27 | §6 | — |
| 3 | ✅ sessione DB | U1 scritto e provato sullo scratch | §8-bis | — |
| 3-bis | ✅ Tid | L'apply di U1, i pgTAP, la doc rigenerata, B-7 (2026-11-27) | §8-bis | — |
| 3-ter | ✅ sessione DB | U2 scritto e provato sullo scratch; D-U-13 deciso | §8-bis | — |
| 3-quater | ✅ Tid | L'apply di U2, pgTAP, doc rigenerata; B-7 (sessione DB) (2026-11-27) | §8-bis | — |
| 3-quinquies | ✅ sessione DB | U3 scritto e provato sullo scratch | §8-bis | — |
| 3-sexies | ✅ Tid | L'apply di U3, i pgTAP, la doc rigenerata; B-7 (sessione DB) (2026-11-27) | §8-bis U3 | — |
| 3-septies | ✅ sessione DB | U4 scritto e provato sullo scratch; la richiesta al BE/FE scritta | §8-bis U4, §10 | — |
| 3-octies | ✅ Tid | L'apply di U4, i pgTAP, la doc rigenerata; B-7 (sessione DB) (2026-11-27) | §8-bis U4 | — |
| 3-nonies | ✅ sessione DB | Il commit dei quattro giri, su richiesta di Tid (2026-11-27); `/verifica-db` non lanciato | — | — |
| 4 | ✅ sessione DB | Le pagine marcate ⚠️ riscritte nei giri U2 … U4; restano al BE `configurazione-liste` §11.1 e le due pagine `manual/` del BE | §7, §10 R-5 | — |
| 5 | ✅ team BE/FE | La richiesta: censimento dei lettori, tendina e drawer sul BB, traduzione dei vincoli | §10, esito §11 | — |
| 5-bis | ✅ team BE/FE | R-1 … R-3, R-5 fatti; R-4 sul drawer e sul pannello della matrice; D-BE-2. Committati e pushati (`4a868905e`, `503480ffd`, PR #276, 2026-11-28) | §11 | — |
| 5-ter | ✅ sessione DB | La verifica critica di Q-DB-1 … Q-DB-4 sul catalogo (2026-11-28): Q-DB-3 chiusa senza lavoro DB; D-U-14 … D-U-16 da decidere; il parere su D-BE-1 | §12 | — |
| 5-quater | ✅ Tid | D-U-15 (a), Q-DB-4 si corregge (D-U-16 a), Q-DB-3 chiusa, Q-DB-1 e D-U-14 a T12 (2026-11-28) | §12.0 | — |
| 5-quinquies | ✅ sessione DB | Il giro U5 scritto e provato sullo scratch: `override_attivo` spenta nella lista 86, il BB «l'azienda di un BA nuovo» e il builder corretto (2026-11-28) | §8-bis U5 | — |
| 5-quinquies-bis | ✅ Tid | L'apply di U5, i pgTAP verdi, la doc auto-generata rigenerata (2026-11-28) | §8-bis U5 | — |
| 5-sexies | ✅ Tid | D-BE-1: sì (2026-11-28); il codice a catalogo scritto dalla sessione DB | §11.3, §12.6 | — |
| 5-sexies-bis | ✅ Tid | Il migrate delle due righe di catalogo di `E_UTILITY_NON_GESTITA` (2026-11-28) | §8-bis U5 | — |
| 5-septies | ✅ team BE/FE | §12.5 già coperto; §12.8 fatto (la proiezione `override_attivo`, gli smoke di Q-DB-4 verdi); il censimento di §12.9 (2026-11-29) | §13.1 … §13.3 | — |
| 5-octies | ✅ Tid | L'ok alla forma del BB `FK_UTILITY_NON_GESTITA` (sede in `core`, i sette nomi una volta, la pipeline) (2026-11-29) | §13.4 | — |
| 5-nonies | ✅ team BE/FE | §12.9: il BB `utility_gestita`, cinque strade (la commessa no: §13.6), la policy rigenerata, un test sul DB vero per strada (2026-11-29) | §13.6 | — |
| 5-decies | ✅ Tid | La suite pgTAP intera di chiusura e `ui/test-fn-preset-di-base-v1` su dbdev: verdi (2026-11-29) | §8-bis | — |
| 6 | ✅ sessione DB | Archiviazione in `work-done/` (2026-11-29) | — | — |

**Decisioni aperte di Tid:** nessuna in questo brief. Q-DB-1 e D-U-14 sono in T12 di `brief-db-revisione-anagrafiche`.
**Da committare** (2026-11-29, sessione DB): questo brief, archiviato; la voce tolta da `PROJECT_CONTEXT`; i
rimandi al brief corretti nei documenti che lo citano. Il lavoro BE/FE di §13 è committato (`41aa67777`).

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-11-27. **A chi:** Tid, team DB e (§10) team BE/FE.
> **Brief vicini verificati:**
> ⚠️ **S18d e S54b sono già fatti** (verificato sul catalogo dello scratch, 2026-11-27): `utility_id` è `integer`
> (`20261127-13`), `fn_parametri_importo_utility` rifiuta un ruolo che non è un emittente (`20261126-87`). Nessun
> ordine da concordare: i giri di questo brief partono dai corpi attuali.
> [brief-db-revisione-anagrafiche](../../work-in-progress/brief-db-revisione-anagrafiche.md): T8a S18d (`emittenti_fiscali_utilities.utility_id`
> `bigint` contro `config.utilities.id` `integer`, §25.2) e T8b S54b (`fn_parametri_importo_utility` con un ruolo che
> non è `EF`, §25.3) toccano la **stessa tabella**: si fanno lì, e se questo brief porta a cambiarla l'ordine si
> concorda. Il [registro dei residui](../../work-in-progress/registro-residui-aperti.md), voce B-8 di `brief-db-modelli-documento-standard`:
> la matrice utility dell'emittente nell'interfaccia mostra solo l'override grezzo; se la tabella cambia significato
> anche quella forma cambia. [brief-incassi-riconciliazione-rate-promemoria](../../work-in-progress/brief-incassi-riconciliazione-rate-promemoria.md)
> legge le soglie della tabella (la fattura minima): non dipende da chi gestisce l'utility, ma ne è lettore.
> Nessun brief aperto ha per tema le utility abilitate per azienda.
> **Guide da verificare** (`scripts/guide_coinvolte.py --oggetti`, 6 oggetti, 2026-11-27), l'esito lo scrive l'analisi:
> [emittenti-fiscali](../../../guide/emittenti-fiscali.md) (2 oggetti), [automazione-db](../../../guide/automazione-db.md),
> [configurazione-liste](../../../guide/configurazione-liste.md), [generazione-cliente](../../../guide/generazione-cliente.md),
> [gestione-dei-pagamenti](../../../guide/gestione-dei-pagamenti.md),
> [gestione-delle-istanze-utility](../../../guide/gestione-delle-istanze-utility.md). Orfani: `fn_lookup_utilities_per_ba`
> e `script.fn_guard_utility_tipo_ruolo`, che nessuna guida cita.

## 1. La domanda

Un'azienda del gruppo (l'emittente fiscale) vende certe utility e non altre: una solo gas, un'altra energia e
fonia. Il modello di oggi non lo dice per azienda. La domanda è se debba dirlo, e con quale effetto: che cosa si
rifiuta, o non si mostra, quando un'azienda tratta un'utility che non gestisce.

## 2. Che cosa esiste, e che cosa è deciso

* **La decisione presa: la politica ibrida C** (in
  [refactor-operatore-emittenti](refactor-operatore-emittenti.md) §3.2, archiviato).
  `anagrafiche.emittenti_fiscali_utilities` resta un **override di parametri**, non una «whitelist di abilitazione».
  La tendina delle utility di un billing account mostra l'intersezione delle utility ammesse per il ruolo del
  soggetto e per il ruolo `EF` nella matrice di sistema, decorate con l'override dell'emittente quando c'è. Il limite
  è scritto lì: l'admin di un emittente non può togliere un'utility alla sua azienda, se non dalla matrice globale.
  ⚠️ Un elenco per azienda **revoca** questa decisione: è un cambio di modello.
  ⚠️ **Revocata da Tid il 2026-11-27** (D-U-0, D-U-1 in §6).
* **La matrice di sistema** `config.utilities_tipi_ruolo`: utility per tipo di ruolo, con periodo e `attivo`. Il
  COMMENT: «se assente per utility resta fail-open; se presente limita ai ruoli configurati». La leggono
  `script.fn_guard_utility_tipo_ruolo` (il guard, montato dall'automazione sulle tabelle del registro
  `dbops.automazione_guard_utility_tipo_ruolo`) e `anagrafiche.fn_lookup_utilities_per_ba` (la tendina).
* **Il registro del guard** (scratch, 2026-11-27): acceso su `emittenti_fiscali_utilities` e
  `categorie_clienti_listini`; spento su `clienti`, `bank_branches`, `fornitori`, `vettori` e su una riga che nomina
  `anagrafiche.reseller`, tabella che non esiste (è `resellers`): da vagliare nell'analisi.
* **La tabella dell'emittente** `anagrafiche.emittenti_fiscali_utilities`: una riga per coppia azienda e utility, coi
  decimali, il metodo di arrotondamento e le soglie della fattura minima; `attivo`; nessuno la crea da sé. La leggono
  `anagrafiche.fn_parametri_importo_utility` (i tre livelli dei parametri), quindi `vendite.fn_ricalcola_totali_fattura`
  e `fn_lookup_utilities_per_ba`. La pagina `manual/`: «una riga è un'eccezione, non una configurazione obbligatoria».
* **`config.utilities`** non ha `attivo`: un'utility non si spegne per il sistema.
* **Il precedente ritirato**: `anagrafiche.gestori_utilities` diceva, nella prima generazione (2025-05), quali utility
  erano attive sul sistema per il gestore, l'azienda che gestiva il software (ricordo di Tid, 2026-11-27). Si ritira
  con T8c: la domanda di sistema la tiene la matrice.

## 3. Dove un elenco per azienda morderebbe

Le tabelle con `utility_id` verso `config.utilities` (catalogo dello scratch, 2026-11-27), da leggere nell'analisi
una per una per sapere se hanno anche l'emittente, e quindi dove la coppia «azienda e utility» si potrebbe giudicare:
`billing_account`, `clienti`, `pdp`, `istanze_dati_precontrattuali`, `categorie_clienti_listini` in `anagrafiche`;
`contratti`, `contratti_utilities`, `offerte_commerciali`, `offerte_commerciali_utilities`, `preventivi`, `ordini`,
`ddt`, `resi`, `commesse`, `listini`, `registri_fatturazione`, `fatturazione_lotti`, `fatturazione_pipeline`,
`fatture`, `fatture_arrotondamenti_scope`, `fatture_fondi_fattura_source` in `vendite`; `categoria_accisa`,
`tipi_utenze`, `listini_tipologie_utilities` in `config`.

## 4. L'analisi da fare

> ✅ **Fatta il 2026-11-27**, i risultati in §4-bis. Fatta dalla sessione BE sulla doc auto-generata e sul CSV
> del registro, senza interrogare il DB: chi costruisce rilegge i corpi dal catalogo se un changeSet è più
> recente della doc.

* [x] I lettori di `emittenti_fiscali_utilities` e della matrice, con il significato su cui contano (una riga =
      eccezione): se la riga diventasse anche «abilitazione», chi cambierebbe comportamento (regola della garanzia
      ritirata, `.codex/AGENTS.md`)
* [x] Per ogni tabella di §3: ha l'emittente (diretto o dal billing account)? Dove nasce la coppia, e chi la sceglie
* [x] I casi del modello, costruiti e non misurati: un'azienda nuova senza righe (oggi fattura tutto); un'utility
      tolta a un'azienda che ha già contratti, listini o fatture aperte di quell'utility; un billing account che
      passa a un'altra azienda (giro 6: il BA è sempre collegato, la storia dell'emittente); la madre plurale
* [x] Le strade, con quello che ciascuna rompe: (a) com'è, e il limite si scrive nella guida; (b) la stessa tabella
      diventa anche l'elenco, con una colonna o con «riga presente = gestita»; (c) una tabella nuova
      dell'abilitazione, separata dai parametri; (d) il registro del guard esteso ai documenti, con la coppia
      azienda e utility
* [x] Le guide di testata, ciascuna con il suo esito; la decisione C citata con la sua data
* [x] La ricaduta sul BE e sul FE (la tendina, la matrice di B-8, i drawer del cliente e del fornitore) come
      richiesta, senza leggere `backend/`

## 5. Le decisioni per Tid (dopo l'analisi)

> ⚠️ Le domande sono decise il 2026-11-27: le risposte, e quelle nate dall'analisi, sono in §6.

* **D-U-0**: l'elenco delle utility per azienda serve? No: la decisione C resta, e il limite si scrive. Sì: le altre.
* **D-U-1**: dove sta l'elenco (strade b, c, d di §4).
* **D-U-2**: un'azienda senza righe gestisce tutto (aperta) o niente (chiusa)?
* **D-U-3**: che cosa succede togliendo un'utility a un'azienda che ha documenti vivi di quell'utility.
* **D-U-4**: dove si giudica la coppia: solo alla nascita del billing account e del cliente, o anche su ogni documento.
* **D-U-5**: chi la scrive: il SUPER_ADMIN, l'admin dell'emittente, il pannello di configurazione.

## 4-bis. Che cosa ha trovato l'analisi (2026-11-27)

### Oggi le utility di un emittente sono le stesse per tutti

La matrice `config.utilities_tipi_ruolo` si legge per **tipo** di ruolo, e il tipo `EF` è uno solo: ciò che è
ammesso per `EF` è ammesso per ogni azienda. `emittenti_fiscali_utilities` è per azienda, ma porta solo i
parametri d'importo.

### Tre difetti che ci sono già

* **C1 — la stessa matrice letta in due modi opposti.** `script.fn_guard_utility_tipo_ruolo` è *fail-open*
  (un'utility senza righe nella matrice è aperta a tutti i ruoli); `anagrafiche.fn_lookup_utilities_per_ba` fa
  un `JOIN` interno sulla matrice, per il ruolo del soggetto e per `EF`, ed è *fail-closed* (quell'utility non
  compare). Lo stesso fa il lookup del BE `utilities-per-emittente`, stando alla sua pagina `manual/`.
  Un'utility senza righe si scrive ma non si vede. Deciso in D-U-7.
* **C2 — la regola «ammesse per `EF` e per il ruolo del soggetto» in tre sedi**: la funzione DB
  `fn_lookup_utilities_per_ba`, il lookup del BE (`LookupRepository.list_utilities_per_emittente`) e la matrice
  del drawer dell'emittente (`LookupRepository.list_entity_utility_matrix`), dalle pagine `manual/` del BE.
  Regola del 2: va estratta in un BB DB, e le copie si ritirano nello stesso giro (§8).
* **C3 — il registro del guard** (`80_data/sql/dbops/automazione_guard_utility_tipo_ruolo.csv`): acceso su
  `emittenti_fiscali_utilities` e `categorie_clienti_listini`; spento su `clienti`, `bank_branches`,
  `fornitori`, `vettori` e `reseller`, tabella che non esiste (è `resellers`, e non ha `utility_id`). Da
  pulire, nel giro del guard o in [brief-db-reseller](../../work-in-progress/brief-db-reseller.md) per la sua riga.

### ⚠️ Una correzione: la strada (b) non era «già fallita»

È entrata due volte in modo implicito: il guard «almeno una riga per emittente», tolto dal changeSet
`20260408-01`, e il lookup del BE che fino al 2026-10-14 usava la tabella come elenco (un emittente coi soli
parametri della luce perdeva il gas: `work-done/2026/analisi-be-difetti-emersi-verifica-doc-api-core.md`). In
tutti e due i casi il difetto era l'**incoerenza** fra il significato dichiarato («una riga è un'eccezione») e
un lettore che la usava come elenco, non l'idea. Con la decisione esplicita di §6 il significato cambia per
tutti i lettori insieme (§7-bis).

### Dove la coppia «azienda e utility» si giudica

L'utility del billing account è immutabile (`trgfn_lock_columns`), e i documenti la ereditano per costruzione:
FK composta col BA su `clienti`, `istanze_dati_precontrattuali`, `contratti`, `offerte_commerciali`,
`preventivi`, `ordini`, `ddt` e `resi` (questi due dall'ordine e dal DDT). Le righe di contratto e offerta
seguono il padre. Hanno invece utility ed emittente senza passare dal BA: `vendite.listini`, `commesse` (nessuna
FK composta), `fatture` (utility nullable, nessuna FK col BA), `registri_fatturazione` e `fatturazione_lotti`
(utility nullable), `anagrafiche.categorie_clienti_listini`, e la stessa `emittenti_fiscali_utilities`.
`acquisti` e `magazzino` non hanno `utility_id`. Le tabelle di `config` (`categoria_accisa`, `tipi_utenze`,
`listini_tipologie_utilities`) e `fatturazione_pipeline` non hanno l'emittente: non si giudicano.

Il cambio d'azienda del BA è ammesso solo senza documenti, e ha già quattro cancelli (storia, albero, istanza,
chiave del cliente: `dbzero/anagrafiche/_emittente-del-billing-account.md`): l'utility gestita è il quinto.

### Le guide

| Guida | Esito |
| --- | --- |
| [emittenti-fiscali](../../../guide/emittenti-fiscali.md) §«Le utilities: le eccezioni d'importo» | **contraddetta**: cambio di modello, deciso da Tid il 2026-11-27 (§6), revoca C del 2026-04-08. Marcata ⚠️, si riscrive nel giro (§7) |
| [configurazione-liste](../../../guide/configurazione-liste.md) §11.1 («le stesse per ogni operatore») | **contraddetta**, idem |
| [automazione-db](../../../guide/automazione-db.md) (registro del guard) | **guida indietro** nel giro del guard: il secondo livello e le righe di C3 |
| [gestione-dei-pagamenti](../../../guide/gestione-dei-pagamenti.md) (le soglie della fattura minima) | coerente: le soglie restano parametri facoltativi della riga |
| [generazione-cliente](../../../guide/generazione-cliente.md), [gestione-delle-istanze-utility](../../../guide/gestione-delle-istanze-utility.md) | coerenti: citano `config.utilities` per `richiede_pdp`, non ne dipendono |

Orfani: `anagrafiche.fn_lookup_utilities_per_ba` e `script.fn_guard_utility_tipo_ruolo`. Sono il concetto
«utility ammesse», che è di dominio: vanno almeno nel «Vedi anche» di emittenti-fiscali; se serve una guida
propria lo decide Tid.

## 6. Le decisioni di Tid (2026-11-27)

* **D-U-0 — sì**: l'elenco delle utility per azienda serve. Revoca la politica ibrida C
  ([refactor-operatore-emittenti](refactor-operatore-emittenti.md) §3.2, 2026-04-08).
* **D-U-1 — strada (b)**: l'elenco sta in `anagrafiche.emittenti_fiscali_utilities`. La riga accesa vuol dire
  «l'azienda gestisce l'utility»; i parametri d'importo restano facoltativi sulla stessa riga. Una sede sola.
* **D-U-2 — chiusa**: un'azienda senza righe non gestisce nessuna utility.
* **D-U-3 — un'utility attivata non si spegne**: la riga si spegne **solo insieme all'emittente** (scelta (i)).
  ⚠️ Precisata da D-U-11: la riga non si spegne affatto; «gestita» = riga presente ed emittente acceso.
* **D-U-4 — dove si giudica**: alla nascita del collegamento del billing account con l'azienda, al cambio
  d'azienda del BA (quinto cancello), e sulle tabelle con l'emittente diretto di §4-bis. Non su ogni documento:
  quelli legati al BA ereditano l'utility per costruzione.
* **D-U-5 — chi scrive**: il SUPER_ADMIN.
* **D-U-7 (nata dall'analisi, C1) — «senza righe = nessun ruolo»**: un'utility senza righe nella matrice
  `config.utilities_tipi_ruolo` non è ammessa per nessuno. Il guard diventa *fail-closed* come la tendina. E
  **l'uscita di un'utility dalla matrice per il ruolo `EF` è rifiutata finché qualche azienda la tiene attiva.**
* **D-U-8 (nata dall'analisi) — la nascita di un'azienda**: alla creazione il drawer propone le utility da
  attivare (scelta (b)). L'attivazione resta un atto esplicito del SUPER_ADMIN.
* **D-U-9 (nata dall'analisi) — l'utility attivata per errore**: si **cancella** finché l'azienda non ha nessun
  billing account e nessun documento di quell'utility. Non è una disattivazione: corregge una scrittura senza
  conseguenze. Dopo, il DELETE è rifiutato.
* ⚠️ **D-U-6 superata da D-U-11** (Tid, 2026-11-27): non c'è niente da riaccendere, la riga non ha uno stato suo.
  Il testo resta come storia.
* **D-U-6 — la riaccensione dell'azienda**: con D-U-3 le righe si spengono con l'azienda; quando l'azienda si
  riaccende, **si riaccendono tutte insieme**, da sole. Lo spegnimento e la riaccensione della riga seguono
  l'emittente, e solo lui.
* **D-U-10 — (a)** (Tid, 2026-11-27, §9 V1): la matrice `config.utilities_tipi_ruolo` ha un seed caricato, con
  le righe `EF` e dei ruoli dei soggetti per ogni utility del catalogo.
* **D-U-11 — (a)** (Tid, 2026-11-27, §9 V3): la riga non ha uno stato suo. «Gestita» = riga presente ed emittente
  acceso; i lettori leggono l'`attivo` dell'emittente. D-U-7 conta le righe presenti.
* **D-U-12 — (a)** (Tid, 2026-11-27, §9 V5): la coppia azienda e utility si giudica con FK composte verso
  `emittenti_fiscali_utilities (emittente_soggetto_ruolo_id, utility_id)`, differite; sul collegamento del BA
  entra `utility_id`, legato al BA da una FK composta.
* **D-U-13 — il blocco resta** (Tid, 2026-11-27, nato nel giro U2): un'azienda con righe non si spegne
  (`E_ATTIVO_BLOCK_CHILDREN_ACTIVE`, blocco generato dall'automazione ATTIVO). Con D-U-11 la riga è sempre
  accesa: un'azienda che gestisce un'utility si spegne solo dopo aver cancellato le sue righe, ammesso senza
  billing account né documenti (D-U-9); riaccesa, le utility si riattivano a mano. Un'azienda con billing account
  non si spegneva già (il collegamento del BA non ha `attivo`, e il blocco conta ogni riga). Scartata l'eccezione
  sulla FK in `automazione_attivo_eccezioni`. ⚠️ Con D-U-11 e D-U-13, D-U-3 («si spegne solo con l'emittente») non
  ha più un caso: la riga non si spegne mai.

## 7. I documenti che dicevano «la tabella non è l'elenco»

Marcati ⚠️ il 2026-11-27 con un rimando a questo brief: descrivono ancora il funzionamento **di oggi**, che resta
vero finché il giro DB non è applicato. Si **riscrivono** nel giro che costruisce, non prima.

* `docs/it/dbzero/anagrafiche/manual/emittenti_fiscali_utilities.md` — §«Una riga è un'eccezione»
* `docs/it/guide/emittenti-fiscali.md` — §«Le utilities: le eccezioni d'importo»
* `docs/it/guide/configurazione-liste.md` — §11.1
* `docs/it/backend/core/manual/api_lookup_dedicati.md` §4 e `docs/it/backend/anagrafiche/manual/api_emittenti_fiscali.md`
  (la nota della tendina e §6.1): li riscrive il team BE/FE quando la tendina passa al BB
* `docs/it/dev/work-done/2026/refactor-operatore-emittenti.md` §3.2 — archiviato: la decisione C resta come
  storia, marcata revocata

### 7-bis. Garanzie ritirate

| Oggetto | La proprietà che i lettori davano per scontata | Lettori lato DB |
| --- | --- | --- |
| `emittenti_fiscali_utilities`, riga presente | «la riga c'è = l'azienda ha personalizzato i parametri» | `fn_parametri_importo_utility` (`personalizzata = e.id IS NOT NULL`): **va adeguato**, diventa «almeno un parametro valorizzato»; `fn_lookup_utilities_per_ba` (`is_personalizzata_per_ef`, lo prende da lì): segue; `vendite.fn_ricalcola_totali_fattura`: legge i valori effettivi, non il flag, da verificare nel giro |
| `arrotondamento_importi_dec`, `metodo_arrotondamento_importi` NOT NULL | «la riga decide decimali e metodo» | `fn_parametri_importo_utility`: regge, fa già `COALESCE` con policy e sistema; da provare col caso costruito della riga senza parametri |
| `attivo` della riga | «spenta = eccezione tolta, tornano i parametri di sistema» | cambia significato: spenta = utility non gestita (solo con l'emittente). Lettori: `fn_parametri_importo_utility`, `trgfn_child_requires_active_parent`, il blocco di spegnimento dell'emittente |
| la matrice `utilities_tipi_ruolo`, utility senza righe | «aperta a tutti i ruoli» (guard) | `script.fn_guard_utility_tipo_ruolo` **va adeguato**; i trigger del registro lo seguono |

Richiesta al team BE/FE: **censisci i lettori di `emittenti_fiscali_utilities` che contano su «riga presente =
parametri personalizzati»** (noti: la matrice del drawer, dove `record_id` null vuol dire «non configurata»; il
lookup `utilities-per-emittente`), e i lettori di `config.utilities_tipi_ruolo` che contano su «senza righe =
tutti».

## 8. Il piano dei giri (da scrivere dalla sessione DB)

> ⚠️ **Superato dalla verifica critica (§9)** e dalle decisioni D-U-10 … D-U-12: il piano che vale è §8-bis.
> Resta come storia.

1. **C1, la matrice coerente** (D-U-7): il guard *fail-closed*; il rifiuto dell'uscita di un'utility da `EF`
   con aziende che la tengono attiva. Prima del resto: il livello dell'azienda poggia su una matrice coerente.
2. **La tabella** (D-U-1, D-U-3, D-U-9): parametri nullable, `personalizzata` riscritto, `utility_id` ed
   emittente bloccati, DELETE solo senza BA né documenti, `attivo` che segue l'emittente nei due versi (D-U-3, D-U-6: si spegne e si riaccende con lui).
3. **Il guard di secondo livello** (D-U-4): sul registro esistente, quando il soggetto-ruolo è un `EF` si
   controlla anche la riga accesa dell'azienda; il quinto cancello del cambio d'azienda del BA; il registro
   esteso alle tabelle con l'emittente diretto di §4-bis, e le righe di C3 ripulite.
4. **Il BB delle utility ammesse** (C2): una funzione DB unica per BA e per emittente; richiesta al BE/FE di
   leggere solo lei e ritirare le due copie applicative, nello stesso giro.
5. **L'allineamento**: ogni azienda attiva ogni utility su cui ha già billing account o documenti. È la
   condizione di coerenza del modello (D-U-2 chiusa), non una scelta presa dai dati.
6. **La ricaduta FE** (D-U-5, D-U-8): il drawer «Gestisci utilities» diventa «attiva sì o no, più i parametri»
   (chiude B-8 del [registro dei residui](../../work-in-progress/registro-residui-aperti.md)); la proposta delle utility alla nascita
   dell'azienda.

## 8-bis. Il piano a spunta (2026-11-27, dopo D-U-10 … D-U-12)

Nessun seed di `80_data` ha righe con emittente e utility (billing account, listini, commesse, righe
dell'emittente): l'allineamento di V6 riguarda **dbdev** e i **fixture pgTAP**, non i CSV.

* [x] Verifica critica sul catalogo, decisioni D-U-10 … D-U-12 (2026-11-27, §9, §6)
* **U1 — la matrice coerente** (D-U-7, D-U-10, V1, V2)
  * [x] Il censimento dei pgTAP (2026-11-27): 29 file nominano gli oggetti; scrivono la matrice solo
        `script/test-guard-utility-tipo-ruolo` (cancellava la matrice della prima utility per provare il
        *fail-open*: riscritto, l'utility senza righe si costruisce nuova), `anagrafiche/test-fn-lookup-utilities-per-ba`
        e `vendite/test-parametri-importo-utility-v1` (aggiungono righe, reggono). Gli altri scrivono righe
        dell'emittente o listini per categoria con le utility del catalogo, che col seed hanno la riga `EF`.
        Nessun pgTAP crea un'utility che poi un'azienda gestisce; nessun seed di `80_data` scrive le due tabelle
  * [x] pgTAP nuovo `config/test-utilities-tipi-ruolo-guard-uscita-ef-v1` (14): montaggio, data di fine, gesti
        liberi senza aziende, i quattro gesti rifiutati con un'azienda, il ritocco che passa, le righe degli
        altri ruoli non giudicate, il seed (2026-11-27)
  * [x] `utilities_tipi_ruolo.csv` riscritto sulla chiave naturale, senza `id` (righe `EF` e `CL` per ogni utility,
        `FO` per energia, gas e acqua; gas riacceso), caricato da `80_data/20261127-33`, **primo impianto per riga**
        (Tid, 2026-11-27): riga 7 di `automazione_seed_primo_impianto.csv`, lucchetto su `utility_id` e
        `tipo_ruolo_id` in `automation_lock_columns.csv` (2026-11-27)
  * [x] `20_code/script/20261127-31`: `script.fn_guard_utility_tipo_ruolo` *fail-closed*, COMMENT della matrice;
        `20_code/config/20261127-32`: `config.trgfn_utilities_tipi_ruolo_guard_uscita_ef`, fase `a12` dopo il
        lucchetto; codici `E_UTILITY_EF_GESTITA` (CONFLITTO_STATO) ed `E_UTILITY_EF_SENZA_SCADENZA` (DATO_ERRATO),
        messaggi 1569 e 1570 (2026-11-27).
        ⚠️ **Una precisazione di V2, costruita così**: la riga `EF` non ha **mai** data di fine, gestita o no. Una
        data di fine messa prima che un'azienda attivi l'utility la farebbe uscire da sola dopo: il divieto sulla
        sola riga gestita non lo vede. **Confermata da Tid il 2026-11-27**: su ogni riga `EF`
  * [x] Prova sullo scratch (2026-11-27), con il seed e i due codici simulati in un file dello scratchpad (un
        `loadUpdateData` non ha SQL da estrarre): il pgTAP nuovo 0 → 14 ok; `test-guard-utility-tipo-ruolo`
        9 ok / 1 not ok → 10 ok (il rosso senza estratto è il test 4, che ora asserisce il rifiuto); invariati e
        verdi `test-fn-lookup-utilities-per-ba`, `test-parametri-importo-utility-v1`,
        `test-automazione-guard-utility-tipo-ruolo` e gli undici che scrivono righe dell'emittente o listini per
        categoria. Guardrail dei changeSet verdi
  * [x] Doc scritta a mano: `automazione-db` §4.6, le pagine `manual/` della matrice e del guard (2026-11-27)
  * [x] Apply (Tid), pgTAP verdi, doc auto-generata rigenerata (2026-11-27)
  * [x] B-7 (2026-11-27, scratch): 213 codici, zero accumuli e zero restringimenti. I tre codici del giro sono fuori dalla baseline: `dbops.vw_codici_errore_forme_condizione` legge le loro condizioni come `IGNOTO`. Nessuna riga da cambiare
        ⚠️ Su dbdev la prima corsa del seed riscrive anche le righe EF già configurate (stessi valori) e riaccende
        GAS-FO; dbdev ha billing account TEL ed ENE, utility che nessuna azienda ha fra le sue righe: è
        l'allineamento di U3
  * [x] Richiesta al BE (con U4): `docs/it/backend/anagrafiche/manual/api_emittenti_fiscali.md` (righe 84 e 635)
        dice ancora «fail-open» — ✅ girata con §10, fatta dal team BE/FE (§11.1, PR #276, 2026-11-28)
* **U2 — la tabella** (D-U-1, D-U-11, D-U-13, §7-bis)
  * [x] Censimento dei lettori lato DB (catalogo, `pg_get_functiondef`, 2026-11-27): leggono la tabella
        `anagrafiche.fn_parametri_importo_utility` (si adegua), `vendite.fn_ricalcola_totali_fattura` (solo `%TYPE`
        delle variabili: i valori li prende dal BB, regge), `config.trgfn_utilities_tipi_ruolo_guard_uscita_ef`
        (conta le righe, non ne dipende); nessuna vista. Nessun default sui due parametri. Nessun seed e nessuna
        funzione la scrivono; nessun pgTAP la spegne o ne sposta la chiave
  * [x] `00_schema/anagrafiche/20261127-34`: decimali e metodo nullable; `chk_emittenti_fiscali_utilities_attivo`
        (`attivo IS TRUE`); COMMENT della tabella e delle tre colonne. `attivo` resta: porta l'automazione ATTIVO
        nei due versi (D-U-13).
        ⚠️ **Premessa smentita il 2026-11-28 (§12.1)**: l'automazione monta block e require sull'`attivo` del
        padre, non su quello della figlia. Se togliere la colonna lo decide Tid (D-U-14)
  * [x] Lucchetto su `emittente_soggetto_ruolo_id` e `utility_id` (`automation_lock_columns.csv`,
        `E_CODICE_NON_MODIFICABILE`)
  * [x] `20_code/anagrafiche/20261127-35`: `fn_parametri_importo_utility`, `personalizzata` = almeno un parametro
        (`num_nonnulls`), cade `e.attivo IS TRUE`; resta `BEGIN ATOMIC`, firma invariata, testata coi `%TYPE`
  * [x] pgTAP `vendite/test-parametri-importo-utility-v1` da 14 a 20: le colonne facoltative, la riga senza
        parametri (valori di sistema, non personalizzata), la riga con le sole soglie (personalizzata), il `CHECK`,
        il lucchetto (comportamento e registro)
  * [x] Prova sullo scratch (2026-11-27), col lucchetto simulato nello scratchpad (righe del registro e runner):
        il pgTAP dei parametri 14 ok / 1 not ok (interrotto) → 20 ok (senza estratto si ferma al 16, il `NOT NULL`
        di oggi); invariati e verdi gli altri 20 pgTAP che leggono la tabella, i parametri, il lookup o il ricalcolo.
        ⚠️ `config/test-utilities-tipi-ruolo-guard-uscita-ef-v1` ha un rosso in tutte e due le corse, il 10: la prova
        gira da proprietario, cioè come il migratore, e le righe che il test scrive nascono «dal seed»; la loro
        cancellazione la ferma per primo il seed di primo impianto (`E_SEED_RIGA_NON_CANCELLABILE`). Come app
        (il runner) è verde
  * [x] La pagina `manual/` della tabella riscritta (§7, 2026-11-27)
  * [x] Apply (Tid), pgTAP verdi, doc auto-generata rigenerata (2026-11-27); B-7 sullo scratch: zero accumuli,
        zero restringimenti, nessuna riga da cambiare (U2 non porta codici nuovi)
  * [x] Richiesta al BE (con U4): il drawer «Gestisci utilities» scrive decimali e metodo come obbligatori, può
        spegnere la riga (ora `23514` su `chk_emittenti_fiscali_utilities_attivo`, da aggiungere alla mappa dei
        `CHECK` del service), e cancella la riga per «togliere l'override»: ora toglie l'utility all'azienda. La
        matrice del drawer legge `record_id` null come «non configurata» e `is_personalizzata_per_ef` cambia
        significato (§7-bis) — ✅ girata con §10, fatta dal team BE/FE (§11.1, PR #276, 2026-11-28)
* **U3 — le FK composte** (D-U-4, D-U-9, D-U-12, V4, V5, V6)
  * [x] **Allineamento fatto il 2026-11-27** dalla sessione DB, su richiesta di Tid, dopo un primo apply di `-36`
        fermato (annullato per intero) dalla riga mancante PGTAPEF202 TEL: dbdev 6 righe, scratch 1 più le utility
        ammesse per PGTR0001 (ora ACQ, BASE, ENE, GAS, TEL). La verifica in lettura dà zero righe mancanti su
        tutti e due.
  * [x] ~~Allineamento di dbdev, a mano (Tid), prima dell'apply~~ (sopra): le FK si convalidano alla nascita, e un'azienda
        senza la riga di un'utility dei suoi BA o documenti ferma il changeSet `-36` o `-38`. Su dbdev (2026-11-27,
        fatto datato) mancano 6 righe, tutte di aziende accese: DEVA BASE, DEVB BASE ed ENE, EMITEST BASE,
        PGTAPEF202 ENE e TEL. Sullo scratch manca PGTR0001 ENE; PGTR0001 è un'azienda di fixture rimasta, e la
        fixture nuova le darebbe ogni utility ammessa (la prova le ha dato quelle). La query, prima in lettura:

        ```sql
        WITH usate AS (
            SELECT l.emittente_soggetto_ruolo_id AS e, ba.utility_id AS u
              FROM anagrafiche.emittenti_fiscali_billing_account l
              JOIN anagrafiche.billing_account ba ON ba.id = l.billing_account_id
            UNION SELECT emittente_soggetto_ruolo_id, utility_id FROM anagrafiche.categorie_clienti_listini
            UNION SELECT emittente_soggetto_ruolo_id, utility_id FROM vendite.listini
            UNION SELECT emittente_soggetto_ruolo_id, utility_id FROM vendite.commesse
            UNION SELECT emittente_soggetto_ruolo_id, utility_id FROM vendite.fatture
            UNION SELECT emittente_soggetto_ruolo_id, utility_id FROM vendite.registri_fatturazione
            UNION SELECT emittente_soggetto_ruolo_id, utility_id FROM vendite.fatturazione_lotti)
        INSERT INTO anagrafiche.emittenti_fiscali_utilities (emittente_soggetto_ruolo_id, utility_id)
        SELECT DISTINCT e, u FROM usate WHERE u IS NOT NULL
        ON CONFLICT (emittente_soggetto_ruolo_id, utility_id) DO NOTHING;
        ```
  * [x] `00_schema/anagrafiche/20261127-36`: `uq_billing_account_id_utility (id, utility_id)`; `utility_id` sul
        collegamento, riempito dal BA coi trigger sospesi per nome, `chk_emittenti_fiscali_ba_utility` (NULL solo
        sulla riga predefinita), FK composta col BA; FK differite verso la riga dell'azienda dal collegamento e da
        `categorie_clienti_listini` (2026-11-27)
  * [x] `20_code/anagrafiche/20261127-37`: il collegamento nasce con l'utility del suo BA
        (`trgfn_emittenti_fiscali_ba_set_utility`, `a20`), letta da proprietario
        (`fn_utility_del_billing_account`, DEFINER: il BA appena nato può non essere ancora nel perimetro di chi
        scrive). Nessuna modifica ai due scrittori (`trgfn_billing_account_link_ef`, `fn_crea_billing_account`):
        la colonna la deriva il database. Lucchetto su `utility_id` (`automation_lock_columns.csv`)
  * [x] `00_schema/vendite/20261127-38`: FK differite da `listini`, `commesse`, `fatture`,
        `registri_fatturazione`, `fatturazione_lotti`; `MATCH SIMPLE`, quindi una riga senza utility non si
        giudica (i registri «per tutte le utility» del provisioning nascono così)
  * [x] Il rifiuto (2026-11-27): una violazione di FK arriva al backend come `23503` col nome del vincolo, e il
        BE la traduce per nome (come fa già coi vincoli della tabella): i sette nomi `fk_…_utility_gestita` vanno
        nella richiesta al BE. Nessun codice di dominio nuovo
  * [x] Indici: `SENZA_INDICE` per le sette FK (`fk_index_policy.csv`): il padre si cancella solo per correggere
        (D-U-9). Le FK composte restano fuori dall'automazione ATTIVO (automazione-db §4.2)
  * [x] Le aziende dei pgTAP nascono tutte da `dbops.fn_pgtap_crea_emittente`, anche quella del contesto
        operatore di default: `20_code/dbops/20261127-39` le fa gestire ogni utility ammessa oggi per `EF`, senza
        parametri (il verbo di dominio non le attiva, D-U-8). `20_code/anagrafiche/20261127-40`: i dati di
        sviluppo (`fn_provisiona_dati_di_sviluppo`) attivano `BASE` per DEVA e DEVB
  * [x] pgTAP nuovo `anagrafiche/test-utility-gestita-fk-v1` (10): la forma delle sette FK, la riga predefinita,
        il BA su un'utility gestita e la sua utility sul collegamento, la cancellazione con e senza BA, il BA e il
        listino su un'utility non gestita, il cambio d'azienda, il lucchetto. Adeguati: i test che inserivano a
        mano la riga dell'emittente ora la completano (`test-parametri-importo-utility-v1`,
        `test-fondi-fattura-governo`, `test-nc-rata-unica-v1`, `test-numerazione-guard-coerenza-v1`,
        `test-stati-doc-fiscale-congela-fiscale`); `test-numero-prefisso-registro-v1` dà all'azienda che cerca le
        due utility del test; `test-fn-crea-emittente-fiscale-v1` (14) cerca la tabella dell'azienda con `\M`,
        non `emittenti_fiscali_utilities`
  * [x] Prova sullo scratch (2026-11-27), con l'allineamento e il lucchetto simulati: 63 pgTAP mirati (chi nomina
        la riga dell'emittente, il collegamento, i listini per categoria, la creazione di BA ed emittenti), nessuna
        regressione. I rossi presenti anche senza U3 restano gli stessi (`test-distinta-numerazione-registro-v1` 2,
        `test-rls-billing-account-returning-secondo-emittente` 1, `test-lista-colonna-vuoto-ordinato-come-massimo-v1`
        1, `test-numero-prefisso-registro-v1` 1, `test-utilities-tipi-ruolo-guard-uscita-ef-v1` 1: la prova gira da
        proprietario). ⚠️ U3 tocca ogni pgTAP che crea un billing account: la suite intera la lancia Tid dopo l'apply
  * [x] Guide (2026-11-27): `emittenti-fiscali` §«Le utilities che l'azienda gestisce» riscritta (era ⚠️ in §7) e
        «Vedi anche» con gli orfani; `generazione-cliente` §Billing account (guida indietro: il BA nasce solo su
        un'utility gestita); la nota `_emittente-del-billing-account.md` (il quinto cancello, l'utility del
        collegamento); la pagina `manual/` della tabella (chi usa la riga). Coerenti: `gestione-listini`,
        `fatturazione`, `gestione-commesse`, `gestione-delle-istanze-utility`, `soggetti-e-ruoli-anagrafici`,
        `_chiave-unica-cliente.md` (nominano gli oggetti per altro)
  * [x] Registro del guard (C3): la riga di `reseller` resta a [brief-db-reseller](../../work-in-progress/brief-db-reseller.md)
  * [x] Apply (Tid), pgTAP verdi, doc auto-generata rigenerata (2026-11-27); B-7 sullo scratch: zero accumuli,
        zero restringimenti (U3 non porta codici nuovi: i rifiuti sono `23503` delle FK)
  * [x] Richiesta al BE (con U4): i sette nomi `fk_…_utility_gestita` nella traduzione dei vincoli (`23503` →
        «l'azienda non gestisce questa utility», sulla cancellazione «la riga è usata»); il drawer del cliente non
        propone utility che l'azienda non gestisce — ✅ girata con §10, fatta dal team BE/FE (§11.1, PR #276, 2026-11-28)
* **U4 — il BB delle utility ammesse e la chiusura** (C2, §7, §7-bis)
  * [x] `20_code/anagrafiche/20261127-41`: `anagrafiche.fn_utilities_emittente(emittente, ruolo del soggetto
        facoltativo)`, sede unica della regola: una riga per utility ammessa oggi per `EF` (e per il ruolo, se
        dato), con `gestita` (riga presente, azienda accesa), `riga_id` e i parametri effettivi; un ruolo che non è
        un emittente è `E_PARAMETRO_INVALIDO` (2026-11-27)
  * [x] `20_code/anagrafiche/20261127-42`: `fn_lookup_utilities_per_ba` legge il BB e propone solo le utility
        gestite; firma, guard e risoluzione dell'azienda invariati (2026-11-27)
  * [x] pgTAP nuovo `anagrafiche/test-fn-utilities-emittente-v1` (9). Prova sullo scratch: 0 → 9 ok; invariati e
        verdi `test-fn-lookup-utilities-per-ba`, `…-legge-il-ba-v1`, `test-parametri-importo-utility-v1`; guardrail
        verdi (2026-11-27)
  * [x] Doc: la pagina `manual/` del lookup, il «Vedi anche» e il testo di `emittenti-fiscali` (2026-11-27)
  * [x] Apply (Tid), pgTAP verdi, doc auto-generata rigenerata (2026-11-27); B-7 sullo scratch: zero accumuli,
        zero restringimenti. Gli oggetti nuovi dei quattro giri sono tutti citati da una guida o nota (`guide_coinvolte`)
  * [x] La richiesta al BE/FE (§10): da girare dopo l'apply. Restano del BE: `configurazione-liste` §11.1 (la
        tendina, ⚠️ in §7) e le due pagine `manual/` del BE, che si riscrivono quando la tendina passa al BB — ✅ girata con §10, fatta dal team BE/FE (§11.1, PR #276, 2026-11-28)
* Coda dei giri (2026-11-28): un censimento saltato da D-U-13
  * [x] Baseline di Tid del 2026-11-28: `ui/test-fn-preset-di-base-v1` si fermava al test 7 su
        `E_ATTIVO_BLOCK_CHILDREN_ACTIVE`. Spegneva l'azienda di `dbops.fn_pgtap_crea_emittente`, che da U1 nasce
        gestendo le sue utility. Il censimento di U2 aveva cercato chi spegne un'azienda nei verbi e nei builder,
        non nei pgTAP. Corretto il test: prima cancella le righe dell'azienda (senza BA né documenti, la strada di
        D-U-13), poi la spegne. Censimento su tutto `db/pgtap/`: l'unico altro file che spegne un'azienda,
        `vendite/test-registri-per-emittente-v1`, si aspetta il rifiuto. Sullo scratch: 25/25 (2026-11-28)
  * [x] La corsa di Tid su dbdev: verde (2026-11-29)
* **U5 — le risposte alle domande del BE** (§12.0, 2026-11-28)
  * [x] D-U-15 (2026-11-28): la riga 965 di `ui/lista_colonna.csv` spenta (`attivo` da `t` a `f`, una cella),
        come le altre colonne ritirate delle liste: la riga del preset (`86,965`) resta, come per loro. Nessun
        changeSet: il mirror rilegge il CSV, e `attivo` è una colonna dell'installazione che il software scrive
        finché la riga è intatta (§11.7). Provato sullo scratch da migratore: lo spegnimento passa, senza blocchi
        (`ui.lista_colonna` non ha il block ATTIVO). ⚠️ Su una installazione che ha personalizzato la riga la
        colonna resta accesa, ed è giusto così: la riga è sua
  * [x] D-U-16 (2026-11-28): `20_code/script/20261128-01`, `script.fn_get_ba_nuovo_emittente_sr_id(text)`,
        BEGIN ATOMIC, STABLE, INVOKER. Lo leggono `20_code/anagrafiche/20261128-02`
        (`trgfn_billing_account_link_ef`, passi 1 e 2) e `20_code/script/20261128-03`
        (`fn_get_ba_emittente_sr_id`, livelli 2 e 3; resta sql a stringa, STABLE, COST 5000). La guardia di sessione
        era `IS NOT NULL` in una e `> 0` nell'altra: si equivalgono, perché `fn_utente_di_sessione` risponde NULL o
        un id positivo. Fuori dal perimetro, perché è un'altra regola: `fn_get_emittente_fiscale_id` (senza BA, la
        sola predefinita) e `fn_get_ba_emittente_sr_id_installazione` (collegamento, poi predefinita)
  * [x] La prova del piano (2026-11-28, fatto datato): su dbdev, come `zeroerp_app` con un operatore, 42 billing
        account visibili; il corpo nuovo in `pg_temp` contro il vivo, `EXCEPT ALL` a zero nei due versi (BA veri,
        id inesistenti, NULL); il piano della policy di `billing_account` identico (la funzione resta una chiamata
        nel filtro); tempi uguali (6-7 ms sui 42 BA, collegati e non)
  * [x] `20_code/dbops/20261128-04`: `dbops.fn_pgtap_crea_cliente_ba`, senza utility la prima gestita, in ordine
        di catalogo, dall'azienda del BA per il ruolo CL (`fn_utilities_emittente`); errore esplicito senza utility
        gestite o senza aziende; COMMENT
  * [x] pgTAP nuovo `dbops/test-fn-pgtap-crea-cliente-ba-utility-gestita-v1` (8): il BB e le sue due sedi,
        l'azienda che gestisce una sola utility, diversa dalla prima a catalogo, col terzo parametro e con l'azienda
        di chi agisce, l'azienda senza utility, l'utility passata e non gestita
  * [x] Prova sullo scratch (2026-11-28), i quattro changeSet in testa a 59 pgTAP (chi nomina il trigger z90, la
        risoluzione del BA, i risolutori dell'emittente, i builder dei clienti e le utility gestite): il nuovo 0 → 8
        ok, 56 verdi e invariati. Due rossi c'erano già e restano identici con e senza il giro:
        `test-rls-billing-account-returning-secondo-emittente` (1) e `test-snapshot-indirizzi-fattura-v1` (1). Non
        provabile in transazione `vendite/test-documenti-numerazione-trasloco-v1` (non comincia con `BEGIN`).
        ⚠️ Il builder lo usano 233 pgTAP: su un'azienda che gestisce tutto la scelta non cambia, e la suite intera
        la lancia Tid dopo l'apply. Guardrail dei changeSet e dei pgTAP verdi
  * [x] Doc (2026-11-28): le pagine `manual/` del BB (nuova), del trigger z90, della risoluzione e del builder;
        `pgtap-come-si-scrive-un-test` (la tabella dei builder); `_emittente-del-billing-account.md` e il «Vedi
        anche» di `emittenti-fiscali` (la sede della regola). Coerenti, perché il comportamento non cambia:
        `generazione-cliente`, `soggetti-e-ruoli-anagrafici`, `architettura-permessi-e-autorizzazioni`
  * [x] Apply (Tid), pgTAP verdi, doc auto-generata rigenerata (2026-11-28). Verificato su dbdev: i quattro
        changeSet nel `databasechangelog`, la colonna 965 spenta, il BB presente. B-7 non serve: U5 non porta codici
        nuovi né cambia una condizione di rifiuto
  * [x] D-BE-1 sì (Tid, 2026-11-28): `E_UTILITY_NON_GESTITA` (`DATO_ERRATO`, messaggio 1572, frase chiusa) appeso a
        `config/codici_errore.csv` e `config/messaggi_errore.csv`, sul modello di `E_FONDO_SOGLIE_INCOMPLETE`: lo
        solleva il backend traducendo il `23503` per nome del vincolo. Nessun changeSet: i due mirror rileggono i
        CSV. Provato sullo scratch con le due righe simulate: invariati e verdi i sei presidi del catalogo
        (`test-codici-errore-identita`, `test-messaggi-errore-causa-soluzione-non-vuote-v1`,
        `test-catalogo-messaggi-errore-completo`, `test-codici-errore-obsoleto-dal`,
        `test-presidi-codici-corpo-leggibile-v1`, `test-punti-canale-campo-v1`); guardrail dei CSV verde. Guida
        `emittenti-fiscali`: il codice nella tabella dei rifiuti, e corretta la frase sul DDT senza cliente (§12.9)
  * [x] Il migrate delle due righe (Tid, 2026-11-28; verificato sul catalogo dalla sessione DB)
  * [x] La richiesta al BE/FE, dopo l'apply: §12.8, da girare (2026-11-28)
* [x] La suite pgTAP intera di chiusura (Tid): verde (2026-11-29)
* [x] Archiviazione in `work-done/2026/` (2026-11-29)

## 9. Verifica critica della sessione DB (2026-11-27)

Fatta sul catalogo dello scratch (`pg_get_functiondef`, `pg_trigger`, `pg_constraint`) e sui seed di `80_data`:
l'analisi di §4-bis era stata fatta sulla doc, senza interrogare il DB. Le decisioni di §6 reggono nel verso
(l'elenco serve, chiuso, una sede); cambiano l'ordine del piano e due sedi.

### V1 — La matrice non ha seed: con D-U-7 un'installazione nuova non scrive niente

`80_data/sql/config/utilities_tipi_ruolo.csv` **non lo carica nessun changeSet** (è un mirror dormiente), e non
ha righe per `EF`: solo `CL` e `FO`, col gas spento. Su un database costruito da zero (CI, installazione nuova)
la matrice è vuota (sullo scratch: zero righe, 2026-11-27, fatto datato coerente col seed non caricato). Oggi il
guard *fail-open* lascia passare tutto e la tendina non mostra niente. Con D-U-7 *fail-closed* nessuna azienda
attiva un'utility e nessun listino per categoria si scrive finché qualcuno non popola la matrice; la proposta
di D-U-8 è vuota. I fixture pgTAP che scrivono `emittenti_fiscali_utilities` o `categorie_clienti_listini`
devono costruirsi anche le righe della matrice.

* **D-U-10 — la matrice del primo impianto.** (a) Il seed si carica (un changeSet `80_data` nuovo), con le
  righe `EF` e quelle dei ruoli dei soggetti per ogni utility del catalogo; (b) resta vuota, la popola il
  SUPER_ADMIN, e la guida scrive il primo impianto: prima la matrice, poi le utility dell'azienda.
  Proposta **a**: un catalogo di utility senza una matrice è un'installazione che non fattura, e D-U-2 chiusa
  lo rende un blocco, non un default.

### V2 — L'uscita da `EF` avviene anche senza scrivere

La matrice ha `valido_dal`/`valido_al` (e `validita`, storicizzata). Un'utility esce da `EF` **quando passa la
data**, senza nessuna scrittura da rifiutare: il rifiuto di D-U-7 sull'«uscita» non la vede. Il rifiuto va
messo sul **gesto**, non sul giorno: con aziende che tengono l'utility, su una riga `EF` si rifiutano
`attivo → false`, `valido_al` valorizzato, `DELETE` e il cambio di `utility_id`/`tipo_ruolo_id`. Non chiede
una decisione: è la forma corretta di D-U-7.

### V3 — D-U-3 e D-U-6 fanno dell'`attivo` della riga una copia di quello dell'emittente

> ⚠️ **Corretta il 2026-11-27 (sera), nel giro U2**: la frase «su `emittenti_fiscali` c'è solo il blocco di
> `user_emittente_attivo`» è falsa. C'è anche il blocco generato dall'automazione ATTIVO sulla FK della riga
> (`trg_emittenti_fiscali_a10_emittenti_fiscali_utilities_bl_fafe8a`, `trgfn_prevent_deactivate_if_children`):
> un'azienda con righe accese non si spegne. La ricerca aveva filtrato i trigger per nome, non per funzione.
> Con D-U-11 (la riga sempre accesa) ne nasce D-U-13 (§8-bis, U2). La conclusione di V3 regge: la cascata non
> esiste, e una copia dell'`attivo` dell'emittente resta da evitare.

Con D-U-3 la riga si spegne solo con l'emittente, con D-U-6 si riaccende solo con lui: `attivo` della riga e
`emittenti_fiscali.attivo` dicono la stessa cosa in due sedi, tenute allineate da un trigger a cascata nei due
versi che **oggi non esiste** (su `emittenti_fiscali` c'è solo il blocco di `user_emittente_attivo`;
`trgfn_child_requires_active_parent` della riga scatta quando si scrive la riga, non il padre). E apre un buco:
emittente spento → righe spente → nessuna azienda «tiene attiva» l'utility → `EF` esce dalla matrice →
emittente riacceso → righe riaccese da sole. Il guard della matrice non scatta: il trigger è `UPDATE OF
utility_id, emittente_soggetto_ruolo_id`, non di `attivo`. Risultato: una riga accesa su un'utility non
ammessa.

* **D-U-11 — l'`attivo` della riga.** (a) La riga non ha uno stato suo: «gestita» = riga presente ed emittente
  acceso; `attivo` resta fisso a `true` (un `CHECK`) o si toglie, e i lettori leggono quello dell'emittente.
  D-U-6 non serve più (non c'è niente da riaccendere), e D-U-7 conta le righe presenti. (b) Come deciso, con la
  cascata nei due versi e il guard della matrice esteso a `attivo`. Proposta **a**: una verità, una sede.

### V4 — Il billing account nasce sull'azienda predefinita, poi si sposta

Il collegamento nasce in `trgfn_billing_account_link_ef` con l'azienda di chi agisce o la predefinita, e
`fn_crea_billing_account` senza sessione lo **modifica** subito verso l'azienda chiesta
(`_emittente-del-billing-account.md`, che descrive già lo stesso difetto per albero e istanza). Un controllo
immediato alla nascita giudica la predefinita: un BA del gas chiesto per un'azienda che il gas lo gestisce è
rifiutato se la predefinita non lo gestisce. Il controllo di D-U-4 sul collegamento va **differito** (a fine
transazione), e la modifica subito dopo la nascita passa dallo stesso controllo del quinto cancello.

### V5 — La sede del controllo: c'è già la chiave per una FK composta

Il piano (§8 punto 3) mette la regola dell'azienda nel guard generico `trgfn_guard_utility_tipo_ruolo_by_cols`,
che ragiona per **tipo** di ruolo: è una seconda regola nel BB di un'altra, e su `emittenti_fiscali_utilities`
stessa sarebbe circolare (la riga controllerebbe se stessa). Ma la tabella ha già
`uq_emittenti_fiscali_utilities_emittente_utility (emittente_soggetto_ruolo_id, utility_id)`, e le tabelle con
l'emittente diretto hanno le stesse due colonne: `listini`, `commesse`, `categorie_clienti_listini` (NOT NULL),
`fatture`, `registri_fatturazione`, `fatturazione_lotti` (utility nullable: una FK `MATCH SIMPLE` non giudica il
NULL, che è ciò che D-U-4 vuole). Una FK composta verso quella chiave dà in un colpo D-U-4 sulle tabelle
dirette e D-U-9 (il `DELETE` è rifiutato dalla FK, senza un trigger di `anagrafiche` che legga `vendite`).
Per il billing account serve `utility_id` sul collegamento `emittenti_fiscali_billing_account`, legato al BA
da una FK composta (sul BA serve un `UNIQUE (id, utility_id)` che oggi non c'è); la riga predefinita ha il BA
NULL e non si giudica. La FK `DEFERRABLE INITIALLY DEFERRED` chiude anche V4 e il quinto cancello.

* **D-U-12 — dove si giudica la coppia.** (a) FK composte verso `emittenti_fiscali_utilities`, con
  `utility_id` sul collegamento del BA; (b) guard di secondo livello sul registro dell'automazione, come in §8.
  Proposta **a**: è dichiarativa, copre la cancellazione senza codice, e la colonna in più non può divergere
  (l'utility del BA è immutabile e la FK la lega).

### V6 — L'allineamento viene prima del vincolo, e non è un `UPDATE`

Il punto 5 di §8 va **prima** dei punti 2 e 3: in CI i dati di seed che hanno emittente e utility, e i fixture
pgTAP che creano BA, listini, commesse, fatture, sarebbero rifiutati dal vincolo nuovo. Serve: le righe di
`emittenti_fiscali_utilities` nel seed per le aziende di seed (se ce ne sono), un seed di macchina dichiarato
per dbdev (§11.7) oppure la correzione a mano di Tid, e il **censimento dei fixture pgTAP** che scrivono le
tabelle di V5. È il costo vero del giro, e va nel piano come voce sua.

### Le guide, in più

D-U-4 tocca il collegamento del BA, che l'elenco di testata non aveva fra gli oggetti. Rilanciato
`scripts/guide_coinvolte.py --oggetti` con `anagrafiche.emittenti_fiscali_billing_account` (2026-11-27):

| Guida o nota | Esito |
| --- | --- |
| `dbzero/anagrafiche/_emittente-del-billing-account.md` | **guida indietro** nel giro del vincolo: il quinto cancello e la nascita differita (V4) |
| [soggetti-e-ruoli-anagrafici](../../../guide/soggetti-e-ruoli-anagrafici.md), `_chiave-unica-cliente.md` | da leggere nel giro: nominano il collegamento per la chiave del cliente, non per l'utility |

## 10. La richiesta al team BE/FE (2026-11-27, dopo U1 … U4)

> **Da:** sessione DB (`dev/db-tid`). **A:** team BE/FE. **Quando:** all'arrivo del giro U4 (`/arrivi-db`), prima di
> cominciare. Se un lettore chiede qualcosa al DB, la richiesta torna tutta insieme.

Il modello è cambiato (§6): `anagrafiche.emittenti_fiscali_utilities` è l'**elenco delle utility che l'azienda
gestisce**, e un'azienda tratta solo quelle. Il database lo fa valere; il backend oggi lo ignora in quattro punti
noti, e il censimento deve trovare gli altri.

### R-1 — Il censimento (prima di tutto)

Censisci, in `backend/` e `frontend/`, **tutti** i lettori che contano su una di queste proprietà ritirate. L'elenco
dei file qui sotto è il punto di partenza, non il confine:

| Proprietà ritirata | Ora | File già noti |
| --- | --- | --- |
| «la riga c'è = l'azienda ha personalizzato i parametri» (`record_id` NULL = «non configurata») | la riga c'è = l'azienda **gestisce** l'utility; personalizzata = almeno un parametro | `LookupRepository.list_entity_utility_matrix`, `EmittentiFiscaliUtilitiesRepository` |
| «decimali e metodo sono obbligatori sulla riga» | facoltativi: NULL = policy dell'azienda e valori di sistema | `EmittentiFiscaliUtilitiesRepository.create_record` |
| «`attivo` della riga si spegne e si riaccende» | sempre `true` (`chk_emittenti_fiscali_utilities_attivo`, `23514`) | il drawer «Gestisci utilities» |
| «cancellare la riga = togliere l'override» | cancellare la riga = **togliere l'utility all'azienda**, ammesso solo senza billing account né documenti (`23503`) | `EmittentiFiscaliUtilitiesRepository.delete_record` |
| «un'utility senza righe nella matrice è aperta a tutti» (`fail-open`) | non è ammessa per nessuno | `api_emittenti_fiscali.md` righe 84 e 635 |
| «la tendina propone ogni utility ammessa per `EF` e per il ruolo» | solo quelle che l'azienda gestisce | `LookupRepository.list_utilities_per_emittente`, endpoint `utilities-per-emittente` |

### R-2 — Le due copie della regola si ritirano (regola del 2)

La regola delle utility ammesse ha una sede sola: `anagrafiche.fn_utilities_emittente(emittente_soggetto_ruolo_id,
ruolo_codice_soggetto DEFAULT NULL)`. Colonne: `utility_id`, `codice`, `descrizione`, `gestita`, `riga_id`
(la riga dell'azienda, NULL se non c'è), `arrotondamento_importi_dec`, `metodo_arrotondamento_importi`,
`minimo_soglia_min`, `minimo_soglia_max`, `personalizzata`. Un ruolo che non è un emittente è
`E_PARAMETRO_INVALIDO`.

* **La tendina** (`utilities-per-emittente`, `LookupRepository.list_utilities_per_emittente`): legge il BB e tiene
  `gestita`; con un billing account c'è già `anagrafiche.fn_lookup_utilities_per_ba`, che fa lo stesso. La copia
  applicativa si ritira nello stesso giro.
* **Il drawer dell'azienda** (`LookupRepository.list_entity_utility_matrix` con `overrides_table` =
  `emittenti_fiscali_utilities`): legge il BB senza ruolo (tutte le utility attivabili, con `gestita` e
  `riga_id`). Se il metodo generico serve ad altre tabelle, resta per quelle; per l'emittente no.

### R-3 — Il drawer «Gestisci utilities» diventa «attiva sì o no, più i parametri» (D-U-5, D-U-8, B-8)

* lo scrive solo il **SUPER_ADMIN** (D-U-5);
* **attivare** = inserire la riga, senza parametri obbligatori;
* **i parametri** = modificare la riga; «togli l'override» = riportare i parametri a NULL, **non** cancellare;
* **disattivare** = cancellare la riga: il database la rifiuta (`23503`) se un billing account o un documento la
  usa. Non c'è un interruttore `attivo`;
* **alla nascita di un'azienda** il drawer propone le utility da attivare (il BB sull'azienda nuova: tutte
  `gestita = false`); l'attivazione resta un gesto esplicito (D-U-8);
* un'azienda che gestisce utility non si spegne (`E_ATTIVO_BLOCK_CHILDREN_ACTIVE`): prima si cancellano le sue
  righe (D-U-13). Il messaggio va reso comprensibile nel drawer dell'azienda.

Chiude B-8 del [registro dei residui](../../work-in-progress/registro-residui-aperti.md): ✅ tolta dal registro e da PROJECT_CONTEXT il 2026-11-28.

### R-4 — I rifiuti nuovi da tradurre

| Che cosa | Codice / vincolo | Dove nasce |
| --- | --- | --- |
| Un BA, un listino, un listino per categoria, una commessa, una fattura, un registro, un lotto su un'utility che l'azienda non gestisce; il cambio d'azienda di un BA verso un'azienda che non la gestisce | `23503` su `fk_emittenti_fiscali_ba_utility_gestita`, `fk_categorie_clienti_listini_utility_gestita`, `fk_listini_utility_gestita`, `fk_commesse_utility_gestita`, `fk_fatture_utility_gestita`, `fk_registri_fatturazione_utility_gestita`, `fk_fatturazione_lotti_utility_gestita` (al COMMIT: sono differite) | creazione cliente, cambio d'azienda, listini, commesse, fatturazione |
| La cancellazione della riga dell'azienda ancora usata | `23503` sulle stesse FK, dal lato del padre | drawer «Gestisci utilities» |
| Una riga dell'azienda spenta | `23514` su `chk_emittenti_fiscali_utilities_attivo` | drawer |
| Azienda o utility della riga cambiate | `E_CODICE_NON_MODIFICABILE` | drawer |
| La riga `EF` della matrice con una data di fine | `E_UTILITY_EF_SENZA_SCADENZA` | pannello della matrice utility/ruoli |
| La riga `EF` della matrice spenta, cancellata, spostata o con data d'inizio futura mentre un'azienda gestisce l'utility | `E_UTILITY_EF_GESTITA` | pannello della matrice |
| Un'utility senza nessuna riga nella matrice | `E_UTILITY_RUOLO_NON_AMMESSO` (prima passava) | ogni tabella del registro del guard |

Il servizio dell'emittente traduce già i `CHECK` della tabella per nome: le voci nuove si aggiungono alla stessa
mappa, con il campo dove c'è.

### R-5 — Le pagine del BE

* `docs/it/backend/core/manual/api_lookup_dedicati.md` §4 e `docs/it/backend/anagrafiche/manual/api_emittenti_fiscali.md`
  (la nota della tendina, §6.1, le righe 84 e 635 sul `fail-open`);
* `docs/it/guide/configurazione-liste.md` §11.1 (la combo «Utility»), marcata ⚠️: si riscrive quando la tendina
  passa al BB, togliendo il rimando a questo brief (una guida non rimanda ai brief).

## 11. L'esito del team BE/FE (2026-11-28)

> **Da:** sessione BE/FE (`dev/backend-tid`). **A:** Tid e team DB. Lavoro non committato al 2026-11-28.

### 11.1 Fatto

* **R-1, il censimento.** Lettori adeguati: il drawer dell'azienda (`EmittentiFiscaliUtilitiesRepository`, service e
  view, `EmittenteFiscaleUtilitiesTab`), la combo «Utility» (`LookupRepository.list_utilities_per_emittente`,
  `UtilityPerRuoloSelect`, `useUtilityDefaultId`, i 5 drawer e i 3 form dei documenti, i 9 filtri di lista), la lista
  «Utilizzo» della matrice (testi), il test `test_group_attivita_parametri_importo_db` (cancellava la riga per
  «togliere l'override»: ora la riporta senza parametri). Non dipendono dalla proprieta': `list_utilities_per_ruolo`
  (gia' strict) e il service della matrice (utility e ruolo gia' fermi).
* **R-2.** Il drawer legge `fn_utilities_emittente` (piu' i valori scritti della riga, che il form modifica);
  `LookupRepository.list_entity_utility_matrix` ritirato. La combo legge lo stesso BB: con `emittente_fiscale_id`
  le gestite dall'azienda (drawer e form, azienda del documento), senza le gestite nel perimetro (filtri di lista);
  decisioni di Tid del 2026-11-27. Se l'azienda non gestisce `DEFAULT_UTILITY`, il campo parte vuoto.
* **R-3.** Attiva = POST col solo `utility_id`; parametri facoltativi e annullabili; «togli i parametri» = PATCH a
  NULL; disattiva = DELETE, `23503` tradotto in `E_ANAG_FK` col messaggio parlante; `attivo` fuori contratto (400);
  solo SUPER_ADMIN (`AdminAPIView`). Alla nascita di un'azienda si apre il drawer delle sue utility (D-U-8). Il
  parametro non scritto mostra l'effettivo, sottotono (chiude B-8).
* **R-4, in parte.** Drawer: le 7 FK lato padre, il CHECK `attivo`, `E_CODICE_NON_MODIFICABILE` (dal DB).
  Pannello della matrice: `E_UTILITY_EF_GESTITA` arriva col messaggio del catalogo e il campo `attivo` (provato sul
  DB vero). Policy generate rigenerate (DB allineato a git) e ripieghi aggiunti per i due codici nuovi.
* **R-5.** `api_emittenti_fiscali.md` §6, `api_lookup_dedicati.md` §4, `api_utilities_tipi_ruolo.md`,
  `configurazione-liste.md` §11.1 (senza rimando al brief), cataloghi BB e indice.
* Presidi sul DB vero: `test_emittente_utility_gestita_db` (5), `test_lookup_utilities_per_emittente_api` (3 sul DB).

### 11.2 Domande al team DB

* **Q-DB-1 — lo spegnimento di un'azienda che gestisce utility (D-U-13).** Il rifiuto arriva come
  `E_ATTIVO_BLOCK_CHILDREN_ACTIVE`, il cui hint dice di **disattivare** le righe collegate: per
  `emittenti_fiscali_utilities` e' falso, la riga non si spegne (CHECK `attivo`) e il rimedio e' cancellarla. E il BE
  non puo' dire quale figlia blocca: `child_table` sta solo in `dbops.error_log`. Proposta: per questa figlia il
  guard risponda `E_ATTIVO_BLOCK_CHILDREN_EXIST` (la colonna `attivo` c'e' ma non e' uno stato), oppure un codice
  dedicato; in piu', la figlia come bersaglio dell'eccezione. Senza, il drawer dell'azienda mostra il messaggio
  generico e un rimedio sbagliato.
* **Q-DB-2 — la colonna `override_attivo` della lista `config.utilities_tipi_ruolo_usage`.** Con D-U-11 e' sempre
  vera: va ritirata dal seed della lista (e la proiezione del repository con lei, lato BE nello stesso giro).

### 11.3 Decisione per Tid

* **D-BE-1 — le FK `*_utility_gestita` lato figli.** Creazione del cliente, cambio d'azienda del BA, listini,
  listini per categoria, commesse, fatture, registri e lotti: oggi il `23503` cade sul ripiego generico di ogni
  service. La combo ora non propone utility non gestite, quindi il caso nasce solo da un chiamante che la salta. Per
  tradurlo bene serve la stessa voce in 6-7 service: e' un BB nuovo, `FK_UTILITY_NON_GESTITA` sul modello di
  `FK_CLIENTE_DIVERSO_DA_BA`, e chiede un codice a catalogo (`E_UTILITY_NON_GESTITA`, lavoro DB). Da decidere se
  farlo e con quale codice.

### 11.4 La verifica critica del lavoro BE/FE (2026-11-28, `/verifica`)

* **Corretto.** I parametri d'importo arrivavano grezzi al DB, in POST e in PATCH: un valore non numerico usciva col
  testo di PostgreSQL, senza il campo (la POST li validava finche' erano obbligatori). Ora li legge
  `_parametri_utility` del service, col tipo e col campo. La lista del drawer non aveva un `ORDER BY` suo (quello del
  BB non vale per la query che lo legge): ora per descrizione. Presidi: `test_emittenti_fiscali_capability` (2) e
  `test_emittente_utility_gestita_db.test_lista_dal_bb`, rossi col codice di prima.
* **D-BE-2 — la combo al cambio d'azienda: ✅ fatto (decisione di Tid, 2026-11-28).** `UtilityPerRuoloSelect`
  rileggeva le voci quando cambia l'azienda del form, ma teneva il valore gia' scelto anche se la nuova azienda non
  lo gestisce: il campo sembrava vuoto e il valore partiva (il super admin multi-azienda, col default calcolato sul
  perimetro prima di scegliere l'azienda). Ora il valore si ritira quando cambia la chiave (azienda o ruolo) e il
  valore no, cioe' per un cambio dell'utente; non si tocca all'apertura di un documento (i drawer caricano il form
  intero, azienda e utility insieme), su un campo disabilitato, ne' dopo una lettura fallita. Presidio:
  `UtilityPerRuoloSelect.spec.js` (5 casi; quello del ritiro e' rosso senza la correzione).
* **Q-DB-3 — un DDT o un reso con utility e senza billing account:** la richiesta al team DB e' in §11.5.
* **Q-DB-4 — il builder `fn_pgtap_crea_cliente_ba` sceglie un'utility che l'azienda non gestisce:** la richiesta
  al team DB e' in §11.6 (dal giro degli smoke del 2026-11-28).

### 11.5 Richiesta al team DB: Q-DB-3 (2026-11-28)

> **Da:** sessione BE/FE (`dev/backend-tid`). **A:** team DB. Nato dalla verifica critica di §11.4.

**Il caso.** `vendite.ddt` e `vendite.resi` hanno `billing_account_id` e `utility_id` **facoltativi** e
`emittente_fiscale_id` obbligatorio (doc auto-generata, 2026-11-28). La coppia azienda e utility di un documento si
garantisce oggi solo passando dal billing account (FK composta col BA, §4-bis): con il BA a NULL la FK composta non
scatta (`MATCH SIMPLE`), e un DDT senza cliente (il form lo ammette: l'utility come **filtro** degli articoli) o un
reso che ne discende possono portare un'utility che la loro azienda **non gestisce**, senza nessun rifiuto. E' un
ramo che il modello ammette, contro D-U-1 («un'azienda tratta solo le utility che gestisce»).

Preventivi, offerte e ordini **non** sono nel caso: lì `billing_account_id` e' `NOT NULL`, e la coppia arriva dal BA.

**Da decidere e fare lato DB:**

1. Se la regola vale anche per l'utility di un documento senza cliente (la proposta: sì, perche' D-U-1 non distingue
   l'uso dell'utility). Se no, il limite va scritto nella guida
   [emittenti-fiscali](../../../guide/emittenti-fiscali.md) §«Le utilities che l'azienda gestisce», che oggi dice
   «gli altri documenti di vendita prendono l'utility dal loro billing account».
2. Se sì: la stessa forma delle altre sette, una FK composta differita verso
   `anagrafiche.emittenti_fiscali_utilities (emittente_soggetto_ruolo_id, utility_id)` (nomi proposti
   `fk_ddt_utility_gestita`, `fk_resi_utility_gestita`), con la colonna dell'azienda nella forma che la FK chiede
   (le testate portano `emittente_fiscale_id`, la PK, come i listini prima di V5); censimento dei fixture pgTAP e dei
   seed che scrivono DDT e resi con utility e senza BA (V6).
3. Ricaduta BE/FE, che torna come richiesta: le due FK nuove entrano nella mappa
   `_UTILITY_FK_CONSTRAINTS` del service dell'emittente (lato padre, la cancellazione della riga) e, lato figli, nella
   stessa decisione D-BE-1 (§11.3). La combo del DDT passa gia' l'azienda del documento (R-2): non propone utility
   non gestite.

### 11.6 Richiesta al team DB: Q-DB-4, l'utility di default del builder `fn_pgtap_crea_cliente_ba` (2026-11-28)

> **Da:** sessione BE/FE (`dev/backend-tid`). **A:** team DB. Nato dal giro degli smoke del 2026-11-28.

**Il caso.** `dbops.fn_pgtap_crea_cliente_ba(p_etichetta, p_utility_id, p_emittente_soggetto_ruolo_id)`, senza
utility, prende la **prima utility a catalogo** (`SELECT u.id FROM config.utilities u ORDER BY u.id LIMIT 1`, dal
catalogo, 2026-11-28). Dopo U2 quella scelta vale solo per un'azienda che gestisce **tutte** le utility. Quando il BA
si lega a un'azienda che non gestisce quell'utility, che sia il terzo parametro oppure l'azienda dell'operatore per
il trigger z90, la chiusura dei vincoli del builder (`SET CONSTRAINTS ALL IMMEDIATE`) la rifiuta con
`fk_emittenti_fiscali_ba_utility_gestita`. Il builder fallisce su un input che il suo contratto dichiara ammesso
(utility facoltativa, emittente qualsiasi).

I pgTAP non lo vedono perché le loro aziende nascono da `dbops.fn_pgtap_crea_emittente`, che le fa gestire ogni
utility ammessa per `EF` (`20261127-39`). Gli smoke sì: scelgono l'emittente di prova come lo sceglie l'operatore
(`seleziona_emittente_di_prova`), e le aziende di sviluppo gestiscono solo `BASE` (`20261127-40`).
**Fatto datato** (dbdev, 2026-11-28): sono in errore `smoke-indirizzi-documento-catena.py` e
`smoke-pratica-doc-sorgente-cross-emittente.py`, sull'emittente DEVA. Una copia dei due con l'utility gestita
passata a mano è verde: il rosso viene solo dal builder.

**Da fare lato DB:**

1. Senza `p_utility_id`, il builder sceglie l'utility fra quelle che **l'azienda del BA** gestisce in
   `anagrafiche.emittenti_fiscali_utilities`. L'azienda va risolta come la risolve il legame: il terzo parametro, se
   c'è; altrimenti l'azienda dell'operatore in sessione (z90); altrimenti l'emittente di default. Se l'azienda non
   gestisce nessuna utility, il builder dà un errore esplicito, come oggi fa con «nessuna utility a catalogo», e non
   lascia arrivare la FK.
2. Con `p_utility_id` passato non cambia niente: decide il chiamante, e la FK resta il giudice.
3. Il `COMMENT` del builder e la sua doc dicono la regola nuova.
4. pgTAP: un caso con un'azienda che gestisce una sola utility, **diversa** dalla prima a catalogo, costruito dal
   test e non preso dai dati.

**Ricaduta BE/FE:** nessuna. I due smoke chiamano il builder senza utility e tornano verdi senza modifiche. Lo
smoke cross-emittente ha già la sua parte (2026-11-28, da committare): l'emittente «estraneo» si sceglie fra quelli
che gestiscono l'utility del preventivo di casa, e non più come «il primo attivo diverso».

### 11.7 Che cosa resta al team BE/FE, dopo le risposte (2026-11-28)

> **Da:** sessione BE/FE (`dev/backend-tid`). Verificato sul repo e su `origin` il 2026-11-28: nessun lavoro BE/FE
> aperto che non aspetti una risposta.

| Aspetta | Che cosa fa il BE/FE |
| --- | --- |
| D-BE-1 «sì» (Tid), poi il codice a catalogo (team DB) | Il BB `FK_UTILITY_NON_GESTITA` e la sua voce nei service dei figli: creazione cliente, cambio d'azienda del BA, listini, listini per categoria, commesse, fatture, registri, lotti. Chiude R-4 |
| Q-DB-2 | La proiezione `override_attivo` esce dal repository della matrice, nello stesso giro del seed |
| ⚠️ Q-DB-3 «sì», caduta il 2026-11-28 (§12.3: il modello la esclude già) | `fk_ddt_utility_gestita` e `fk_resi_utility_gestita` entrano in `_UTILITY_FK_CONSTRAINTS` (lato padre) e, lato figli, nella decisione D-BE-1 |
| Q-DB-1 | Il rifiuto dello spegnimento di un'azienda che gestisce utility, reso nel drawer dell'azienda col rimedio giusto (cancellare le righe) |
| Q-DB-4 | Niente: i due smoke tornano verdi senza modifiche (§11.6) |

Se D-BE-1 è «no», R-4 lato figli resta sul ripiego generico e il limite si scrive in §11.3 prima dell'archiviazione.

## 12. Verifica critica delle domande Q-DB-1 … Q-DB-4 (sessione DB, 2026-11-28)

> **Da:** sessione DB (`dev/db-tid`). **A:** Tid e, per §12.5, team BE/FE. Fatta sul catalogo dello scratch
> (`pg_get_functiondef`, `pg_trigger`, `pg_constraint`, 2026-11-28) e sui seed di `80_data`. Nessun codice
> scritto: le proposte aspettano il via (D-U-14 … D-U-16).

### 12.0 Le decisioni di Tid (2026-11-28)

* **Q-DB-1 e D-U-14 passano a T12**, lo spegnimento dell'emittente, in
  [brief-db-revisione-anagrafiche](../../work-in-progress/brief-db-revisione-anagrafiche.md) §17.1, insieme alla proposta di Tid: un'azienda
  che ha lavorato non si spegne, si ritira con una data (`obsoleto_dal`). Qui restano come storia (§12.1).
* **D-U-15 — (a)**: `override_attivo` si ritira dalla lista 86 (§12.2).
* **Q-DB-3**: chiusa senza risposta da costruire (§12.3); resta la verifica al BE di §12.5.
* **Q-DB-4**: il builder si corregge (§12.4). La forma è la (a) di D-U-16: la regola dell'azienda di un BA nuovo si
  estrae in un BB, perché il builder sarebbe la terza copia (regola del 2, `.codex/AGENTS.md`).
* **D-BE-1 — sì** (Tid, 2026-11-28): il codice `E_UTILITY_NON_GESTITA` a catalogo, sollevato dalla traduzione del BE (§12.6, §12.9).

### 12.1 Q-DB-1 — la causa è la colonna, non il codice

> ⚠️ **Passata a T12** il 2026-11-28 (§12.0): si decide lì, con la data di ritiro dell'azienda.

Il BE ha ragione sul sintomo: lo spegnimento di un'azienda con righe risponde `E_ATTIVO_BLOCK_CHILDREN_ACTIVE`, il
cui rimedio a catalogo è «disattivare le righe collegate», e la riga non si spegne. La causa sta un passo prima.
`dbops.fn_trigger_figlie_presenti` sceglie il codice guardando **se la figlia ha una colonna `attivo`**, e
`emittenti_fiscali_utilities` ce l'ha, fissa a `true` (`chk_emittenti_fiscali_utilities_attivo`). È una colonna di
stato che non porta uno stato. Con D-U-11 la riga non ha uno stato suo, e la colonna lo dice ancora.

⚠️ **Una premessa di U2 che il catalogo smentisce.** U2 ha tenuto la colonna perché «porta l'automazione ATTIVO nei
due versi». Non è così: `fn_run_automations_attivo` monta il block e il require sull'`attivo` del **padre**.
L'`attivo` della figlia serve solo a filtrare: per il block contano le figlie accese, per il require una figlia spenta
non chiede niente. Senza la colonna il block conta **ogni** riga e risponde `E_ATTIVO_BLOCK_CHILDREN_EXIST`, che ha
il rimedio giusto («togliere le righe collegate»). Il require resta e vale per ogni riga: niente nasce sotto
un'azienda spenta. D-U-11 lasciava aperte tutte e due le forme («`attivo` resta fisso a `true` (un `CHECK`) o si
toglie»). U2 ne ha scelta una senza che Tid la decidesse, e su una ragione che non regge.

* **D-U-14 — la colonna `attivo` della riga.** (a) Si toglie, col suo `CHECK`. Il blocco di D-U-13 resta identico
  e cambia solo il codice, che passa a `…_CHILDREN_EXIST` col rimedio vero. (b) Resta, e il guard generico impara a
  riconoscere una colonna `attivo` «finta»: è una regola nuova nel BB di tutti, per un caso solo. (c) Un codice
  dedicato: copia il blocco per una figlia sola. **Proposta (a)**: una verità, una sede (la ragione di D-U-11).
* Per costruirla: il require generato è `AFTER INSERT OR UPDATE OF attivo, emittente_soggetto_ruolo_id`, quindi
  dipende dalla colonna. Servono un `DROP TRIGGER IF EXISTS` (lecito, §11.5), poi il `DROP COLUMN`. Il trigger lo
  rimonta `ci_apply` senza la colonna. Su dbdev il require manca fino alla corsa notturna. Lettori lato DB della
  colonna (`pg_depend`, 2026-11-28): solo il require, il default, il `CHECK` e il `NOT NULL`; nessuna funzione e
  nessuna vista. Il BE la tiene già fuori dal contratto (§11.1 R-3), ma va tolta dalle sue proiezioni.
* **La figlia come bersaglio** (seconda metà di Q-DB-1). È un tema del guard generico, montato su tutte le coppie
  padre e figlia: automazione-db §«I rifiuti, e a chi parlano» oggi mette il bersaglio solo sul require (il padre
  spento). Non è un tema di questo brief. Per il drawer dell'azienda basta `…_CHILDREN_EXIST`, perché il BE sa già
  se l'azienda ha righe (le legge da `fn_utilities_emittente`). Se serve per tutti i block, lo decide Tid come tema a
  parte.

### 12.2 Q-DB-2 — `override_attivo` si ritira: confermato

La colonna non è del DB: la lista 86 (`config.utilities_tipi_ruolo_usage`, sorgente `VISTA`) la legge dalla
proiezione del BE. Lato DB ci sono la riga 965 di `ui/lista_colonna.csv` e la riga `86,965` di
`ui/lista_preset_colonna.csv`. Con D-U-11 è sempre vera. Si ritirano tutte e due. Sono seed di primo impianto per
riga, quindi la forma del ritiro (§11.2 «Ritirare una riga che ha figlie», §11.7) si sceglie nel giro.

* **D-U-15 — la colonna della lista.** (a) Si ritira. (b) Al suo posto «Parametri personalizzati»
  (`personalizzata` del BB). **Proposta (a)**: la lista dice chi usa una riga della matrice, cioè chi gestisce
  l'utility. I parametri li mostra il drawer dell'azienda.

### 12.3 Q-DB-3 — DDT e resi: la coppia è già chiusa, nessuna FK nuova

Il caso descritto in §11.5, un'utility su un DDT senza billing account, **il modello non lo ammette**:
`chk_ddt_ba_utility_insieme` e `chk_resi_ba_utility_insieme` (`CHECK ((billing_account_id IS NULL) = (utility_id IS
NULL))`) legano l'utility al BA. Con il BA la catena è intera:

1. `fk_ddt_ba_cliente` e `fk_resi_ba_cliente` danno al documento l'utility del suo BA;
2. `trgfn_doc_guard_emittente_ba` (`E_DOC_EMITTENTE_BA_INCOERENTE`) dà al documento l'azienda del suo BA;
3. `fk_emittenti_fiscali_ba_utility_gestita` garantisce che l'azienda del BA gestisca quell'utility.

La guida [emittenti-fiscali](../../../guide/emittenti-fiscali.md) («gli altri documenti di vendita prendono l'utility
dal loro billing account») è **coerente**, e lo è anche [gestione-ddt](../../../guide/gestione-ddt.md): utility
facoltativa, ma copia di ciò che dice il BA. Niente da costruire lato DB. La richiesta al BE è in §12.5.

### 12.4 Q-DB-4 — il difetto del builder è confermato, e porta una terza copia

`dbops.fn_pgtap_crea_cliente_ba` senza utility prende la prima a catalogo
(`SELECT u.id FROM config.utilities u ORDER BY u.id LIMIT 1`): su un'azienda che non la gestisce la chiusura dei
vincoli la rifiuta. Il difetto è vero: il builder dichiara facoltativi sia l'utility sia l'azienda.

Prima di creare il BA il builder deve sapere a quale azienda sarà legato, perché l'utility del BA non cambia più.
Oggi la regola «l'azienda di un BA nuovo» (chi agisce, altrimenti la predefinita) è scritta **due volte**:

* nei passi 1 e 2 di `anagrafiche.trgfn_billing_account_link_ef`, il trigger z90 che scrive il legame;
* nei rami 2 e 3 di `script.fn_get_ba_emittente_sr_id`, la «riserva» per il BA non ancora collegato. Il suo
  commento dice «con la STESSA funzione che usa lui», ma è la stessa solo per `fn_resolve_emittente_for_user`. Il
  ripiego sulla predefinita è ricopiato, e la guardia di sessione è scritta in due modi: `IF v_user_id IS NOT NULL`
  nel trigger, `auth_user_id > 0` nella funzione.

Il builder sarebbe la terza copia, quindi per la regola del 2 la regola si estrae.

* **D-U-16 — l'azienda di un BA nuovo.** (a) Un BB in `script` («l'azienda a cui nasce legato un BA», senza
  argomenti) letto dal trigger z90, dalla funzione di risoluzione e dal builder. Le due copie si ritirano nello
  stesso giro, e la guardia di sessione si scrive una volta sola. (b) Il builder ricopia la regola: è la terza
  copia. **Proposta (a)**. Da provare nel giro: `fn_get_ba_emittente_sr_id` è `STABLE COST 5000` e sta nel percorso
  di lettura. Passarla da sottoquery a chiamata non deve cambiarne il piano (guida
  [database-che-resta-veloce](../../../guide/database-che-resta-veloce.md)).
* Il builder, con il BB: azienda = `COALESCE(p_emittente_soggetto_ruolo_id, BB)`; utility = la prima **gestita**
  da quell'azienda secondo `anagrafiche.fn_utilities_emittente`, sempre in ordine di catalogo. Su un'azienda che
  gestisce tutto il risultato non cambia, e i pgTAP di oggi restano verdi. Un'azienda che non gestisce niente dà un
  errore esplicito, come oggi «nessuna utility a catalogo». Con `p_utility_id` passato non cambia niente (punti 1
  … 4 di §11.6).
* Guida indietro nel giro: [pgtap-come-si-scrive-un-test](../../../guide/pgtap-come-si-scrive-un-test.md), la riga
  della tabella dei builder (l'utility di default). La nota `_emittente-del-billing-account.md` nomina le due sedi
  della regola: si aggiorna se nasce il BB.

### 12.5 Richiesta al team BE/FE (nasce da §12.3)

* Il form del DDT usa l'utility come **filtro** degli articoli anche senza cliente (§11.5). Va verificato che, senza
  billing account, l'utility non arrivi alla scrittura: il database la rifiuta con `23514` su
  `chk_ddt_ba_utility_insieme`, e su un reso con `chk_resi_ba_utility_insieme`. Se arriva, il difetto è del form.
  Se il caso è già coperto, basta dirlo.
* In §11.7 la riga «Q-DB-3 sì» cade: `fk_ddt_utility_gestita` e `fk_resi_utility_gestita` non nascono.

### 12.6 D-BE-1, la lettura del team DB

La decisione resta di Tid (§11.3). Il parere del team DB è **sì**. Il codice `E_UTILITY_NON_GESTITA` va a catalogo
(`DATO_ERRATO`, campo `utility_id`) e lo solleva solo la traduzione del BE, mentre la FK resta il giudice. Un trigger
DB che lo sollevasse prima della FK ricopierebbe la FK, che D-U-12 ha scelto proprio per non avere codice. Il
precedente citato dal BE, `E_DOC_CLIENTE_DIVERSO_DA_BA`, è diverso: lo solleva un BB DB, e la FK composta è la rete
sotto. Nel giro si verifica che i presidi del catalogo (`dbops.vw_codici_errore_da_dichiarare` e vicini) ammettano
un codice che il DB non solleva.

### 12.7 Le guide

`scripts/guide_coinvolte.py --oggetti` sugli oggetti di §12.1 … §12.4 (2026-11-28):

| Guida o nota | Esito |
| --- | --- |
| [emittenti-fiscali](../../../guide/emittenti-fiscali.md) | coerente: «si spegne solo dopo aver cancellato le loro righe» è già il rimedio di `…_CHILDREN_EXIST` (D-U-14) |
| [automazione-db](../../../guide/automazione-db.md) | coerente: il block conta ogni riga di una figlia senza `attivo`; il bersaglio solo sul require |
| [gestione-ddt](../../../guide/gestione-ddt.md) | coerente con §12.3 |
| [pgtap-come-si-scrive-un-test](../../../guide/pgtap-come-si-scrive-un-test.md) | guida indietro nel giro di D-U-16 |
| `dbzero/anagrafiche/_emittente-del-billing-account.md` | guida indietro nel giro di D-U-16, se nasce il BB |
| [generazione-cliente](../../../guide/generazione-cliente.md), [gestione-dei-pagamenti](../../../guide/gestione-dei-pagamenti.md) | coerenti: nominano il legame e la tabella per altro |
| `database-che-resta-veloce`, `fatturazione`, `gestione-conti-bancari`, `risorse-umane-e-accessi`, `statistiche-del-planner`, `storicizzazione-tabelle` | coerenti: nominano `vendite.ddt` o il block per altro |

Nessun orfano.

### 12.8 La richiesta al team BE/FE dopo U5 (2026-11-28)

> **Da:** sessione DB (`dev/db-tid`). **A:** team BE/FE. **Quando:** all'arrivo del giro U5 (`/arrivi-db`), dopo
> l'apply di Tid.

* **Q-DB-2, fatto lato DB.** La colonna `override_attivo` della lista 86 (`config.utilities_tipi_ruolo_usage`) è
  spenta nel seed (`ui.lista_colonna` id 965, `attivo = false`), e la lista non la mostra più. Resta al BE la sua
  proiezione nel repository della matrice (§11.7): si ritira nello stesso giro. Censisci anche gli altri lettori
  di `override_attivo` in `backend/` e `frontend/` (le chiavi i18n
  `amministrazione.matrice_utilities_ruoli.usage_col_override_attivo`, la pagina
  `docs/it/backend/config/manual/api_utilities_tipi_ruolo.md`).
* **Q-DB-4, fatto lato DB.** `dbops.fn_pgtap_crea_cliente_ba` senza utility sceglie la prima che l'azienda del BA
  gestisce. Ricaduta: nessuna. I due smoke di §11.6 (`smoke-indirizzi-documento-catena.py`,
  `smoke-pratica-doc-sorgente-cross-emittente.py`) vanno rilanciati su dbdev dopo l'apply e devono tornare verdi
  senza modifiche.
* **Q-DB-3, nessun lavoro DB** (§12.3): resta la verifica di §12.5 sul form del DDT.
* Nessun contratto cambia: la regola dell'azienda di un BA nuovo ha ora una sede sola,
  `script.fn_get_ba_nuovo_emittente_sr_id`, e il comportamento è lo stesso. Il BE non la ricopia: se gli serve
  sapere a quale azienda nascerà un cliente, la legge da lì.

### 12.9 La richiesta al team BE/FE per D-BE-1 (2026-11-28)

> **Da:** sessione DB (`dev/db-tid`). **A:** team BE/FE. **Quando:** dopo il migrate delle due righe di catalogo.

* **Il codice.** `E_UTILITY_NON_GESTITA`, classe `DATO_ERRATO` (400), messaggio chiuso «L'azienda non gestisce
  questa utility.», con causa e soluzione a catalogo. Non lo solleva nessuna funzione DB: lo produce la traduzione
  del `23503` per nome del vincolo, come `E_FONDO_SOGLIE_INCOMPLETE`. Campo `utility_id`.
* **I vincoli, lato figli** (il BB `FK_UTILITY_NON_GESTITA` proposto in §11.3): `fk_emittenti_fiscali_ba_utility_gestita`
  (creazione del cliente e cambio d'azienda del BA), `fk_categorie_clienti_listini_utility_gestita`,
  `fk_listini_utility_gestita`, `fk_commesse_utility_gestita`, `fk_fatture_utility_gestita`,
  `fk_registri_fatturazione_utility_gestita`, `fk_fatturazione_lotti_utility_gestita`. Sono differite: il rifiuto
  arriva al COMMIT. Il lato del padre (la riga dell'azienda cancellata mentre è usata) resta com'è nel drawer
  (`E_ANAG_FK`, §11.1 R-3).
* **Censisci i service che scrivono queste sette tabelle**, oltre a quelli già elencati in §11.3: la mappa vale per
  ogni strada che può arrivare al vincolo, comprese le importazioni e i batch.
* **La guida `emittenti-fiscali`**: la frase del commit `4a868905e` «la loro utility oggi non si giudica», sul DDT
  senza cliente, era falsa (§12.3: `chk_ddt_ba_utility_insieme` e `chk_resi_ba_utility_insieme`) ed è corretta dalla
  sessione DB. Tolta anche la voce corrispondente da «Che cosa oggi non copre». Resta al BE la verifica di §12.5.

## 13. L'esito del team BE/FE sui seguiti di U5 (2026-11-29)

> **Da:** sessione BE/FE (`dev/backend-tid`). **A:** Tid e team DB. Lavoro non committato al 2026-11-29.

### 13.1 §12.8 — `override_attivo`: fatto

* La proiezione esce da `UtilitiesTipiRuoloRepository.list_emittenti_usage` e dalla whitelist `USAGE_ORDER_COLS`:
  `order_by=override_attivo` è ora un 400 come ogni chiave fuori whitelist. Escono anche la cella del drawer
  `UtilityTipoRuoloDrawer`, le chiavi i18n `usage_col_override_attivo` (it, en) e la colonna dalla pagina
  `api_utilities_tipi_ruolo.md`. Resta `override_id`: dice quale riga dell'azienda gestisce l'utility.
* La chiave i18n può uscire anche se la riga 965 del seed resta (spenta): il guard `scripts/check_i18n_keys.py` legge
  le intestazioni solo delle colonne accese. Il presidio seed e whitelist (`test_liste_configurabili_seed`) e quello
  sul DB vero (`test_lista_proiezione_campo_sorgente`, con `ZEROERP_TEST_DB_E2E=1`) sono verdi.
* Presidio nuovo: `test_utilities_tipi_ruolo_repository_usage.test_override_attivo_ritirato` (né proiettata né
  ordinabile).
* **Q-DB-4**: `smoke-indirizzi-documento-catena.py` e `smoke-pratica-doc-sorgente-cross-emittente.py` rilanciati su
  dbdev il 2026-11-29: tutti e due verdi, senza modifiche.

### 13.2 §12.5 — il DDT senza cliente: già coperto

L'utility non arriva alla scrittura. `utility_id` non è in `CREATE_KEYS_DDT` né in `UPDATE_KEYS_DDT`, e una chiave
fuori whitelist è un 400 (dal 2026-10-19). Il form la tiene solo come filtro degli articoli e non la manda
(`DdtDrawer.buildTestataPayload`). Il reso non ha `utility_id` fra le sue chiavi (`CREATE_KEYS_RESO`,
`UPDATE_KEYS_RESO`). Presidi esistenti: `test_ddt_service.test_crea_ddt_utility_rifiutata` e
`test_aggiorna_ddt_utility_rifiutata`. Nessun lavoro.

### 13.3 §12.9 — il censimento delle strade verso le sette FK

Censite le funzioni DB che scrivono le sette tabelle (doc auto-generata) e i loro chiamanti nel BE:

| Vincolo | Strada nel BE | Chi sceglie la coppia | Traduzione oggi |
| --- | --- | --- | --- |
| `fk_emittenti_fiscali_ba_utility_gestita` | `ClientiService.crea_cliente` → `fn_crea_cliente` (il legame lo scrive z90) | l'operatore (utility; azienda di sessione o predefinita) | `create_with_constraint_mapping`: senza voce, cade su `rifiuto_integrita` → `E_ANAG_FK` generico |
| `fk_categorie_clienti_listini_utility_gestita` | `CategorieClientiListiniService` (crea, aggiorna) | l'operatore | `_FK_CONSTRAINTS`, senza voce: ripiego |
| `fk_listini_utility_gestita` | `listini_service._translate_integrity_error` | l'operatore | mappa senza voce: ripiego |
| `fk_commesse_utility_gestita` | `commesse_service` (`_TESTATA_FK_CONSTRAINTS`); il push dai documenti (`fn_get_or_create_commessa`) | l'operatore sulla testata; nel push la coppia viene dal BA del documento | senza voce: ripiego |
| `fk_registri_fatturazione_utility_gestita` | `registri_service` (`_FK_CONSTRAINTS`) | l'operatore | senza voce: ripiego |
| `fk_fatturazione_lotti_utility_gestita` | `PipelineRunner._resolve_lotto` → `fn_get_or_create_lotto` | chi lancia il giro (utility ed emittente del lotto) | nessuna: `_errore_di_dominio_dal_database` legge solo i codici strutturati, un `IntegrityError` esce generico |
| `fk_fatture_utility_gestita` | la pipeline (`fn_get_or_create_fattura_header`) | nessuno: la coppia viene dal lotto e dalla commessa | come il lotto |

* **Il cambio d'azienda del BA non ha una strada nel BE.** L'unico `UPDATE` del legame è
  `EmittentiFiscaliRepository.imposta_predefinita`, sulla riga con `billing_account_id` e `utility_id` NULL: la FK
  composta non scatta (`MATCH SIMPLE`). La voce di §11.3 «cambio d'azienda del BA» non ha un call-site oggi.
* **Nessuna importazione né comando** scrive queste tabelle fuori dalle strade sopra (ricerca su `apps/` e
  `scripts/`, 2026-11-29).
* ⚠️ **Il trasporto, non la mappa, è il punto delicato.** Le FK sono differite: il rifiuto arriva al COMMIT. Dove il
  service scrive dentro un `transaction.atomic()` (registri, molte scritture dei listini, `_resolve_lotto`) la
  traduzione deve avvolgere il blocco, non la sola istruzione. Altrimenti il `23503` esce dal `with` fuori dalla
  mappa. Ogni strada vuole il suo test sul DB vero.

### 13.4 La forma proposta del BB (aspetta l'ok di Tid: tocca anagrafiche e vendite)

* **Sede** `apps/core/services/utility_gestita.py`, perché i consumatori stanno in due domini. Porta:
  `E_UTILITY_NON_GESTITA`; `VINCOLI_UTILITY_GESTITA`, i sette nomi; `FK_UTILITY_NON_GESTITA`, la voce
  `(codice, messaggio a catalogo, "utility_id")`, sul modello di `FK_CLIENTE_DIVERSO_DA_BA`.
* **I sette nomi si scrivono una volta.** Oggi li elenca la mappa del lato padre (`_UTILITY_FK_CONSTRAINTS` di
  `emittenti_fiscali_service`). La pipeline ne sarebbe la seconda copia, quindi per la regola del 2 il lato padre
  costruisce la sua mappa da `VINCOLI_UTILITY_GESTITA`.
* **Consumatori lato figli**: le cinque mappe dei service della tabella sopra, più `create_with_constraint_mapping`
  di `crea_cliente`. Nella pipeline (lotto e fattura) la traduzione per nome di vincolo entra accanto a
  `_errore_di_dominio_dal_database`.
* Nello stesso giro: la policy rigenerata (`genera_error_policies --check` oggi diverge dal catalogo), il ripiego in
  `USER_MESSAGE_FALLBACK`, la voce nel catalogo BB e l'indice rigenerato, un test e2e per strada.

### 13.5 Le guide

`scripts/guide_coinvolte.py` sui file toccati e sugli oggetti di §12.5 … §12.9 (2026-11-29):

| Guida o nota | Esito |
| --- | --- |
| [emittenti-fiscali](../../../guide/emittenti-fiscali.md) §«Le utilities che l'azienda gestisce» e la tabella dei rifiuti | ⚠️ **avanti rispetto al codice**: dice che «l'applicazione lo traduce in `E_UTILITY_NON_GESTITA`», e al 2026-11-29 nessun service lo fa. Diventa vera col giro di §12.9; se D-BE-1 si fermasse, la frase va corretta |
| [gestione-ddt](../../../guide/gestione-ddt.md) | coerente con §13.2: l'utility è una copia del cliente |
| [generazione-cliente](../../../guide/generazione-cliente.md), `dbzero/anagrafiche/_emittente-del-billing-account.md` | coerenti: nessun testo sulla traduzione del rifiuto |
| le altre 15 guide e 3 note restituite | coerenti: nominano gli oggetti per altro |

### 13.6 §12.9 fatto: il BB `utility_gestita` (2026-11-29, ok Tid)

* **Il BB** è [utility_gestita.py](../../../../../backend/apps/core/services/utility_gestita.py), nel catalogo BB alla
  sezione «Traduzione degli errori di integrità», con l'indice rigenerato. Porta `E_UTILITY_NON_GESTITA`,
  `VINCOLI_UTILITY_GESTITA` (i sette nomi, una sede), la voce `FK_UTILITY_NON_GESTITA` e tre forme, una per
  trasporto: `voci_utility_non_gestita` per le mappe, `utility_gestita_tradotta` per chi non ha una mappa di FK, e
  `errore_utility_non_gestita` per la pipeline. Il lato padre (`_UTILITY_FK_CONSTRAINTS`) legge i nomi da lì.
* **Le strade**: `crea_cliente`, la matrice categoria/listino, i listini (creazione e modifica), i registri e la
  pipeline, cioè lotto e fattura in `_errore_di_dominio_dal_database`, che prima davano `E_PIPELINE`.
* ⚠️ **Una correzione a §13.3/§13.4: la commessa non entra.** La testata scrive solo descrizione e responsabile, e la
  commessa nasce solo dal push, con utility e azienda del billing account del documento. Quella coppia la chiudono
  già `fk_emittenti_fiscali_ba_utility_gestita` e `E_DOC_EMITTENTE_BA_INCOERENTE`, come per DDT e resi in §12.3. Una
  voce nella mappa della testata non scatterebbe mai. La FK della commessa resta la rete, sul ripiego del push.
* **Policy rigenerata** (sul DB allineato a git: il solo codice nuovo) e **ripiego** in `USER_MESSAGE_FALLBACK`,
  senza segnaposto.
* **Pagine `manual/`**: `api_clienti`, `api_categorie_clienti_listini`, `api_listini`, `pr_run_lotto_pipeline`. La
  pagina dei registri non elenca le traduzioni delle FK: non si è aggiunta una riga sola.
* **Presidi**: `core/tests/services/test_utility_gestita` (7, unit) e `core/tests/db/test_utility_non_gestita_db`
  (5, sul DB vero, una strada per test). L'azienda si costruisce, le si toglie un'utility (senza PDP, con una
  tipologia di listino) e su quella scrive il suo operatore. Si rende immediata **solo** la FK della strada, dopo
  aver riportato tutto a differito: i builder chiudono i vincoli con `SET CONSTRAINTS ALL IMMEDIATE`, e quella
  chiusura vale fino alla fine della transazione.
* **Il rifiuto al COMMIT di un `atomic`** (registri, `_resolve_lotto`) ha il suo presidio dalla verifica del
  2026-11-29: `test_registro_al_commit` e `test_lotto_al_commit`. La transazione del test non committa, quindi si
  finge il solo `atomic` del modulo sotto esame, che all'uscita del blocco giudica la FK come farebbe il COMMIT; per
  tutto il blocco la FK resta differita. Provato il rosso: con la traduzione spostata attorno alla sola istruzione,
  dentro l'`atomic`, `test_registro` resta verde e `test_registro_al_commit` diventa rosso.
* **Il dry-run giudica le FK differite** (verifica del 2026-11-29, soluzione A, ok Tid). La prova non committa, e prima
  una FK differita violata la passava: un lotto su un'utility che l'azienda non gestisce usciva «COMPLETATO» in prova e
  `E_UTILITY_NON_GESTITA` nel giro vero. Ora, prima di annullare, la prova chiede al DB il giudizio che farebbe il
  COMMIT (`VenditePipelineRepository.giudica_differite`, `SET CONSTRAINTS ALL IMMEDIATE` in un savepoint). Vale per
  ogni vincolo differito, non solo per questi sette.
  * Dry-run di uno step: il giudizio sta prima del `set_rollback`, e il rifiuto esce dai rami di `run_pipeline`.
  * `run_lotto_until_done`: un giudizio solo, a fine catena e solo se la catena non si è già fermata; l'esito diventa
    `ERRORE`. Non fra uno step e l'altro: dopo il comando le differite restano immediate fino alla fine della
    transazione, e gli step dopo sarebbero giudicati diversamente dal giro vero.
  * Nello stesso giro: il campo nell'esito (`errore.fields`) lo decide `to_api_error`, come l'envelope. Prima si
    leggeva solo `exc.fields`, e un errore col campo nel `context` lo perdeva a video.
  * Presidi: `test_dry_run_di_uno_step` e `test_dry_run_completo` (sul DB vero), più quattro unit in
    `test_pipeline_runner` (quando parte il giudizio, cosa diventa il rifiuto, niente giudizio dopo un errore).
    Rosso provato togliendo il giudizio e rimettendo il campo di prima.
  * ⚠️ Nel dry-run di uno step un rifiuto marca il lotto in `ERRORE` come ogni altro errore della fase 2 in prova
    (il lotto della fase 1 è committato): è il comportamento di prima per gli errori della prova, non nuovo.
* Verdi il 2026-11-29: i 290 test dei moduli toccati e dei presidi su errori e policy, `genera_error_policies --check`,
  ruff, mypy (cancello del registro, nessun rilievo nuovo), `check_i18n_keys`.
* **Guide** (`guide_coinvolte.py` sui file del giro): [emittenti-fiscali](../../../guide/emittenti-fiscali.md) da
  «avanti rispetto al codice» (§13.5) torna **coerente**: l'applicazione ora traduce. Coerenti `fatturazione`,
  `generazione-cliente` e `Messaggi-di-Errore-e-Generazione-Log`.
