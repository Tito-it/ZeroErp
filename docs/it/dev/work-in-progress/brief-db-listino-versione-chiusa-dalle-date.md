# Brief DB — La versione di listino: chiusa dalle date, non da uno stato scritto

## ⏭️ Chi riparte — aggiornato al 2026-12-13

**Riparte: Tid, con le decisioni D-1 … D-5 (§6); poi la sessione DB col giro 1 (§7).** Il modello è deciso
(§1): la versione di listino tiene la sola distinzione fra **bozza** e **attivata**, e il fatto che una
versione sia finita lo dicono le sue date. Il censimento lato DB è fatto (§3), e anche la verifica dei punti
dove togliere CHIUSA potrebbe creare problemi (§4): nessuno blocca, cinque chiedono una regola scritta.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ Tid | Il modello: niente stato CHIUSA, la bozza resta (2026-12-13) | §1 | — |
| 2 | ✅ sessione DB | Il censimento dei lettori e la verifica dei rischi (2026-12-13) | §3, §4 | — |
| 3 | Tid | D-1 … D-5 | §6 | — |
| 4 | team BE/FE | Il censimento dei lettori applicativi dello stato della versione (R-1) | §8 | — |
| 5 | sessione DB | Il giro 1: i lettori dalla data, il ritiro di CHIUSA, la conversione delle righe, i pgTAP | §7 | 3, 4 e il via |
| 6 | team BE/FE | La sua metà, dal censimento di R-1 | §8 | 5 |
| 7 | sessione DB | Le guide e la chiusura del brief | §5, §9 | 6 |

**Decisioni aperte di Tid**: D-1 … D-5. **Da committare**: questo brief, e la riga del registro dei residui che
rimanda qui.

**Brief vicini verificati** (2026-12-13):
* nessun brief aperto lavora sugli stati della versione di listino;
* `listini-fornitori` (analisi di aprile, non avviata) disegna per i listini dei fornitori lo stesso ciclo
  BOZZA → ATTIVA → CHIUSA scritto: quando riparte, segue il modello di questo brief;
* `collaudo-in-app-listini-e-prezzi` non prova la chiusura di una versione: non cambia;
* `sviluppo-rettifiche` (aprile, superato in più punti per la sua nota del 2026-08-18) parla di modifiche
  retroattive delle versioni, non del loro stato: non cambia;
* il registro dei residui aveva la voce «il verbo di chiusura del listino legge gli stati per codice»
  (da `work-done/2026/brief-db-scadenza-preventivi.md` §8.10): questo brief la assorbe, perché il verbo si
  ritira (§2).

**Guide verificate** (`scripts/guide_coinvolte.py` sugli oggetti del §3, 2026-12-13):
* `gestione-listini`: **lo sviluppo la contraddice**. Descrive il ciclo BOZZA → ATTIVA → CHIUSA e la chiusura
  del job. È il cambio di modello del §1, deciso da Tid: si riscrive nel giro 1;
* `processi-pgagent-funzionali`: **lo sviluppo la contraddice** sulla riga del listino del job delle scadenze,
  che si ritira. Si aggiorna nel giro 1;
* `modello-documento-di-vendita`: **guida indietro** sulla riga «Versione di listino» della tabella del §10
  (la chiusura a scadenza dal job). Il resto è coerente: la versione resta al modello (nasce in bozza, matrice,
  verbo, azione sul passaggio). Si aggiorna nel giro 1.

---

## 0. Il piano da percorrere

**Fase 1 — L'analisi**
- [x] Il modello deciso da Tid (2026-12-13, §1)
- [x] Il censimento lato DB e la verifica dei rischi (2026-12-13, §3, §4)
- [ ] D-1 … D-5 decise (§6)
- [ ] R-1, il censimento applicativo (team BE/FE, §8)

**Fase 2 — Il giro DB**
- [ ] I pgTAP che costruiscono i casi del §4 (versione finita, finestra prima del job, versione futura)
- [ ] I lettori dalla data (§3.2) e il guard della versione finita
- [ ] La conversione delle versioni CHIUSA, il ritiro di CHIUSA, del verbo, del CHECK e della riga del job
- [ ] L'esclusione sul solo stato attivato (CSV dell'automazione)
- [ ] Le guide e le pagine `manual/` (§5)

