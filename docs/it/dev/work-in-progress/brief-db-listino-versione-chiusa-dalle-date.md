# Brief DB — La versione di listino: chiusa dalle date, non da uno stato scritto

## ⏭️ Chi riparte — aggiornato al 2026-12-15

**Riparte: il team BE/FE con R-1 (§8). Poi la sessione DB col giro 1 (§7), al via di Tid.** Le decisioni sono
tutte prese (§6). Il modello è deciso e confermato (§1): la versione di listino tiene la sola
distinzione fra **bozza** e **attivata**, e il fatto che una versione sia finita lo dicono le sue date. Il 2026-12-15 l'analisi critica ha riletto il censimento sul catalogo di dbdev e lo ha corretto
(§3.2, §3.4, §4).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ Tid | Il modello: niente stato CHIUSA, la bozza resta (2026-12-13, confermato il 2026-12-15) | §1, §1.1 | — |
| 2 | ✅ sessione DB | Il censimento dei lettori e la verifica dei rischi (2026-12-13), corretti il 2026-12-15 | §3, §4 | — |
| 3 | ✅ Tid | D-3, il nome: il codice resta ATTIVA, la descrizione diventa «Attivata»; D-4, lo stato visibile calcolato dal DB (2026-12-15) | §6 | — |
| 4 | ✅ Tid | D-1, D-2 (con l'eccezione dell'ultima versione), D-5, D-6 (2026-12-15) | §6 | — |
| 4b | ✅ Tid | Il resto di D-3: `terminale` e il verbo restano come oggi (2026-12-15) | §6 | — |
| 5 | team BE/FE | Il censimento dei lettori applicativi dello stato della versione (R-1) | §8 | — |
| 6 | sessione DB | Il giro 1: i lettori dalla data, il ritiro di CHIUSA, la conversione delle righe, i pgTAP | §7 | 5 e il via |
| 7 | team BE/FE | La sua metà, dal censimento di R-1 | §8 | 6 |
| 8 | sessione DB | Le guide e la chiusura del brief | §5, §9 | 7 |

**Decisioni aperte di Tid**: nessuna. Manca il suo via al giro 1.
**Da committare**: l'aggiornamento del 2026-12-15 di questo brief e della sua voce in `PROJECT_CONTEXT`.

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
  verbo, azione sul passaggio). Si aggiorna nel giro 1;
* `unita-di-misura` (aggiunta il 2026-12-15, col lettore mancante del §3.2): **guida indietro** dove dice che una
  conversione non lascia scoperto il prezzo di una versione «attiva»: diventa «attivata e non finita». Si
  aggiorna nel giro 1;
* `automazione-db` (aggiunta il 2026-12-15): **coerente**. Cita solo la tabella
  `dbops.automazione_chiusura_scadenze`, che resta per contratti e preventivi.

---

## 0. Il piano da percorrere

**Fase 1 — L'analisi**
- [x] Il modello deciso da Tid (2026-12-13, §1)
- [x] Il censimento lato DB e la verifica dei rischi (2026-12-13, §3, §4)
- [x] L'analisi critica: il censimento riletto sul catalogo e corretto (2026-12-15, §3.2, §3.4, §4)
- [x] D-3 (il nome) e D-4 decise (2026-12-15, §6)
- [x] D-1, D-2, D-5, D-6 decise (2026-12-15, §6)
- [x] Il resto di D-3 deciso (2026-12-15, §6)
- [ ] R-1, il censimento applicativo (team BE/FE, §8)

**Fase 2 — Il giro DB**
- [ ] I pgTAP che costruiscono i casi del §4 (versione finita, finestra prima del job, versione futura)
- [ ] I lettori dalla data (§3.2) e il guard della versione finita
- [ ] Lo stato visibile (D-4) e la descrizione «Attivata» (D-3)
- [ ] I messaggi e i valori che portano il codice dello stato (D-5)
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

### 1.1 Perché ATTIVA resta, e non basta il vuoto (Tid, 2026-12-15)

Confermato dopo aver valutato le alternative. Il criterio: uno stato serve quando registra un fatto che gli
altri dati non dicono. CHIUSA ripete `valido_al`; ATTIVA registra un atto, l'attivazione.

