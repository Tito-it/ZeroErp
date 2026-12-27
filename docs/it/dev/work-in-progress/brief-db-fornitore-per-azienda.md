# Brief DB — Il fornitore: una riga per azienda

> **Destinatari:** team DB (`dev/db-tid`); poi il BE/FE, con la richiesta che nasce dal giro.
>
> **Aperto il** 2026-12-27 · **Ultima revisione:** 2026-12-27

## ⏭️ Chi riparte — aggiornato al 2026-12-27

**Riparte: la sessione DB**, con le quattro richieste raccolte nel §9.11, poi la chiusura (§7.4). Il giro DB è applicato; il giro
BE/FE è collaudato a video da Tid, verificato e committato su `dev/backend-tid` (§9, 2026-12-27).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ | Analisi critica e decisioni D-F-1 … D-F-6 (Tid, 2026-12-27) | §6 | — |
| 2 | ✅ | Il via e i numeri: `20261227-20` … `-31` (Tid, 2026-12-27) | §8 | — |
| 3 | ✅ | Il giro DB scritto, provato in ROLLBACK, con pagine e guide (2026-12-27) | §8 | — |
| 3-bis | ✅ | `/verifica-db`: due difetti corretti, due building block estratti, `20261227-32` … `-36` (2026-12-27) | §8.5 | — |
| 4 | ✅ | Apply di `20261227-20` … `-36`, pgTAP verdi, doc auto-generata rigenerata, commit (Tid, 2026-12-27) | §8.4, §8.5 | — |
| 5 | ✅ | Il giro BE/FE: i due test corretti, la richiesta del §7.3 (2026-12-27) | §9 | — |
| 5-bis | ✅ | `/verifica` del giro BE/FE: codice senza difetti, quattro pagine corrette (2026-12-27) | §9.5 | — |
| 6 | ✅ | Collaudo a video (Tid, 2026-12-27); da lì le correzioni dei §9.6, §9.7 e §9.10 | §9.3 | — |
| 6-bis | ✅ | `/verifica` sulle correzioni nate dal collaudo, e il commit (Tid, 2026-12-27) | §9.6 … §9.10 | — |
| 7 | sessione DB | Le quattro richieste: colonna e bollino della lista, azienda nel dettaglio della ricerca, fatturazione non obbligatoria sul fornitore, indirizzo del secondo cliente | §9.11 | — |
| 8 | sessione DB | La chiusura e l'archiviazione | §7.4 | 7 |

**Decisioni aperte di Tid:** nessuna. **Da committare:** niente.