**Fase 3 — Il giro BE/FE**
- [ ] La metà applicativa di R-1

**Fase 4 — La chiusura**
- [ ] I pgTAP del perimetro verdi come app, la suite alla chiusura
- [ ] Il brief in `work-done/`, la riga di `PROJECT_CONTEXT` tolta

---

## 1. Il modello (Tid, 2026-12-13)

Una versione di listino è un **periodo di prezzi**. Per quel periodo vale, e fuori non vale: lo dicono le sue
date (`valido_dal`, `valido_al`), non uno stato. «Attiva» e «chiusa» non sono due fatti distinti dalle date:
una versione è in vigore oggi, sarà in vigore, oppure è finita.

Resta **una** distinzione che le date non sanno dire: la **bozza**. Una bozza ha già le sue date, ma i suoi
prezzi non sono in uso. Li mette in uso un atto: l'attivazione (`vendite.fn_attiva_versione_listino`),
che chiede l'azione `attiva_listino`, i controlli dell'attivabile (almeno un prezzo, la periodicità di ogni
quota fissa a canone), dà la fine validità alle versioni precedenti che si sovrappongono e da lì blocca le
righe. Gli stati diventano due: **BOZZA → ATTIVA**, con ATTIVA che vuol dire «attivata».

La versione in vigore a una data è quella attivata la cui validità **contiene** la data, ed è già così oggi
(`vendite.fn_listino_versione_in_vigore`). ⚠️ Non è la versione con l'inizio più alto: una versione attivata
per il mese prossimo ha l'inizio più alto e oggi non vale ancora.

## 2. Che cosa revoca

* **La L-2 del 2026-10-28** (`work-done/2026/brief-modello-documento-vendita.md` §16.3): CHIUSA restava uno stato
  scritto da un passaggio di processo, col verbo `vendite.fn_chiudi_versioni_listino_scadute` chiamato dal job,
  e l'alternativa «CHIUSA derivata dalla data» era scartata perché «lo stato non è più un dato, e l'esclusione e
  il CHECK cambiano significato». Il censimento del §3 mostra che nessun prezzo legge quel dato: la scelta del
  prezzo guarda solo «non in bozza» e la data. L'esclusione e il CHECK si riscrivono (§3.1).
* **La L-1 resta**: lo stato è una colonna d'id verso il vocabolario, e l'esclusione è scritta sugli id del seed.
* **La regola dell'esclusione estesa a CHIUSA il 2026-09-28** (`brief-db-liste-righe-documento` §8.15: una
  versione chiusa vale ancora per il suo periodo) è coerente col modello nuovo: è il motivo per cui conta la
  data e non lo stato.

## 3. Il censimento lato DB (catalogo di dbdev, 2026-12-13)

### 3.1 La struttura

| Oggetto | Oggi | Domani |
| --- | --- | --- |
| `config.stati_doc_listino_versioni` | BOZZA (1, iniziale), ATTIVA (2), CHIUSA (3, terminale) | BOZZA e ATTIVA. La riga 3 si cancella (§11.2: `DELETE` forward-only), dopo la conversione delle righe che la usano |
| `config.transizioni_stati_listino_versioni` | BOZZA → ATTIVA (`attiva_listino`), ATTIVA → CHIUSA (di processo) | la sola BOZZA → ATTIVA |
| `chk_listini_versioni_chiusa_con_fine` | CHIUSA ⇒ `valido_al` | si ritira |
| `ex_listini_versioni_no_overlap` | `attivo AND stato IN (2, 3)`, dal CSV `dbops/automazione_overlap.csv` (nasce da `ci_apply`, §11.5) | `attivo AND stato = 2`, cambiando il predicato nel CSV |
| `dbops.automazione_chiusura_scadenze`, riga 1 | il job chiude le versioni scadute | si cancella dal CSV; il job resta per contratti e preventivi |
| `vendite.fn_chiudi_versioni_listino_scadute` | il verbo del job | si ritira |
| `E_LISTINO_VERSIONE_CHIUSA_DATE_IMMUTABILI` | già obsoleto dal 2026-10-28 (`20261028-09`) | resta com'è |