* **Scartato: lo stato vuoto al posto di ATTIVA.** Il vuoto vorrebbe dire sia «attivata» sia «stato mai
  scritto», e un errore metterebbe prezzi in uso. La matrice (con l'azione `attiva_listino`) e la scrittura
  comune (`script.fn_doc_scrivi_stato`) vogliono uno stato d'arrivo, e i lettori che uniscono il vocabolario
  perderebbero la versione attivata.
* **Scartato: la bozza senza date.** Le date servono prima dell'attivazione (unità di misura nel periodo,
  componenti del clone, anteprima delle versioni da chiudere), `valido_al` vuota vuol già dire «senza fine», e
  scrivere una data diventerebbe l'atto che mette i prezzi in uso.
* **Non si estende** a contratti e preventivi: i loro stati scritti dal job non si toccano in questo brief.
* Un **ritiro** (un atto con motivo e autore, diverso dalla scadenza) sarebbe un fatto nuovo e meriterebbe uno
  stato suo. Oggi il modello non lo prevede.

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
| `config.stati_doc_listino_versioni` | BOZZA (1, iniziale), ATTIVA (2), CHIUSA (3, terminale) | BOZZA e ATTIVA, quest'ultima con descrizione «Attivata» (D-3). La riga 3 si cancella (§11.2: `DELETE` forward-only), dopo la conversione delle righe che la usano |
| `config.transizioni_stati_listino_versioni` | BOZZA → ATTIVA (`attiva_listino`), ATTIVA → CHIUSA (di processo) | la sola BOZZA → ATTIVA. La riga 2 si cancella (`DELETE` forward-only) prima della riga 3 del vocabolario, che la tiene con la FK |
| `chk_listini_versioni_chiusa_con_fine` | CHIUSA ⇒ `valido_al` | si ritira |
| `ex_listini_versioni_no_overlap` | `attivo AND stato IN (2, 3)`, dal CSV `dbops/automazione_overlap.csv` (nasce da `ci_apply`, §11.5) | `attivo AND stato = 2`, cambiando il predicato nel CSV |
| `dbops.automazione_chiusura_scadenze`, riga 1 | il job chiude le versioni scadute | si cancella dal CSV; il job resta per contratti e preventivi |
| `vendite.fn_chiudi_versioni_listino_scadute` | il verbo del job | si ritira |
| `E_LISTINO_VERSIONE_CHIUSA_DATE_IMMUTABILI` | già obsoleto dal 2026-10-28 (`20261028-09`) | resta com'è |

`codice_interno` del vocabolario è bloccato (`trg_stati_doc_listino_versioni_a03_lock_columns_upd`): il codice
ATTIVA non si rinomina (D-3).

### 3.2 I lettori

⚠️ Corretto il 2026-12-15 sui corpi vivi: la riga di `catalogo.fn_articolo_righe_vive_non_ammesse` era sbagliata,
e mancava `vendite.fn_listini_attivi_uom_non_convertibili`.