> **Origine:** Tid, 2026-12-27. Questo lavoro stava in un brief unico con venditore e distributore, residuo di
> [brief-db-reseller](../work-done/2026/brief-db-reseller.md) (chiuso il 2026-12-21). Tid lo ha diviso: il fornitore
> si fa per primo e da solo, perché ha già una tabella e dei lettori, e prepara il cantiere acquisti. Venditore e
> distributore restano in [brief-db-venditore-distributore-per-azienda](brief-db-venditore-distributore-per-azienda.md).
>
> **Brief vicini verificati** (2026-12-27):
>
> * [brief-db-venditore-distributore-per-azienda](brief-db-venditore-distributore-per-azienda.md): gli altri due
>   ruoli di D-R-16. Stesso modello, oggetti diversi: non tocca `anagrafiche.fornitori`.
> * [brief-db-acquisti-allineamento-tabelle](brief-db-acquisti-allineamento-tabelle.md): i documenti d'acquisto, che
>   nominano il fornitore. Il guard «il fornitore è dell'azienda del documento» è un requisito di quel cantiere
>   (D-R-21). I documenti punteranno alla riga del fornitore (D-F-1): la Q1 di quel brief è riscritta di conseguenza
>   (2026-12-27), e il suo giro viene dopo questo.
> * [analisi-simmetria-acquisti-vendite](analisi-simmetria-acquisti-vendite.md): il documento unico del cantiere
>   acquisti. Da rileggere all'analisi nelle righe che parlano del fornitore.
> * [sviluppare-privacy-gdpr](sviluppare-privacy-gdpr.md) P-14: conta sui ruoli per azienda, che oggi sono il cliente
>   e il reseller.
> * `work-done/2026/brief-db-fornitore-privato-indirizzi` §7: il documento passivo del fornitore privato, da
>   progettare. Non cambia di chi è la riga.
>
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti` sugli oggetti del §3, 2026-12-27): sei guide e tre note, con
> l'esito nel §8.3.
> **Nomi che nessuna guida cita:** `anagrafiche.fn_check_fornitore_attivo`, `anagrafiche.fn_guard_fornitore_attivo`,
> `anagrafiche.vw_fornitori_dettaglio`. All'analisi si dice se entrano nel «Vedi anche» di `soggetti-e-ruoli-anagrafici`.

---

## 0. Il piano da percorrere

Il dettaglio è nel §7.

* [x] analisi critica (§6, 2026-12-27)
* [x] decisioni D-F-1 … D-F-6 (§6.3, Tid, 2026-12-27)

**Il giro DB** (§7.2)

* [x] il via di Tid e il range
* [x] le guide e le note lette nelle righe che parlano di fornitore e reseller, con l'esito (§8.3); i corpi riletti sul
  catalogo
* [x] pgTAP rossi
* [x] tabella: azienda, riporto, unicità, policy
* [x] codice: guard, verbo di nascita, tre viste, ricerca, i lettori del soggetto
* [x] registri: lucchetto, storico, indici
* [x] prova sullo scratch, pagine `manual/` e guide
* [x] `/verifica-db` (§8.5, 2026-12-27)
* [x] apply, pgTAP verdi, doc rigenerata (Tid, 2026-12-27)

**Il giro BE/FE** (§7.3)

* [x] la richiesta unica, scritta (§7.3, 2026-12-27)
* [x] i test Django che toccano il fornitore: i due rossi corretti, gli altri verdi (§9.2, 2026-12-27)
* [x] il giro (§9, 2026-12-27)
* [x] il collaudo a video (§9.3, Tid, 2026-12-27)

**La chiusura** (§7.4)

* [ ] colonna dell'azienda e bollino della lista; archiviazione

---

## 1. Le decisioni già prese (Tid, 2026-12-19)

* **D-R-16** — il fornitore (`FO`) è un ruolo per azienda, come il reseller.
* **D-R-27 (a)** — il fornitore è una riga per azienda: codice, condizioni di pagamento, rating, stato e qualifica
  sono di quell'azienda.
* **D-R-21** — il guard «il fornitore è dell'azienda del documento» è un requisito del cantiere acquisti, che prima
  deve dare l'azienda ai suoi documenti: **non è di questo brief**. La veste `FORNITORE_PORTALE` resta com'è (ma si
  veda Q-F4).
* **D-R-23** — quattro viste passano a `security_invoker`: `anagrafiche.vw_fornitori_dettaglio`,
  `vw_soggetti_ruoli_dettaglio`, `vw_conti_bancari_per_ruolo`, `vw_indirizzi_resolved_base`. ⚠️ Decisa quando la
  policy doveva stare su `soggetti_ruoli`: all'analisi si rilegge quali servono ancora.

⛔ **Decisioni cadute, da non riprendere:** il collegamento generico ruolo–azienda, il flag su `config.tipi_ruoli` e
la policy su `soggetti_ruoli` (D-R-10, D-R-11, D-R-12, D-R-17, D-R-18, D-R-20, D-R-24) cadono con D-R-25. L'azienda
sta sulla riga della specializzazione, e `soggetti_ruoli` resta senza row security (§7.6 del brief del reseller).

## 2. Il modello da ricopiare: il reseller

Il giro 2 del reseller (§7.6 di quel brief, `20261219-01` … `-23`) ha già i pezzi: l'azienda sulla riga e l'unicità
per ruolo e azienda; il lucchetto dell'azienda; la policy `ef_whitelist` col guard di scrittura
(`script.trgfn_guard_emittente_scope`); lo storico in modo `SR`; la nascita per l'azienda di chi crea, senza ripiego;
`vw_soggetti_ruoli_stato` con lo stato del ruolo ricavato dalle sue righe; i guard del soggetto che vedono i ruoli di
tutte le aziende.

## 3. Che cosa esiste (doc auto-generata, 2026-12-27; da rileggere sul catalogo all'analisi)

`anagrafiche.fornitori` è una riga per ruolo, **senza azienda e senza row security**. Oltre all'audit porta codice,
stato, valuta, modalità e termine di pagamento, ritenuta d'acconto, regime fiscale, rating, scadenza della qualifica.

| Oggetto | Che cosa fa con `fornitori` |
| --- | --- |
| `uq_fornitori_soggetto_ruolo_id` | un ruolo ha una sola riga di fornitore |
| `uq_fornitori_codice`, `trgfn_fornitori_gen_codice` | il codice è unico in assoluto, e nasce da un generatore |
| `anagrafiche.fn_crea_fornitore` | il verbo che crea |
| `trgfn_fornitori_guard_ruolo_fornitore`, `trgfn_fornitori_guard_normalize` | i guard della riga |
| `anagrafiche.fn_check_fornitore_attivo`, `fn_guard_fornitore_attivo` | «il fornitore è acceso», chiesto da chi lo nomina |
| `anagrafiche.vw_fornitori_dettaglio` | la lettura di dettaglio |
| `anagrafiche.vw_soggetti_ruoli_stato` | lo stato del ruolo ricavato dalla specializzazione |
| `anagrafiche.vw_accessi_altri` | gli accessi della veste `FORNITORE_PORTALE` |
| `script.fn_get_search_detail` | la ricerca |

Chi nomina il fornitore dai documenti: `acquisti.ordini.soggetto_ruolo_id` e `acquisti.ddt.mittente_soggetto_ruolo_id`,
che puntano al **ruolo**, non alla riga; in più il conto del ruolo.

**I guard del soggetto** censiti nel §7.5 del brief del reseller (buco 5) si rileggono: `fornitori`, una volta sotto
policy, è letta anche da loro.

## 4. Le garanzie che cambiano

Da censire all'analisi, sui lettori DB e, in sola lettura, su quelli applicativi.

| Garanzia di oggi | Che cosa cambia | Chi ci conta (da censire) |
| --- | --- | --- |
| «un ruolo fornitore ha una sola riga» | ne ha una per azienda | ogni lettura che parte dal ruolo e si aspetta una riga: le viste del §3, la ricerca, i documenti d'acquisto, il conto del ruolo |
| «il codice del fornitore è unico» | dipende da Q-F3 | il generatore, la ricerca per codice, le liste |
| «`fornitori` la legge chiunque abbia il privilegio» | la riga si legge per azienda | funzioni e viste non `SECURITY DEFINER`, i guard del soggetto, la veste del portale |

## 5. Le domande per l'analisi

* **Q-F1** — I documenti d'acquisto puntano al ruolo o alla riga del fornitore, come il billing account col reseller
  (`reseller_id`)? Si decide insieme al cantiere acquisti: fatta dopo, è un secondo passaggio sulle stesse colonne.
* **Q-F2** — I fornitori già nati: a quale azienda vanno? Serve una regola prima del `NOT NULL` e della policy.
* **Q-F3** — Il codice: unico in assoluto o unico per azienda? D-R-27 dice che il codice è dell'azienda; va detto che
  cosa fa il generatore.
* **Q-F4** — La veste `FORNITORE_PORTALE` «resta com'è» (D-R-21), ma legge `fornitori` da `vw_accessi_altri`. Un
  soggetto fornitore di due aziende ha due righe: quale vede chi entra dal portale, o le vede tutte?

⚠️ Le quattro domande sono riprese e **decise** nel §6.3.

## 6. L'analisi critica (sessione DB, 2026-12-27)

Letta la doc auto-generata di `anagrafiche.fornitori` e dei suoi lettori, il giro 2 del reseller (§7.3 … §7.7 di quel
brief), la guida `soggetti-e-ruoli-anagrafici` nelle righe del fornitore e del reseller, e il brief degli acquisti. La doc
auto-generata non è stata confrontata col catalogo: si fa all'inizio del giro DB (§7.2).

### 6.1 Che cosa regge

* **Il modello si ricopia davvero.** `fn_crea_fornitore` passa già dal building block
  `anagrafiche.fn_crea_specializzazione_ruolo`, come `fn_crea_reseller`: l'azienda di chi crea entra da `p_fissi`, senza
  cambio di firma. Lucchetto, policy `ef_whitelist`, guard di scrittura e storico in modo `SR` hanno la forma del reseller.
* **Il buco 5 del reseller è in gran parte chiuso.** `soggetti_ruoli` resta senza row security, e
  `trgfn_soggetti_guard_ruoli_accesi` è già `DEFINER`. Dei guard del soggetto resta da rileggere solo chi legge
  `fornitori` direttamente.
* **Nessuna FK punta oggi a `fornitori`** (né all'id né al ruolo): togliere `uq_fornitori_soggetto_ruolo_id` non rompe
  niente di esistente.

### 6.2 Che cosa il brief non diceva

1. **Si scontra con la Q1 del brief degli acquisti.** Lì la proposta (a) è una FK di `acquisti.ordini.soggetto_ruolo_id`
   e `acquisti.ddt.mittente_soggetto_ruolo_id` verso `anagrafiche.fornitori(soggetto_ruolo_id)`. Quella FK vuole l'unicità
   che questo brief toglie. È la storia di D-R-3 e D-R-25 del reseller: la FK sul ruolo è caduta, e billing account e
   fattura puntano alla riga (`reseller_id`). Q-F1 non è «da decidere insieme»: va decisa qui, e la Q1 degli acquisti si
   riscrive di conseguenza. ✅ Decisa (D-F-1) e riscritta il 2026-12-27.
2. **`vw_accessi_altri` conta su una riga sola.** Legge `fornitori` con una sottoquery che dà un `fornitore_id` («è
   unico», dice il suo commento). La sottoquery è scalare (letto sul corpo della doc auto-generata, 2026-12-27:
   `SELECT fo.id FROM anagrafiche.fornitori fo WHERE fo.soggetto_ruolo_id = …`): con due righe per lo stesso ruolo la
   lista «Altri accessi» va in errore. Classe B: la vista si riscrive nello stesso giro che toglie l'unicità.
3. **La veste `FORNITORE_PORTALE` non è una copia del reseller.** Per il reseller D-R-22 dice «nessun'altra veste»; per
   il fornitore diceva «vede il proprio ruolo». Con la sola policy `ef_whitelist` chi entra dal portale non vede più la
   propria riga. Serve una seconda policy per la veste, e la veste non ha un'azienda (il `CHECK` di `identita_digitali`
   la dà solo a `CLIENTE`). L'invito al portale parte da `fornitore_id`, cioè dalla riga di un'azienda.
4. **Le colonne fiscali non sono nell'elenco di D-R-27.** La decisione nomina codice, condizioni di pagamento, rating,
   stato e qualifica. Restano fuori `ritenuta_acconto`, `ritenuta_aliquota`, `regime_fiscale_rf`, `valuta_id`, `note`. Con
   una riga per azienda due aziende possono scrivere due regimi fiscali per lo stesso soggetto. Sul soggetto oggi quelle
   colonne non ci sono (`soggetti`, `dati_societari`).
5. **Il ritiro.** `resellers` ha `obsoleto_dal`, `fornitori` no: ha lo stato che blocca gli ordini. In
   `vw_soggetti_ruoli_stato` il ramo `FO` legge una riga per ruolo e va riscritto come quello del reseller (acceso se una
   riga lo è).
6. **D-R-23 si riduce a una vista.** Con la policy sulla sola `fornitori`, delle quattro viste legge `fornitori` solo
   `vw_fornitori_dettaglio`. Le altre tre leggono `soggetti_ruoli`, che resta senza policy: non servono più.
7. **I due controlli «fornitore acceso» non li chiama nessuno** lato DB (`fn_check_fornitore_attivo`,
   `fn_guard_fornitore_attivo`): sono pronti per gli acquisti. Sono `INVOKER`: sotto policy, per il fornitore di un'altra
   azienda dicono «non trovato». Si rileggono e si aggiorna il `COMMENT`, niente di più.

### 6.3 Le decisioni D-F-1 … D-F-6 (Tid, 2026-12-27)

Tid ha confermato le sei proposte così come sono scritte.

| # | Domanda | Decisione |
| --- | --- | --- |
| D-F-1 (Q-F1) | I documenti d'acquisto puntano al ruolo o alla riga? | **Alla riga** (`fornitore_id` → `fornitori(id)`), come il reseller. Qui non si toccano le tabelle degli acquisti: la Q1 del loro brief è riscritta (2026-12-27), e le costruirà così |
| D-F-2 (Q-F2) | I fornitori già nati: a quale azienda? | **L'azienda predefinita dell'installazione**, come il riporto del reseller senza billing account (Tid, 2026-12-19). I documenti d'acquisto non hanno un'azienda da cui ricavarla |
| D-F-3 (Q-F3) | Il codice: unico in assoluto o per azienda? | **Unico in assoluto, uno per riga**, come `uq_resellers_codice`: il generatore (`config.sistema_codici`, riga `fornitori`) non cambia |
| D-F-4 (Q-F4) | Che cosa vede chi entra dal portale? | **Tutte le righe del proprio ruolo**, con una policy sua. La veste resta senza azienda (D-R-21); `vw_accessi_altri` mostra un elenco di righe e non una sola |
| D-F-5 (Q-F5) | Ritenuta, regime fiscale, valuta: per azienda o del soggetto? | **Restano sulla riga in questo giro**, dichiarandolo. Dove stanno i dati fiscali del fornitore è del documento passivo (`brief-db-fornitore-privato-indirizzi` §7) |
| D-F-6 (Q-F6) | Il fornitore prende `obsoleto_dal` come il reseller? | **No**: «non si ordina più» lo dice già lo stato. Si decide col comportamento degli acquisti |

### 6.4 Guide e richiesta al BE

* `soggetti-e-ruoli-anagrafici`: **guida indietro** dopo il giro. La tabella delle specializzazioni dà al fornitore «una»
  riga, e il paragrafo «Il reseller è di un'azienda» vale anche per lui. Si aggiorna nello stesso giro.
* Le altre cinque guide e le tre note: non lette. L'esito si scrive all'inizio del giro DB (§7.2).
* **Richiesta al BE/FE** (da scrivere col giro): la lista dei fornitori con la colonna dell'azienda e il bollino
  «multi-emittente», come quella dei reseller; l'invito al portale; «censisci i lettori di `anagrafiche.fornitori` che
  contano su una riga per ruolo o di vederle tutte».

## 7. Il piano di sviluppo: prima il DB, poi il BE/FE (Tid, 2026-12-27)

### 7.1 Il criterio

Non c'è produzione: nessuno lavora mentre il DB è avanti e l'applicazione è indietro. Quindi il lato DB si fa **tutto in un
giro**, con un apply solo, e il BE/FE riceve **una richiesta sola**, scritta sulla forma finale.

Che cosa **non** si taglia: il pgTAP rosso prima del codice, la prova sullo scratch, il censimento dei lettori,
`/verifica-db` prima del commit.

**Il perimetro è il solo fornitore** (Tid, 2026-12-27). I documenti d'acquisto e le azioni dei documenti stanno nel
[brief degli acquisti](brief-db-acquisti-allineamento-tabelle.md): questo giro non tocca nessun documento, né di acquisto
né di vendita.

### 7.2 Il giro DB

Si comincia dalle cinque guide e dalle tre note non ancora lette, e dai corpi riletti sul catalogo. Poi, nell'ordine:

| Passo | Che cosa | Attenzione |
| --- | --- | --- |
| A1 | pgTAP rosso: due righe dello stesso soggetto per A e per B, con due codici; la seconda per la stessa azienda rifiutata; il fornitore di B invisibile all'operatore di A; la veste del portale che vede tutte e sole le sue righe; «Altri accessi» con due righe; il soggetto che non si spegne col fornitore acceso di un'altra azienda; la nascita senza azienda di lavoro rifiutata | i casi si costruiscono, non si leggono dai dati |
| A2 | `emittente_soggetto_ruolo_id`: colonna, riporto sull'azienda predefinita (D-F-2), `NOT NULL`, FK | con fornitori presenti e nessuna azienda predefinita la migrazione si ferma e lo dice |
| A3 | l'unicità passa a ruolo e azienda | dopo A5: finché c'è una riga sola la sottoquery di `vw_accessi_altri` regge. Se vanno nello stesso apply l'ordine conta solo per la prova |
| A4 | policy `ef_whitelist`, policy della veste `FORNITORE_PORTALE` (D-F-4), guard di scrittura e del ritiro dell'azienda | la policy del portale si legge accanto a quelle di `acquisti.ordini` e `acquisti.ddt`, che usano già il perimetro della veste |
| A5 | viste: `vw_fornitori_dettaglio` (`security_invoker` e l'azienda), `vw_soggetti_ruoli_stato` (il ramo `FO` raggruppa, come il reseller), `vw_accessi_altri` (`fornitore_ids`, un elenco come `cliente_ids`, al posto di `fornitore_id`) | |
| A6 | `fn_crea_fornitore`: l'azienda è quella di lavoro di chi crea, senza ripiego | stessa firma |
| A7 | da rileggere, e adeguare se serve: `script.fn_get_search_detail`, `script.fn_get_entita_ruolo_detail`, `fn_check_cambio_natura_soggetto` e gli altri guard del soggetto; i `COMMENT` dei due controlli «fornitore acceso» | un guard del soggetto deve vedere i fornitori di tutte le aziende |
| A8 | registri: `dbops/automation_lock_columns` (l'azienda non cambia), `dbops/storico_scope_policy` (da `NESSUNO` a `SR`), `dbops/fk_index_policy`; poi la rete di `90_end` | |
| A9 | pagine `manual/`, guida `soggetti-e-ruoli-anagrafici`, la richiesta al BE/FE (§7.3) | |

Il reseller ha usato 23 numeri, ma con billing account e fattura: qui non ci sono. Il range da chiedere è **una ventina**.

### 7.3 Il giro BE/FE

⚠️ Fatto il 2026-12-27: l'esito è nel §9.

Che cosa resta indietro fra l'apply e questo giro (letto il 2026-12-27):

| Punto | Che cosa succede nel frattempo |
| --- | --- |
| lista e dettaglio dei fornitori | funzionano: la policy mostra solo l'azienda dell'operatore. Manca la colonna dell'azienda |
| la scheda da «Altri accessi» (`useSchedaVeste.js`) | legge `fornitore_id`, che non c'è più: apre la lista generica invece del fornitore |
| nascita di un fornitore | chi non ha un'azienda di lavoro è rifiutato con `E_EMITTENTE_NON_RISOLTO` |
| un secondo fornitore per la stessa azienda | rifiutato, ma con la frase generica: il BE traduce il vincolo col nome di prima |
| test Django che creano fornitori | ⚠️ due rossi certi (sotto); la CI li lancia sulla PR verso `Tito-dev` |

⚠️ **Prima della PR, due test scrivono in `anagrafiche.fornitori` senza l'azienda**, che ora è obbligatoria: prendono un
`NOT NULL`. È l'unico pezzo di BE che si anticipa.

* `backend/apps/core/tests/db/test_search_detail_non_trovato_db.py:127`
* `backend/apps/core/tests/db/test_ricerca_full_db.py:340`

Gli altri test che creano fornitori passano dalla madre (`test_clienti_fornitori_scrittura_db`, `test_regime_fiscale_spento_db`) e
reggono se il loro operatore ha un'azienda: si lanciano adesso, sul DB applicato, insieme a `test_accessi_db` e
`test_provisioning_sviluppo_db`.

La richiesta:

* `backend/apps/anagrafiche/services/specializzazioni_service.py:88`: il vincolo si chiama `uq_fornitori_ruolo_emittente`, con
  una frase come quella del reseller («è già un fornitore dell'azienda su cui lavori»); con lui
  `test_fornitori_service.py:176` e `test_validators_constraint_mapping.py:92`;
* `frontend/src/amministrazione/composables/useSchedaVeste.js:34` (e il suo spec): `veste.fornitore_ids`, un elenco come
  `cliente_ids`, al posto di `fornitore_id`;
* il drawer del fornitore: chi non ha un'azienda di lavoro non lo crea (`E_EMITTENTE_NON_RISOLTO`), come per il reseller;
* la colonna dell'azienda nella lista e nel dettaglio, come quella dei reseller: `vw_fornitori_dettaglio` ha già
  `emittente_soggetto_ruolo_id` ed `emittente_ragione_sociale`; `get_fornitore` legge la tabella e non la vista;
* l'invito al portale (`portale_repository.py`), che parte dalla riga di un'azienda: la veste è una sola per ruolo;
* «censisci i lettori di `anagrafiche.fornitori` che contano su una riga per ruolo o di vederle tutte».

### 7.4 La chiusura

* La colonna «Azienda» in `ui/lista_colonna` e il bollino «multi-emittente» in `ui/lista_definizione`: solo dopo il BE,
  perché prima la lista mostrerebbe una colonna vuota.
* La suite intera, una volta, e l'archiviazione.

### 7.5 Che cosa resta fuori

* **I documenti d'acquisto**: tutto nel loro brief. L'unico legame è D-F-1: quando quel brief farà le sue tabelle,
  ordine e DDT punteranno a `fornitori(id)`, quindi viene dopo questo.
* **Venditore e distributore**: il loro brief aspetta l'analisi dell'agente.
* **I listini dei fornitori** ([listini-fornitori](listini-fornitori.md)): non costruiti. ⚠️ Lì `fornitore_id` punta già a
  `fornitori(id)`: con questo brief vuol dire «il fornitore di quell'azienda», quindi legami con gli articoli e listini
  diventano per azienda. Va detto quando si apre quel lavoro.

## 8. Il giro DB (2026-12-27)

### 8.1 I changeSet

| Numero | Che cosa |
| --- | --- |
| `-20` | la colonna dell'azienda, col riporto sulla predefinita, `NOT NULL` e FK |
| `-21` | `uq_fornitori_ruolo_emittente` al posto di `uq_fornitori_soggetto_ruolo_id` |
| `-22` | row level security: l'operatore legge e scrive i suoi, il fornitore dal portale legge i suoi |
| `-23` | i guard del perimetro e dell'azienda ritirata |
| `-24` | `fn_crea_fornitore` per l'azienda di chi crea |
| `-25` | `vw_fornitori_dettaglio`: `security_invoker` e l'azienda in coda |
| `-26` | `vw_soggetti_ruoli_stato`: una riga per ruolo anche con più fornitori |
| `-27` | `vw_accessi_altri`: `fornitore_ids` |
| `-28` | il guard che spegne il soggetto: il fornitore di un'altra azienda lo ferma senza nominarsi |
| `-29` | i `COMMENT` dei due controlli «fornitore usabile» |
| `-30`, `-31` | in `90_end`: il lucchetto dell'azienda e la coppia ATTIVO, montati subito |

Tre registri: `automation_lock_columns` (una riga in più), `storico_scope_policy` (riga 14, da `NESSUNO` a `SR`),
`fk_index_policy` (una riga in più, senza indice). I numeri `-32` … `-36` sono della verifica (§8.5).

### 8.2 Che cosa ha trovato il giro

* **Il guard dello spegnimento andava cambiato, e il piano non lo diceva.** Vedeva già i fornitori di tutte le aziende, ma
  scriveva «Fornitore» nella frase anche a chi non lo vede: rivelava il rapporto con un'altra azienda. È il `-28`.
* **Contatti, indirizzi e conti restano del ruolo**, quindi comuni: chi li corregge li corregge per tutte le aziende che
  comprano da quel soggetto. Non è una scelta di questo giro: gli «altri ruoli si vedono da ogni emittente» (guida
  `soggetti-e-ruoli-anagrafici`), e vale già per il reseller.
* **Spegnere un termine di pagamento, uno stato o un regime** usato dal fornitore di un'altra azienda resta rifiutato: il
  blocco generato cerca le figlie fuori dalla row level security. Niente da cambiare.

### 8.3 Le guide e le note

| Documento | Esito |
| --- | --- |
| `soggetti-e-ruoli-anagrafici` | **guida indietro**, aggiornata |
| `architettura-multi-face-auth` | **guida indietro**, aggiornata: la policy del fornitore, il paragrafo sul reseller vale anche per lui |
| `uso-di-obsoleto` | **guida indietro**, aggiornata: l'azienda ritirata non prende un fornitore |
| `risorse-umane-e-accessi`, `automazione-db`, `sorgente-polimorfa`, `storicizzazione-tabelle` | **coerenti** nelle righe che parlano del fornitore |
| nota `_soggetto-acceso` | **nota indietro**, aggiornata |
| note `_guard-di-ruolo`, `acquisti/_dominio-acquisti` | **coerenti** |

### 8.4 Le prove (scratch, transazione annullata) e che cosa resta

* `test-fornitore-per-azienda-v1`, nuovo: 21 su 21 con l'estratto; senza, si interrompe. Dopo la verifica i casi sono 25 (§8.5).
* 111 pgTAP vicini, corsi senza e con l'estratto. Due rossi nuovi, conseguenze attese, coi test adeguati e riprovati verdi:
  `test-emittente-ritirato-v1` (l'elenco delle radici) e `test-indirizzi-obbligatori-ripiego-e-cancellazione-v1` (creava un
  fornitore da SUPER_ADMIN senza azienda). Adeguati anche `test-fn-crea-fornitore-v1` e
  `test-accessi-altri-costo-sulla-pagina-v1`.
* Il riporto con un fornitore già presente: va sulla predefinita; senza predefinita la migrazione si ferma e lo dice.
* Andata e ritorno: tutto torna com'era, tranne il lucchetto di codice e soggetto, che rimonta il runner, e i privilegi di
  `vw_fornitori_dettaglio`, che rimette il giro dei grant.
* **Limiti:** la prova gira da proprietario, coi CSV e i giri di `90_end` simulati. Il caricamento vero dei CSV, i pgTAP come
  applicazione e i test Django si vedono solo dopo l'apply.

### 8.5 La verifica (`/verifica-db`, 2026-12-27)

| Numero | Che cosa | Perché |
| --- | --- | --- |
| `-32` | `trgfn_conti_legami_guard_ruolo_acceso` diventa `SECURITY DEFINER` | leggeva lo stato del ruolo sotto la row level security: a chi lega un conto il ruolo acceso solo presso un'altra azienda risultava spento (`E_CONTO_LEGAME_RUOLO_SPENTO`, falso). Per il reseller valeva dal 2026-12-19 |
| `-33` | `script.fn_guard_azienda_di_lavoro`, building block | `fn_crea_fornitore` ne portava una seconda copia (Tid, 2026-12-27) |
| `-34` | `anagrafiche.fn_ruolo_per_azienda_visibile_a_chi_agisce`, building block | il guard dello spegnimento aveva due rami gemelli, reseller e fornitore (Tid, 2026-12-27) |
| `-35` | `fn_crea_reseller` chiama il `-33` | la copia si ritira nello stesso giro; `-24` e `-28`, non applicati, sono riscritti sui due building block |
| `-36` | `fn_provisiona_dati_di_sviluppo`: il fornitore di prova nasce per DEVA, per conto di `dev.smoke` | lo creava senza un utente in sessione: in un'installazione nuova il comando si fermava su `E_EMITTENTE_NON_RISOLTO` |

* **Non estratti:** `pagamenti.fn_get_emittente_distinta` e `script.fn_get_ba_nuovo_emittente_sr_id` leggono anche loro
  l'azienda di lavoro, ma senza rifiutare: hanno un ripiego o un errore proprio.
* **Prove:** 326 pgTAP vicini, corsi senza e con l'estratto (`-20` … `-35`); poi, col `-36`, i cinque test degli oggetti
  che cambia o che gli stanno accanto. L'estratto è girato, annullato, anche sui dati di dbdev.
* **Rossi attesi fra l'apply e il `ci_apply`:** `test-definer-senza-public-v1` (1) e `test-trigger-definer-non-montabili-v1`
  (2, 3). La funzione trigger del `-32` nasce aperta, e la chiude il giro dei grant.
* **Non provato:** il legame del conto come applicazione. Il ruolo dello scratch non può diventare `zeroerp_app`: il rifiuto
  falso è riprodotto col `FORCE`, la correzione è presidiata dalla forma del guard (caso 22).
* **Guide verificate in più:** `gestione-conti-bancari`, **guida indietro**, aggiornata.
* **Per il BE/FE:** nessuna richiesta nuova. `test_provisioning_sviluppo_db` si lancia dopo l'apply insieme agli altri del §7.3.

## 9. Il giro BE/FE (2026-12-27)

### 9.1 Che cosa è cambiato

| Punto | Esito |
| --- | --- |
| il vincolo tradotto | `uq_fornitori_ruolo_emittente` in `SPEC_FORNITORE`: «Questo soggetto e' gia' un fornitore dell'azienda su cui lavori.» |
| lista, export e dettaglio | portano `emittente_ragione_sociale`; la lista la sa ordinare. La colonna si vede quando il catalogo la dichiara (§7.4) |
| il drawer del fornitore | mostra l'azienda; in creazione, senza un'azienda di lavoro, «Salva» è spento |
| la scheda da «Altri accessi» | legge `fornitore_ids`: con una riga apre il fornitore, con più d'una il soggetto, come per i clienti |
| l'invito al portale | nessun cambio di codice: parte dalla riga e arriva al ruolo. Commento e pagina API dicono che la veste è una sola per ruolo |

**Building block** (regola del 2, ok Tid 2026-12-27): `NascitaAziendaCampo` e l'opzione `perAzienda` di `useNascitaRuolo`. Li
usano `FornitoreDrawer` e `SpecializzazioneDrawer`, da cui la logica è uscita.

**Il censimento dei lettori** di `anagrafiche.fornitori`:

| Lettore | Dipende da «una riga per ruolo» o «le vede tutte»? |
| --- | --- |
| `FornitoriRepository` (lista, export, dettaglio, modifica) | no: legge per id di riga o dalla vista, sotto la row level security. La riga di un'altra azienda è un 404 |
| `PortaleRepository.get_fornitore_info` | no: parte dall'id di una riga e usa il ruolo |
| `accessi_repository` (`vw_accessi_altri`) | no: passa la riga della vista; il lettore è `useSchedaVeste`, adeguato |
| ricerca universale (`SearchDrawer`) | no: ogni riga di dettaglio porta il suo `fornitore_id`. Resta il §9.4 |

⚠️ Al censimento mancava un lettore, trovato da Tid al collaudo: vedi §9.6.

### 9.2 Le prove

* I due rossi previsti riprodotti e corretti: `test_search_detail_non_trovato_db`, `test_ricerca_full_db`.
* Verdi sul DB applicato: `test_clienti_fornitori_scrittura_db`, `test_regime_fiscale_spento_db`, `test_accessi_db`,
  `test_provisioning_sviluppo_db`, `test_creazioni_dalle_madri_db`, `test_indirizzi_obbligatori_db`,
  `test_spegnimento_soggetto_db`, `test_email_suggerita_db`, `test_token_veste_db`, `test_login_credenziale_db`.
* Nuovo: `test_fornitore_una_riga_per_azienda`, due operatori di due aziende sullo stesso soggetto.
* Verdi i test dei service di `anagrafiche` e `portale`, i presidi delle liste e della ricerca, e i test vitest di
  `anagrafiche` e dei composable di `amministrazione`. La suite intera si lancia alla chiusura.

### 9.3 Il collaudo a video

✅ Fatto da Tid il 2026-12-27. I difetti trovati sono corretti: §9.6 e §9.7.

1. Con un operatore: un fornitore nuovo mostra l'azienda di lavoro, e riaperto mostra la stessa.
2. Lo stesso soggetto una seconda volta: il messaggio nomina l'azienda.
3. Con un'altra azienda: lo stesso soggetto diventa fornitore, e ognuna vede il suo.
4. Da «Altri accessi»: la veste di un fornitore con una riga apre la sua scheda, con due apre il soggetto.

### 9.4 Per la sessione DB, con la chiusura

* **La colonna «Azienda»** della lista 3: `campo_sorgente` `emittente_ragione_sociale`, **ordinabile** (il backend la ordina già
  e il presidio vuole i due versi allineati), chiave `anagrafiche.fornitori.col_emittente_fiscale`, già nei due file di lingua.
* **L'azienda nel dettaglio della ricerca universale**: il ramo `FO` di `script.fn_get_search_detail` non la rende. Chi vede più
  aziende trova due righe dello stesso soggetto distinte dal solo codice. Serve `emittente_ragione_sociale` nelle righe; la
  colonna a video la aggiunge poi il FE.

### 9.5 La verifica (`/verifica`, 2026-12-27)

* **Codice:** nessun difetto nel perimetro. Rimesso il nome del vincolo di prima, `test_fornitore_una_riga_per_azienda` e
  `test_crea_fornitore_duplicato` diventano rossi.
* **Pagine indietro, corrette:** `api_search_universale` (diceva che `fornitori` non porta un'azienda e non si filtra),
  `api_invito_portale_shop` (il 404 vale anche per il fornitore di un'altra azienda), i due indici di `anagrafiche`
  (ancora «relazione 1:1»), rigenerati.
* **Guide verificate** nelle sezioni sul fornitore: `soggetti-e-ruoli-anagrafici`, `architettura-multi-face-auth`,
  `architettura-permessi-e-autorizzazioni`, `uso-di-obsoleto`, `gestione-conti-bancari`, `risorse-umane-e-accessi`;
  note `_soggetto-acceso` e `_veste-esterna`. Tutte **coerenti**.

### 9.6 Trovato al collaudo: «già registrato» per il fornitore di un'altra azienda (Tid, 2026-12-27)

La ricerca del soggetto, nella nascita di un ruolo, avvisava «Gia' registrato come Fornitore» anche se il soggetto lo era
solo per un'altra azienda. Non bloccava, ma era falso. Leggeva il **ruolo**, comune alle aziende, e non la riga: il censimento
aveva cercato i lettori di `fornitori`, e questo non la nomina. Lo stesso difetto c'era per il reseller dal 2026-12-19.

* **Corretto** (ok Tid 2026-12-27) per fornitore e reseller, nella lista, nella scheda e nell'export dei soggetti: l'etichetta del
  ruolo si mostra solo a chi vede una sua riga, come già per il cliente. L'avviso legge le stesse etichette. Senza, l'operatore
  di un'azienda veniva a sapere da chi compra un'altra. La guida `soggetti-e-ruoli-anagrafici` è aggiornata.
* **Non cambiato:** le ricerche in cui il ruolo si sceglie (la pratica, il destinatario del DDT) lo vedono da ogni azienda.

### 9.7 Trovato al collaudo: gli indirizzi di un ruolo che c'è già (2026-12-27)

Contatti, indirizzi e conti sono del ruolo, comuni alle aziende (§8.2): confermato da Tid al collaudo. In creazione però il
drawer chiedeva l'indirizzo anche a chi il ruolo ce l'ha già, e `anagrafiche.fn_crea_indirizzi_ruolo` salta i tipi presenti:
l'indirizzo scritto si perdeva senza un avviso (provato sul DB, in transazione annullata).

* **Corretto** (ok Tid 2026-12-27) per fornitore e reseller: se il ruolo c'è, il drawer mostra il motivo al posto del form e
  non manda indirizzi. Il contatto si può ancora aggiungere.
* Che il ruolo c'è lo dice il lookup dei tipi d'indirizzo (`ruolo_gia_presente`), letto alla scelta del soggetto.
* Il cliente ha lo stesso difetto: §9.9.

### 9.8 Per la sessione DB: la fatturazione obbligatoria sul fornitore (Tid, 2026-12-27)

**Richiesta di Tid:** sul ruolo `FO` l'indirizzo di fatturazione non deve essere obbligatorio, basta la sede legale: al
fornitore non si emette fattura.

* **Oggi:** riga 2 di `config.tipi_ruolo_tipi_indirizzo` (`FO` × `FATT`), obbligatoria con ripiego `SEDELEG`. La sola sede legale
  già soddisfa il requisito, ma il form segna obbligatoria la fatturazione. Il privato non ammette la sede legale, e per lui la
  fatturazione è l'unica strada.
* **Decisione che si rivede:** la proposta (C) di
  [brief-db-fornitore-privato-indirizzi](../work-done/2026/brief-db-fornitore-privato-indirizzi.md) §8.3-bis (Tid, 2026-11-16),
  nella parte «`FATT` resta obbligatorio come per il cliente».
* ✅ **Decisa** (Tid, 2026-12-27): riga 2 non obbligatoria, e nessun altro tipo obbligatorio al suo posto. La sede legale (o il domicilio fiscale
  del privato) è già obbligatoria **sul soggetto**, e chi cerca un indirizzo ripiega dal ruolo al soggetto. Rendere obbligatoria
  la sede legale sul ruolo la farebbe scrivere due volte.
* **Da censire** nel giro: chi conta su un indirizzo di fatturazione sul ruolo `FO`, i pgTAP e i test Django che lo pretendono, le
  guide (`gestione-degli-indirizzi`, `manual/fn_crea_fornitore.md`). Si cambia il CSV di `80_data`.

### 9.9 L'indirizzo perso sul secondo cliente (verifica chiesta da Tid, 2026-12-27)

**Il difetto c'è**, provato sul DB in transazione annullata: lo stesso soggetto, due clienti su due utility, ognuno col suo
indirizzo di fatturazione. Il secondo si crea senza errori e il suo indirizzo non c'è: resta quello del primo.

* **Il danno (classe A):** la fattura della seconda fornitura va all'indirizzo della prima, e nessuno lo dice.
* **La causa:** `anagrafiche.fn_crea_cliente` scrive gli indirizzi sul **ruolo**, e `fn_crea_indirizzi_ruolo` salta i tipi che il
  ruolo ha già. Il modello un posto ce l'ha: l'indirizzo della **fornitura** (`istanza_utility_id`), che per la fattura vince su
  quello del ruolo (guida `gestione-degli-indirizzi`).
* **Perché non si corregge come il fornitore:** lì l'indirizzo è comune, qui può essere davvero diverso per fornitura. Nascondere
  il form toglierebbe la perdita ma anche la possibilità.
* ✅ **Decisa** (Tid, 2026-12-27): nella madre del DB, un indirizzo di un tipo che il ruolo ha già si scrive **sulla fornitura che
  nasce**, se è diverso da quello del ruolo; se è uguale non si scrive. Il FE non cambia, salvo dirlo a video.
* **Da censire** nel giro DB: gli altri chiamanti di `fn_crea_indirizzi_ruolo` e di `fn_crea_cliente` (iscrizione, pratiche).

### 9.10 La valuta proposta (Tid, 2026-12-27)

Il drawer di un fornitore nuovo propone la valuta dell'azienda di chi lavora, come i documenti di vendita: `GET
/anagrafiche/fornitori/form-defaults/` sul building block `resolve_valuta_default`. Si può cambiare o togliere.

### 9.11 Riepilogo per la sessione DB

| # | Che cosa | Dove |
| --- | --- | --- |
| 1 | La colonna «Azienda» (ordinabile) e il bollino «multi-emittente» della lista dei fornitori. Il BE è pronto | §7.4, §9.4 |
| 2 | L'azienda nelle righe `FO` di `script.fn_get_search_detail`; poi il FE aggiunge la colonna | §9.4 |
| 3 | `FO` × `FATT` non obbligatorio, nel CSV di `80_data` | §9.8 |
| 4 | `fn_crea_cliente`: l'indirizzo di un tipo che il ruolo ha già, se diverso, va sulla fornitura che nasce | §9.9 |

Il punto 4 riguarda il cliente e non il fornitore: se nel giro si allarga, Tid decide se farne un brief a parte.

### 9.12 Il reseller si comporta come il fornitore (Tid, 2026-12-27)

**Confermato: stessa regola e stesso codice.** Una riga per azienda, col suo codice; contatti, indirizzi e conti del ruolo, comuni
a tutte le aziende. Valgono anche per lui l'avviso «già registrato» e l'etichetta solo a chi vede la riga (§9.6), e il drawer che
non chiede gli indirizzi se il ruolo c'è già (§9.7). Nessuna richiesta in più.

Restano due differenze volute: il reseller si ritira con una data, e non ha valuta né condizioni di pagamento. Gli indirizzi
obbligatori di ciascun ruolo sono configurazione (`config.tipi_ruolo_tipi_indirizzo`).