`codice_interno` del vocabolario è bloccato (`trg_stati_doc_listino_versioni_a03_lock_columns_upd`): il codice
ATTIVA non si rinomina (D-3).

### 3.2 I lettori

| Lettore | Che cosa legge oggi | Domani |
| --- | --- | --- |
| `vendite.fn_listino_versione_in_vigore` | non bozza + data | invariato |
| `vendite.fn_listino_ha_storia` | non bozza | invariato |
| `vendite.fn_check_listino_provenienza_emittente`, `vendite.fn_listini_in_scadenza_senza_successore`, `script.fn_check_versione_listino_eliminabile`, `vendite.fn_resolve_prezzo_listino_v2_esito` | `iniziale` | invariati |
| `vendite.fn_attiva_versione_listino` | lo stato d'arrivo `'ATTIVA'` per codice | dal vocabolario (D-3) |
| `vendite.fn_versioni_listino_da_chiudere` | `'ATTIVA'` | non bozza (quelle che si sovrappongono e non sono finite: D-1) |
| `vendite.trgfn_listini_versioni_guard_per_stato` | ATTIVA: libera la sola `valido_al`; CHIUSA: niente | non bozza e non finita: la sola `valido_al`; finita: niente (D-2) |
| `vendite.trgfn_listini_versioni_guard_transizione_stato` | il ramo `'CHIUSA'` (fine validità passata), il ramo `'ATTIVA'` (l'attivabile) | il ramo CHIUSA si ritira; il ramo dell'attivazione dal vocabolario |
| `script.fn_check_versione_listino_chiudibile` | stato `'ATTIVA'` | non bozza e non finita |
| `script.fn_check_listino_riga_scrivibile`, `script.fn_check_listino_riga_rettificabile` | stato `'CHIUSA'` | finita (stessi codici e motivi: D-5) |
| `script.fn_check_listino_congelabile` | la versione fissata dell'offerta dev'essere `'ATTIVA'` | non bozza e non finita (D-5) |
| `catalogo.fn_articolo_righe_vive_non_ammesse` | `<> 'CHIUSA'` più la validità aperta o futura | la sola validità: il test sullo stato è già coperto dalla data |
| `vendite.vw_listini_versioni_azioni` | dai `fn_check_*` qui sopra | invariata |
| `dbops.fn_pgtap_porta_a_stato`, `dbops.fn_pgtap_crea_listino` | portano a ATTIVA e CHIUSA | CHIUSA si ritira dagli helper |

Il predicato «finita» lo leggono almeno sei lettori: per la regola del 2 nasce come building block (D-1).

### 3.3 I pgTAP da rivedere

`dbops/test-fn-apply-chiusura-scadenze-v1`, `dbops/test-fn-pgtap-crea-listino-v1`,
`dbops/test-fn-pgtap-porta-a-stato-v1`, `vendite/offerte_commerciali/test-offerta-emissione-congela-listino-v1`,
`vendite/offerte_commerciali/test_offerte_commerciali_state_machine`, `vendite/test-fn-chiudi-clona-versione-listino-v1`,
`vendite/test-fn-elimina-versione-listino-v1`, `vendite/test-fn-resolve-prezzo-listino-v2-bundle-prioritario-v1`,
`vendite/test-guard-esclusione-figlio-bundle-v1`, `vendite/test-listino-kit-e-periodicita-v1`,
`vendite/test-listino-rettifica-riga-v1`, `vendite/test-listino-riga-scrivibile-v1`,
`vendite/test-listino-spegnimento-storia-v1`, `vendite/test-listino-stati-dal-vocabolario-v1`,
`vendite/test-listino-variazione-percentuale-v1`, `vendite/test-listino-versione-al-modello-v1` (il test 4
asserisce l'intero registro delle chiusure), `vendite/test-listino-versione-in-vigore-v1`, `vendite/test-vw-dash-aperto-v1`.

### 3.4 I seed

`80_data/sql/config/stati_doc_listino_versioni.csv` (riga 3), il CSV della matrice (riga ATTIVA → CHIUSA),
`80_data/sql/dbops/automazione_chiusura_scadenze.csv` (riga 1), `80_data/sql/dbops/automazione_overlap.csv`
(il predicato). Il messaggio di `E_OFFERTA_EMISSIONE_VERSIONE_LISTINO_NON_ATTIVA` («non e' ATTIVA») va riletto
con D-5.

Fatto datato, non motivo: il 2026-12-13 su dbdev le versioni sono 8 BOZZA, 235 ATTIVA, 10 CHIUSA, tutte e 10
con la fine passata; nessuna ATTIVA con la fine già passata.

## 4. Togliere ATTIVA/CHIUSA crea problemi? La verifica (2026-12-13)

Nessun punto blocca. Cinque chiedono una regola scritta, che oggi tiene lo stato CHIUSA.

1. **La versione finita deve restare ferma.** Oggi una CHIUSA non si tocca. Ma fra la scadenza e il passaggio
   del job la versione è ancora ATTIVA, e il guard per stato le lascia cambiare `valido_al`, con una fine nuova
   da oggi in avanti (`fn_check_versione_listino_chiudibile`). Così una versione già finita si **riapre**,
   e dà prezzi ai giorni passati fra la vecchia fine e oggi. Col modello nuovo la regola si scrive sulla data:
   una versione con la fine passata non si cambia, nemmeno la fine (D-2). Chiude anche la finestra di oggi.
2. **La data che decide è la data operativa.** «Finita» vuol dire `valido_al < script.fn_data_operativa()`,
   la stessa domanda del job di oggi. La data operativa è il giorno nel fuso dell'azienda, letto da `now()`: non
   torna indietro, quindi una versione finita non torna in vigore da sé (D-1).
3. **L'offerta che congela una versione.** Oggi `fn_check_listino_congelabile` rifiuta una versione fissata che
   non è ATTIVA. La versione finita ma non ancora chiusa dal job passa, e la versione futura passa. Col modello
   nuovo si rifiuta la bozza e la versione finita: la futura passa ancora, la finestra si chiude (D-5).
4. **Il fatto «chiusa il» nello storico.** Oggi il job scrive lo stato, e quella scrittura lascia una riga nello
   storico della tabella. Domani non c'è una scrittura: resta quella della fine validità, quando è stata messa
   (dall'operatore o dall'attivazione della versione dopo). Nessun lettore DB legge la riga del job; quelli
   applicativi li cerca R-1.
5. **Le righe CHIUSA esistenti** vanno portate ad ATTIVA prima di cancellare la riga 3 del vocabolario (FK).
   Il passaggio CHIUSA → ATTIVA non è nella matrice e lo stato si scrive solo dal verbo: serve un passaggio
   una tantum dalla porta del modello, idempotente, che su un database ricostruito da zero non trova righe.
   L'ordine dei file va provato da zero (§11.14): la conversione deve girare prima del `DELETE` del seed.

Non sono problemi:
* la scelta del prezzo, la storia del listino, l'eliminazione e la provenienza leggono già «bozza sì o no»;
* il presidio dello stato terminale sul vocabolario (`script.trgfn_doc_terminale_senza_uscita_manuale`)
  vieta solo un'uscita a mano da un terminale, e non pretende che un terminale esista;
* il job delle scadenze gira per righe del registro: tolta quella del listino, contratti e preventivi
  restano com'è.

## 5. Le guide e la documentazione

* `guide/gestione-listini.md`: il ciclo degli stati, «Come finisce un listino», «Lo stato di una versione»,
  «Che cosa si cambia in ogni stato» (bozza, attivata in vigore, finita).
* `guide/processi-pgagent-funzionali.md`: la riga del listino nel job delle scadenze.
* `guide/modello-documento-di-vendita.md` §10: la riga «Versione di listino».
* Le pagine `manual/` dei lettori del §3.2 che cambiano, e del verbo che si ritira.

## 6. Decisioni di Tid

* **D-1. Quando una versione è finita.** Proposta: `valido_al < script.fn_data_operativa()`, la domanda del job
  di oggi, in un building block solo (`script.fn_versione_listino_finita`, o simile), letto da tutti i lettori
  del §3.2. Alternativa: il predicato scritto in ogni lettore.
* **D-2. Una versione finita è ferma.** Proposta: nessun campo si cambia, nemmeno la fine validità. Chiude la
  riapertura del §4.1. Alternativa: la fine si sposta in avanti anche dopo, come oggi nella finestra prima del job.
* **D-3. Lo stato attivato.** Il codice resta ATTIVA (è bloccato). Proposta: `terminale = true` su ATTIVA,
  perché non ne esce più nessun passaggio. Tutti i lettori, tranne uno, lo riconoscono già come «non in bozza»
  (`iniziale`). Il solo che lo nomina è il verbo dell'attivazione, che lo **scrive**. Due strade: (a) il verbo
  tiene il codice `'ATTIVA'`, come scrittore unico dello stato, dichiarato nel suo COMMENT; (b) il verbo legge
  lo stato d'arrivo dalla matrice, l'unico passaggio da BOZZA. ⚠️ La (b) è una lettura per posizione, che il
  `20261031-05` scarta per gli altri documenti. Proposta: (a). La descrizione («Attiva») resta o diventa
  «Attivata»?
* **D-4. Lo stato visibile della versione in lista.** «In bozza», «in vigore», «futura», «finita»: proposta,
  lo calcola il DB, con lo stesso building block di D-1, e il team BE/FE lo legge invece del codice dello stato.
* **D-5. I codici e i motivi.** Proposta: restano (`E_RIGA_LISTINO_VERSIONE_CHIUSA` / `VERSIONE_CHIUSA`,
  `VERSIONE_NON_ATTIVA`, `E_OFFERTA_EMISSIONE_VERSIONE_LISTINO_NON_ATTIVA`): «chiusa» resta la parola giusta
  per l'operatore, cambia solo da che cosa la si capisce. Si correggono i soli messaggi che nominano lo stato
  («non e' ATTIVA»).

## 7. Il giro 1 (da scrivere, dopo D-1 … D-5 e R-1)

1. pgTAP che costruiscono i casi: la versione finita che non si riapre, la finestra prima del job che non c'è
   più, la versione futura che resta congelabile, la conversione delle righe CHIUSA.
2. Il building block di D-1, e i lettori del §3.2 su di lui.
3. La conversione delle righe CHIUSA (§4.5), il ritiro della riga ATTIVA → CHIUSA, della riga 3 del
   vocabolario, del CHECK, del verbo e della riga del registro; il predicato dell'esclusione nel CSV.
4. Gli helper pgTAP e i test del §3.3.
5. Le guide e le pagine `manual/` (§5).

## 8. Richiesta al team BE/FE

* **R-1. Censisci i lettori dello stato della versione di listino che contano su CHIUSA, o su «ATTIVA vuol dire
  in vigore».** Già noti: la lista delle versioni (lista 112, filtri e ordinamento sullo stato, l'etichetta
  dello stato CHIUSA), le capability della versione, la chiusura programmata a video. Il censimento non si
  ferma a questi: è dove i lettori mancanti arrivano uno alla volta. Il risultato torna al team DB tutto
  insieme, prima del giro 1, con quello che il BE/FE chiede al DB (per esempio la colonna di D-4).

## 9. Garanzie ritirate

| Oggetto | Che cosa garantiva ai lettori | Lettori lato DB | Esito |
| --- | --- | --- | --- |
| lo stato CHIUSA, con `chk_listini_versioni_chiusa_con_fine` e il ramo CHIUSA del guard di transizione | «una versione CHIUSA ha la fine validità, ed è passata» | i quattro lettori di `'CHIUSA'` del §3.2 | si adeguano: leggono la fine validità, cioè il fatto da cui la garanzia veniva |
| il job delle scadenze sul listino | «una versione con la fine passata, dopo la notte, non è più ATTIVA» | `fn_check_listino_congelabile`, `fn_check_versione_listino_chiudibile`, il guard per stato | si adeguano: la regola diventa più stretta, senza la finestra (§4.1, §4.3) |
| la scrittura dello stato CHIUSA nello storico | «c'è una riga di storico quando la versione si chiude» | nessuno | non ne dipende nessun lettore DB; quelli applicativi li censisce R-1 |