| Lettore | Che cosa legge oggi | Domani |
| --- | --- | --- |
| `vendite.fn_listino_versione_in_vigore` | non bozza + data | invariato |
| `vendite.fn_listino_ha_storia` | non bozza | invariato |
| `vendite.fn_check_listino_provenienza_emittente`, `vendite.fn_listini_in_scadenza_senza_successore`, `script.fn_check_versione_listino_eliminabile`, `vendite.fn_resolve_prezzo_listino_v2_esito` | `iniziale` | invariati |
| `vendite.fn_attiva_versione_listino` | lo stato d'arrivo `'ATTIVA'` per codice | invariato: tiene il codice, dichiarato nel COMMENT (D-3) |
| `vendite.fn_versioni_listino_da_chiudere` | `'ATTIVA'` | non bozza (quelle che si sovrappongono e non sono finite: D-1) |
| `vendite.trgfn_listini_versioni_guard_per_stato` | ATTIVA: libera la sola `valido_al`; CHIUSA: niente | non bozza e non finita: la sola `valido_al`; finita e ultima del listino: la sola `valido_al`; finita con una versione successiva: niente (D-2) |
| `vendite.trgfn_listini_versioni_guard_transizione_stato` | il ramo `'CHIUSA'` (fine validità passata), il ramo `'ATTIVA'` (l'attivabile) | il ramo CHIUSA si ritira; il ramo dell'attivazione dal vocabolario |
| `script.fn_check_versione_listino_chiudibile` | stato `'ATTIVA'` | non bozza, e non finita oppure finita e ultima del listino (D-2) |
| `script.fn_check_listino_riga_scrivibile`, `script.fn_check_listino_riga_rettificabile` | stato `'CHIUSA'` | finita (stessi codici e motivi: D-5) |
| `script.fn_check_listino_congelabile` | la versione fissata dell'offerta dev'essere `'ATTIVA'` | non bozza e non finita (D-5) |
| `catalogo.fn_articolo_righe_vive_non_ammesse` | ramo del listino: il solo `<> 'CHIUSA'` (la validità aperta o futura è il filtro del ramo delle promo) | non finita: il predicato si **aggiunge**. Togliere soltanto lo stato renderebbe vive le righe delle versioni finite, che fermerebbero `catalogo.fn_articolo_correggi_struttura` senza rimedio. La bozza resta viva, come oggi |
| `vendite.fn_listini_attivi_uom_non_convertibili` (la legge `catalogo.trgfn_uom_guard_listini_attivi`) | `'ATTIVA'` | non bozza e non finita. Senza, una versione finita con un prezzo già scoperto fermerebbe la chiusura di una conversione, e il rimedio del messaggio («chiudere prima quelle versioni») non esisterebbe |
| `vendite.vw_listini_versioni_azioni` | dai `fn_check_*` qui sopra | invariata |
| `dbops.fn_pgtap_porta_a_stato`, `dbops.fn_pgtap_crea_listino` | portano a ATTIVA e CHIUSA | CHIUSA si ritira dagli helper |

Il predicato «finita» lo leggono almeno sei lettori: per la regola del 2 nasce come building block (D-1).

**I COMMENT.** Circa 25 oggetti nominano CHIUSA nel COMMENT parlando del listino, anche fuori da questa tabella
(per esempio `vendite.fn_rettifica_riga_listino`, `vendite.fn_documento_listino_operativo`,
`vendite.trgfn_listini_guard_spegnimento_storia`, `vendite.vw_listini_righe_azioni`, la colonna di stato della
tabella). Si cercano in `pg_description` e si allineano nel giro 1.

### 3.3 I pgTAP da rivedere

`dbops/test-fn-apply-chiusura-scadenze-v1`, `dbops/test-fn-pgtap-crea-listino-v1`,
`dbops/test-fn-pgtap-porta-a-stato-v1`, `vendite/offerte_commerciali/test-offerta-emissione-congela-listino-v1`,
`vendite/offerte_commerciali/test_offerte_commerciali_state_machine`, `vendite/test-fn-chiudi-clona-versione-listino-v1`,
`vendite/test-fn-elimina-versione-listino-v1`, `vendite/test-fn-resolve-prezzo-listino-v2-bundle-prioritario-v1`,
`vendite/test-guard-esclusione-figlio-bundle-v1`, `vendite/test-listino-kit-e-periodicita-v1`,
`vendite/test-listino-rettifica-riga-v1`, `vendite/test-listino-riga-scrivibile-v1`,
`vendite/test-listino-spegnimento-storia-v1`, `vendite/test-listino-stati-dal-vocabolario-v1`,
`vendite/test-listino-uom-periodo-v1` (aggiunto il 2026-12-15: il caso della versione finita),
`vendite/test-listino-variazione-percentuale-v1`, `vendite/test-listino-versione-al-modello-v1` (il test 4
asserisce l'intero registro delle chiusure), `vendite/test-listino-versione-in-vigore-v1`, `vendite/test-vw-dash-aperto-v1`.

### 3.4 I seed

`80_data/sql/config/stati_doc_listino_versioni.csv` (riga 3), il CSV della matrice (riga ATTIVA → CHIUSA),
`80_data/sql/dbops/automazione_chiusura_scadenze.csv` (riga 1), `80_data/sql/dbops/automazione_overlap.csv`
(il predicato).

Aggiunti il 2026-12-15:
* `80_data/sql/dbops/processi_bersagli.csv`, riga 2 (il listino fra i bersagli del processo
  `chiusura_scadenze_daily`, «ATTIVA -> CHIUSA»): si cancella con la riga 1 del registro delle chiusure;
* `80_data/sql/config/stati_doc_listino_versioni.csv`, riga 2: la descrizione «Attivata» (D-3);
* `80_data/sql/ui/lista_colonna.csv`, riga 1156 (la colonna `stato` della lista 112): segue D-4;
* `80_data/sql/config/messaggi_errore.csv` e `codici_errore.csv`: i messaggi di D-5.

Le righe tolte da un CSV vogliono anche il `DELETE` (§11.2): il mirror non cancella.

Fatto datato, non motivo: il 2026-12-13 su dbdev le versioni sono 8 BOZZA, 235 ATTIVA, 10 CHIUSA, tutte e 10
con la fine passata; nessuna ATTIVA con la fine già passata.

## 4. Togliere ATTIVA/CHIUSA crea problemi? La verifica (2026-12-13)

Nessun punto blocca. Sette chiedono una regola scritta (il 5 corretto, il 6 e il 7 aggiunti il 2026-12-15).

1. **Quando una versione finita resta ferma.** Oggi una CHIUSA non si tocca. Ma fra la scadenza e il passaggio
   del job la versione è ancora ATTIVA, e il guard per stato le lascia cambiare `valido_al`, con una fine nuova
   da oggi in avanti (`fn_check_versione_listino_chiudibile`). Col modello nuovo la regola si scrive sulle date
   (D-2): se dopo c'è un'altra versione attivata, la finita è ferma; se è l'ultima del listino, la sua fine si
   può spostare. Conta la fine **di prima** (`OLD`): un'attivazione con decorrenza passata dà alla versione
   precedente, non ancora finita, una fine già passata, e deve poterlo fare.
2. **La data che decide è la data operativa.** «Finita» vuol dire `valido_al < script.fn_data_operativa()`,
   la stessa domanda del job di oggi. La data operativa è il giorno nel fuso dell'azienda, letto da `now()`: non
   torna indietro, quindi una versione finita non torna in vigore da sé (D-1). Fa eccezione un cambio del fuso
   aziendale, che è un parametro e può spostare il giorno di uno.
3. **L'offerta che congela una versione.** Oggi `fn_check_listino_congelabile` rifiuta una versione fissata che
   non è ATTIVA. La versione finita ma non ancora chiusa dal job passa, e la versione futura passa. Col modello
   nuovo si rifiuta la bozza e la versione finita: la futura passa ancora, la finestra si chiude (D-5).
4. **Il fatto «chiusa il» nello storico.** Oggi il job scrive lo stato, e quella scrittura lascia una riga nello
   storico della tabella. Domani non c'è una scrittura: resta quella della fine validità, quando è stata messa
   (dall'operatore o dall'attivazione della versione dopo). Nessun lettore DB legge la riga del job; quelli
   applicativi li cerca R-1.
5. **Le righe CHIUSA esistenti** vanno portate ad ATTIVA prima di cancellare la riga 3 del vocabolario (FK).
   ⚠️ Corretto il 2026-12-15: **dalla porta del modello non si può**. La matrice non ha il passaggio, e anche
   aggiungendolo il guard verso ATTIVA chiede i controlli dell'attivabile, regole di oggi su una versione storica.
   Il controesempio su dbdev (2026-12-15): la versione 58 non li passa (`E_LISTINO_VERSIONE_SENZA_RIGHE`).
   Proposta: un changeSet una tantum del proprietario che, nella sua transazione, sospende i due trigger dello
   stato (`trg_listini_versioni_a05_stato_solo_dal_verbo_upd`,
   `trg_listini_versioni_a10_guard_transizione_stato_upd`), converte le righe e li riaccende. È idempotente, e
   su un database ricostruito da zero non trova righe. L'ordine: conversione, `DELETE` della riga 2 della
   matrice, `DELETE` della riga 3 del vocabolario; va provato da zero (§11.14). L'esclusione non si oppone: oggi
   copre già tutti e due gli stati.
6. **La bozza con la fine già passata.** Nessun controllo ne vieta l'attivazione, e con D-6 resta ammessa con
   una conferma. Nasce finita: una data sbagliata si corregge solo se è l'ultima versione del listino (D-2).
7. **La versione finita che si riapre** (conseguenza di D-2). Spostare avanti la fine rimette in uso i suoi
   prezzi, e li dà anche ai giorni fra la vecchia fine e oggi. Nel frattempo quei prezzi non erano «vivi»
   (§3.2): la struttura di un articolo o una conversione di unità possono essere cambiate senza che la versione
   le fermasse. La riapertura deve quindi rifare sulle righe i controlli che la versione finita non faceva più.
   Quali, e con quale funzione, si definisce nel giro 1.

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
* `guide/unita-di-misura.md`: la regola del catalogo che cambia sotto un listino attivato.
* Le pagine `manual/` dei lettori del §3.2 che cambiano, e del verbo che si ritira.

## 6. Decisioni di Tid (2026-12-15)

* ✅ **D-3, il nome dello stato.** Il codice resta `ATTIVA` (è bloccato) e vuol dire solo «non è più una bozza».
  La descrizione diventa **«Attivata»**: «Attiva» fa pensare a «in vigore oggi», mentre la versione può essere
  futura o finita.
* ✅ **D-4, lo stato visibile.** L'operatore vede lo stato calcolato dal DB: **in bozza, futura, in vigore,
  finita**. Il team BE/FE lo legge invece del codice dello stato. ⚠️ Non basta il building block di D-1, che dice
  solo «finita»: serve una sede sua, che legga anche la bozza e l'inizio. Da definire nel giro 1 come si mostra
  una versione spenta (`attivo = false`), che non è mai in vigore.
* ✅ **D-1, quando una versione è finita.** `valido_al < script.fn_data_operativa()`, la domanda del job di oggi,
  in un building block solo, letto da tutti i lettori del §3.2. La firma prende una **data**, come
  `script.fn_e_obsoleto(date)`, e non la versione: falso se la data manca, mai NULL. Lo stesso confronto è già
  scritto per contratti e preventivi: si portano sul building block in un altro giro, non in questo.
* ✅ **D-2, la versione finita.** È ferma **se il listino ha una versione successiva**. Se non ce l'ha, la sua
  fine si può spostare, e la versione torna in vigore. Esempio: una versione finita il 2026-12-15 si può
  prolungare finché nessun'altra versione parte dopo. Come si applica:
  * «successiva» è una versione **attivata** dello stesso listino che inizia dopo. Una bozza non conta, perché
    i suoi prezzi non sono in uso; una versione futura conta;
  * si cambia la sola `valido_al`, con la regola di oggi sulla fine nuova (da oggi in avanti). I prezzi restano
    fermi finché la versione è finita;
  * la riapertura rifà i controlli sulle righe (§4.7).
* ✅ **D-5, i codici e i motivi.** I codici restano, «chiusa» resta la parola giusta per l'operatore. Alcuni
  messaggi ricevono lo stato come **segnaposto** e su una versione finita direbbero «ATTIVA»: si correggono i
  `valori` passati e, dove serve, il testo:
  * `E_LISTINO_VERSIONE_NON_CHIUDIBILE` («è ATTIVA: si chiude solo una versione attiva»). Per una versione finita
    e ferma anche il motivo cambia, da `VERSIONE_NON_ATTIVA` a `VERSIONE_CHIUSA`, e il testo dice che c'è una
    versione successiva;
  * `E_RIGA_LISTINO_VERSIONE_CHIUSA` («una versione con stato ATTIVA»);
  * `E_LISTINO_VERSIONE_CAMPO_NON_MODIFICABILE` («è ATTIVA: il campo valido_al non si può più cambiare»);
  * `E_OFFERTA_EMISSIONE_VERSIONE_LISTINO_NON_ATTIVA` («non e' ATTIVA»);
  * `E_VENDITE_LISTINO_VERSIONE_OVERLAP`: suggerisce di chiudere la vecchia, impossibile se è finita.
* ✅ **D-6, la bozza con la fine già passata.** Si può attivare: serve a ricostruire i prezzi di un periodo
  passato. Chiede una conferma esplicita a video.
* ✅ **D-3, il resto: come oggi.**
  * `terminale` su ATTIVA resta `false`: il listino è in uso, non concluso, e il presidio ammette uno stato senza
    uscite che non sia terminale;
  * il verbo dell'attivazione tiene il codice `'ATTIVA'`, come scrittore unico, e lo dichiara nel suo COMMENT.
    Scartato: leggerlo dalla matrice come unico passaggio da BOZZA, perché è una lettura per posizione, che il
    `20261031-05` scarta per gli altri documenti.

## 7. Il giro 1 (da scrivere, dopo R-1 e il via di Tid)

1. pgTAP che costruiscono i casi: la versione finita che non si riapre se ce n'è una successiva e si
   riapre se è l'ultima (anche con una bozza dopo, e con righe non più ammesse), la finestra prima
   del job che non c'è più, la versione futura che resta congelabile, la conversione delle righe CHIUSA (anche di
   una versione che oggi non sarebbe attivabile), l'attivazione con decorrenza passata, le righe di una versione finita che non sono
   vive, la conversione di unità che si chiude con una versione finita.
2. Il building block di D-1, e i lettori del §3.2 su di lui; lo stato visibile di D-4; i messaggi di D-5.
3. La conversione delle righe CHIUSA (§4.5), il ritiro della riga ATTIVA → CHIUSA, della riga 3 del
   vocabolario, del CHECK, del verbo, della riga del registro e del suo bersaglio (§3.4); il predicato dell'esclusione nel CSV.
4. Gli helper pgTAP e i test del §3.3.
5. Le guide e le pagine `manual/` (§5).

## 8. Richiesta al team BE/FE

* **R-1. Censisci i lettori dello stato della versione di listino che contano su CHIUSA, o su «ATTIVA vuol dire
  in vigore».** Già noti: la lista delle versioni (lista 112, filtri e ordinamento sullo stato, l'etichetta
  dello stato CHIUSA), le capability della versione, la chiusura programmata a video. Il censimento non si
  ferma a questi: è dove i lettori mancanti arrivano uno alla volta. Il risultato torna al team DB tutto
  insieme, prima del giro 1, con quello che il BE/FE chiede al DB.
  Dal 2026-12-15 è deciso (D-4) che lo stato visibile lo calcola il DB, con quattro valori: il censimento dica
  dove serve (lista 112, coi suoi filtri e il suo ordinamento, dettaglio, altre liste) e in che forma.
  Sono decise anche la conferma a video per attivare una bozza con la fine già passata (D-6) e la fine validità
  modificabile su una versione finita, se è l'ultima del listino (D-2): il censimento dica che cosa serve dal DB.

## 9. Garanzie ritirate

| Oggetto | Che cosa garantiva ai lettori | Lettori lato DB | Esito |
| --- | --- | --- | --- |
| lo stato CHIUSA, con `chk_listini_versioni_chiusa_con_fine` e il ramo CHIUSA del guard di transizione | «una versione CHIUSA ha la fine validità, ed è passata» | i lettori di `'CHIUSA'` del §3.2 | si adeguano: leggono la fine validità, cioè il fatto da cui la garanzia veniva |
| il job delle scadenze sul listino | «una versione con la fine passata, dopo la notte, non è più ATTIVA» | `fn_check_listino_congelabile`, `fn_check_versione_listino_chiudibile`, il guard per stato, `fn_listini_attivi_uom_non_convertibili` | si adeguano: leggono la data, senza la finestra (§4.3). La fine validità si può ancora spostare dopo la scadenza solo sull'ultima versione del listino (D-2, §4.1) |
| la scrittura dello stato CHIUSA nello storico | «c'è una riga di storico quando la versione si chiude» | nessuno | non ne dipende nessun lettore DB; quelli applicativi li censisce R-1 |
