# Brief DB — Le righe del documento: posizione, descrizione e note che viaggiano fino alla fattura

## ⏭️ Chi riparte — aggiornato al 2026-12-07

**Riparte: Tid, con le decisioni dell'analisi critica (§8, D-RD-13 … D-RD-21) (§8). Il censimento DB delle garanzie ritirate è fatto (§9, 2026-12-07) e cambia l'ordine dei giri (§9.5).** Verifiche V-5, V-6 fatte il 2026-12-07 (§8.2): la V-5 smentisce l'A5, la V-6 conferma il B4. L'analisi critica del 2026-12-07 riapre la D-RD-6 (contraddice la guida dei contratti) e mette in discussione D-RD-4, D-RD-9, D-RD-10/11: il via al giro 1 aspetta le sue decisioni. ⚠️ La frase che seguiva, «Tutte le decisioni sono prese (D-RD-1 … D-RD-12)», è superata dal §8. **Gli acquisti sono fuori perimetro dal 2026-12-07**: passati ad [analisi-simmetria-acquisti-vendite](analisi-simmetria-acquisti-vendite.md) §9-quater (Tid: «lo faremo dopo»). Verifiche V-1 … V-4 fatte il 2026-12-07 (§3.6). D-RD-2 … D-RD-9 decise da Tid il 2026-12-07 come proposto (§5); lo sviluppo non parte senza il suo via. Il brief nasce il 2026-12-07 da una
richiesta di Tid (§1), che ha dato il via al tema trasversale sui documenti lo stesso giorno. Il
censimento sul catalogo è fatto (§3). Nessuno sviluppo, nessun changeSet, nessun range.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 0 | sessione DB | ✅ 2026-12-07 Censimento: colonne, catena della descrizione, note, guide con esito | §3, §4 | — |
| 1 | Tid | ✅ 2026-12-07 Decisioni D-RD-2 … D-RD-9, come proposto | §5 | 0 |
| 1-bis | sessione DB | ✅ 2026-12-07 Verifiche V-1 … V-4 | §3.6 | 1 |
| 1-ter | Tid | ✅ 2026-12-07 D-RD-10 … D-RD-12, come proposto; gli acquisti passano all'analisi degli acquisti | §5, §3.6 | 1-bis |
| 1-quater | sessione DB | ✅ 2026-12-07 Analisi critica | §8 | 1-ter |
| 2 | Tid | Decisioni D-RD-13 … D-RD-21 | §8 | 1-quater |
| 2-bis | sessione DB | ✅ 2026-12-07 Verifiche V-5, V-6 sul catalogo | §8.2 | 1-quater |
| 2-ter | sessione DB | ✅ 2026-12-07 La sezione «Garanzie ritirate» completata col censimento DB | §9 | 1-quater |
| 3 | Tid | Il via al giro 1 e il range dei changeSet | §6 | 2, 2-ter |
| 4 | sessione DB | Giro 1: la struttura | §6, fase 2 | 3 |
| 5 | sessione DB | Giro 2: i verbi e la catena | §6, fase 3 | 4 |
| 6 | team BE/FE | Il passo applicativo, in un passaggio solo | §7 | 5 |
| 7 | sessione DB | Guide nello stesso giro, poi l'archiviazione | §4, §6 fase 5 | 6 |

Decisioni aperte di Tid: D-RD-13 … D-RD-21 (§8); il via al giro 1 e il range; la guida delle righe del documento (§4, fase 5). Lavoro da committare: l'analisi critica (§8, §9) in questo brief.

**Brief vicini verificati** (2026-12-07):

* [brief-db-immutabilita-parla-per-prima](brief-db-immutabilita-parla-per-prima.md): **vicino, non
  sovrapposto**. Lavora sui lucchetti `a05` delle righe (`trgfn_doc_righe_lock_fuori_bozza`), e lo
  spostamento di una riga ci passa sotto (D-RD-7). Il suo giro 4 è ancora da fare: il verbo di
  spostamento si scrive dopo e rilegge quel lucchetto dal catalogo, non dal brief.
* [brief-db-revisione-magazzino](brief-db-revisione-magazzino.md) S-A10: «una nota di riga può stare
  sotto la testata di un altro documento», sulle note del **magazzino**. È lo stesso difetto sulle
  note di vendita (§3.4): il controllo si scrive una volta sola, come building block (regola del 2).
* [analisi-simmetria-acquisti-vendite](analisi-simmetria-acquisti-vendite.md): il documento unico
  degli acquisti. Dal 2026-12-07 ha il §9-quater, dove sono passate le regole di questo brief per
  gli acquisti (Tid: «lo faremo dopo»). Questo brief tocca solo le vendite.

**Guide verificate** (`scripts/guide_coinvolte.py`, 2026-12-07): sono al §4, ciascuna col suo esito.

---

## 0. Il piano da percorrere

**Fase 0 — Censimento**
- [x] 2026-12-07 Colonne di posizione e descrizione su tutte le righe (§3.1, §3.2)
- [x] 2026-12-07 La catena della descrizione, tratta per tratta (§3.3)
- [x] 2026-12-07 Le note: tabelle, scrittori, flag (§3.4)
- [x] 2026-12-07 Chi assegna e chi legge `riga_nr` (§3.5)
- [x] 2026-12-07 Guide con esito (§4)

**Fase 1 — Decisioni**
- [x] 2026-12-07 D-RD-1: `riga_nr` è la posizione (Tid)
- [x] 2026-12-07 D-RD-2 … D-RD-9, come proposto (Tid) (§5)
- [x] 2026-12-07 Le verifiche V-1 … V-4 (§3.6)
- [x] 2026-12-07 D-RD-10 … D-RD-12, come proposto (Tid) (§5)
- [x] 2026-12-07 Acquisti fuori perimetro: passati ad analisi-simmetria-acquisti-vendite §9-quater
- [x] 2026-12-07 Analisi critica (§8)
- [ ] D-RD-13 … D-RD-21 (Tid) (§8)
- [x] 2026-12-07 Verifiche V-5, V-6 (§8.2): A5 smentita, B4 confermato
- [x] 2026-12-07 «Garanzie ritirate»: censimento dei lettori DB (§9); il default della descrizione e l'assegnazione di `riga_nr` passano al giro 1 (§9.5)

**Fase 2 — Giro DB 1: la struttura** (dopo il via e il range)
- [ ] `riga_nr` su preventivi, contratti e (secondo D-RD-6) eccezioni d'offerta, al posto di `ordine`
- [ ] `descrizione` alla lunghezza di D-RD-2, `NOT NULL`, su tutte le righe di vendita (gli acquisti: §9-quater dell'analisi)
- [ ] `descrizione` sulle tratte che non la hanno (D-RD-3, D-RD-6)
- [ ] I flag di stampa delle note (D-RD-5); la partizione delle note del reso (D-RD-8)
- [ ] ⚠️ Dal censimento (§9.5), da confermare: il building block che assegna `riga_nr` e il default della descrizione dall'articolo, come trigger `BEFORE INSERT`, entrano qui e non nel giro 2: senza, il `NOT NULL` rompe ogni `INSERT` che non li scrive
- [ ] Le viste e le funzioni che bloccano `DROP COLUMN` e cambio di tipo, ricreate nello stesso changeSet (§9.2, §9.3)

**Fase 3 — Giro DB 2: i verbi e la catena**
- [ ] Building block: `riga_nr` assegnato dal DB quando la riga nasce senza (ritira le quattro copie BE, §3.5). ⚠️ Proposto per il giro 1 (§9.5)
- [ ] Building block: spostare una riga (rinumera il documento sotto il lucchetto della testata)
- [ ] Building block: la nota di riga appartiene alla testata (chiude anche S-A10 del magazzino)
- [ ] Le funzioni che generano un documento dall'altro copiano descrizione e note di riga (§3.3)
- [ ] pgTAP costruiti per ogni tratta, non confronti sui dati presenti

**Fase 4 — Passo BE/FE** (§7)
- [ ] Un passaggio solo, con l'elenco chiuso del §7

**Fase 5 — Chiusura**
- [ ] Guide aggiornate nello stesso giro (§4)
- [ ] Suite intera, archiviazione

---

## 1. Da dove nasce

Tid, 2026-12-07, dopo aver visto un altro ERP. Ci sono tre funzioni sulle righe di preventivi,
ordini, offerte e degli altri documenti:

1. **L'operatore decide l'ordine delle righe**, spostandole su e giù a video, e la stampa le
   mette nello stesso ordine.
2. **Una nota di riga**, scritta dall'operatore e mostrata sotto la riga scelta.
3. **Una descrizione propria del documento**: si modifica sulla riga, va in stampa e non
   cambia l'articolo.

Le decisioni di Tid nella stessa conversazione:

* `riga_nr` **è la posizione** (D-RD-1). Se una riga si sposta, il suo numero cambia. L'identità
  della riga resta il suo `id`, che è anche ciò a cui puntano i legami fra documenti
  (`preventivo_riga_id`, `sorgente_riga`, fulfillment).
* Le descrizioni si **uniformano** (la lunghezza è la D-RD-2).
* La descrizione modificata **arriva fino alla fattura**.
* Le note di riga si scrivono a video, l'operatore **sceglie se stamparle**, e **arrivano fino
  alla fattura** anche loro.

## 2. Che cosa esiste già

| Oggetto | Che cosa dà oggi | Che cosa manca |
| --- | --- | --- |
| `riga_nr` (ordini, DDT, fatture, resi di vendita; ordini e DDT d'acquisto) | `NOT NULL`, univoco per documento (`uq_*_riga_nr`); la stampa e le viste ordinano già per `riga_nr, id` | non è spostabile: nessun verbo, e l'indice univoco non è differibile |
| `ordine smallint` (preventivi, contratti, eccezioni d'offerta) | una chiave di ordinamento, `DEFAULT 0`, nullable, non univoca | non è una posizione: con tutte le righe a 0 l'ordine è quello dell'`id`. La sua differenza da `riga_nr` è scritta in `script.fn_check_preventivo_emettibile` (2026-08-29) |
| `descrizione` sulla riga | una copia per documento, separata dall'articolo: modificarla non tocca `catalogo.articoli` | lunghezze diverse; la catena si interrompe prima della fattura (§3.3) |
| Note partizionate `vendite.note` (preventivo, offerta, contratto, ordine, DDT, fattura, attività) e `acquisti.note_ordini`, `acquisti.note_ddt` | ancora `RIGA` con `target_riga_id`, `posizione` `BEFORE`/`AFTER`, `seq`, `visibile`, `solo_stampa` | nessuna funzione le porta da un documento al successivo; il significato dei due flag non è scritto (§3.4) |
| BE: `PartitionedNoteRepository` + view generata | elenco, creazione, modifica e cancellazione delle note, già cablati su ordini, DDT e offerte | da verificare su preventivi, contratti e fatture (V-3) |

## 3. Censimento (2026-12-07, sul catalogo e sulla doc auto-generata)

### 3.1 La posizione

| Righe | Colonna | Univoca |
| --- | --- | --- |
| `vendite.ordini_righe`, `ddt_righe`, `fatture_righe`, `resi_righe` | `riga_nr integer NOT NULL` | sì |
| `acquisti.ordini_righe`, `ddt_righe` | `riga_nr integer NOT NULL` | sì |
| `vendite.preventivi_righe`, `contratti_righe` | `ordine smallint DEFAULT 0`, nullable | no |
| `vendite.offerte_commerciali_eccezioni` | `ordine smallint`, nullable | no |

Le tabelle `*_righe_componenti` hanno anch'esse un `ordine`, ma lì l'ordine è quello della distinta
e l'operatore non lo sceglie: sono **fuori perimetro**.

### 3.2 La descrizione

| Righe | Oggi |
| --- | --- |
| `vendite.preventivi_righe` | `varchar(200)`, **nullable** |
| `vendite.ordini_righe`, `ddt_righe`, `fatture_righe` | `varchar(150) NOT NULL` |
| `vendite.resi_righe` | `varchar(255) NOT NULL` |
| `acquisti.ordini_righe`, `ddt_righe` | `varchar(150) NOT NULL` |
| `vendite.contratti_righe`, `offerte_commerciali_eccezioni` | **nessuna colonna** |
| `catalogo.articoli` (la sorgente di default) | `varchar(150) NOT NULL` |

⚠️ **Controesempio di struttura, non di dati**: `fn_push_preventivo_a_ordine` copia la descrizione
del preventivo (fino a 200 caratteri) sulla riga d'ordine (fino a 150). Una descrizione di
preventivo oltre i 150 caratteri fa fallire lo smistamento con un errore di lunghezza, non con un
messaggio di dominio. Il modello lo ammette oggi, a prescindere da quante righe lo producano.

### 3.3 La catena della descrizione, tratta per tratta

| Tratta | Chi la fa | La descrizione |
| --- | --- | --- |
| preventivo → ordine | `vendite.fn_push_preventivo_a_ordine` | ✅ copiata; se manca, quella dell'articolo |
| preventivo → revisione | `vendite.fn_crea_revisione_preventivo` | ✅ copiata |
| offerta → ordine | `vendite.fn_genera_ordine_da_offerta` | ✅ dall'espansione (`fn_offerta_righe_espanse`) |
| offerta → contratto | `vendite.fn_push_offerta_a_contratto` | ⛔ il contratto non ha la colonna |
| ordine → DDT | `vendite.fn_genera_ddt_da_ordine` | ✅ copiata |
| reso → DDT di riconsegna | `vendite.fn_genera_ddt_riconsegna` | ✅ copiata |
| DDT → reso | `vendite.fn_conferma_reso` e verbi del reso | da confermare (V-1) |
| documento → attività di commessa | `vendite.fn_upsert_commessa_attivita`, dalle liste `fn_list_{preventivi,ordini,ddt,contratti,consumi}_da_pushare` | ⛔ **si perde**: `commesse_attivita` non ha la colonna |
| commessa → attività fatturabile | `vendite.fn_emit_attivita_fatturabili_da_commessa` | ⛔ `attivita_fatturabili` non ha la colonna |
| attività → riga di fattura | BE, `pipeline_repository.list_attivita_da_fatturare` | ⛔ **dall'anagrafica**: `JOIN catalogo.articoli art … art.descrizione` |
| fattura → nota di credito | `fn_popola_fatture_rettifiche` e la pipeline | da confermare (V-1) |
| ordine d'acquisto → DDT d'acquisto | nessuna funzione DB la scrive | da censire lato BE (V-2) |

**Esito**: oggi la descrizione modificata arriva fino al DDT. In fattura arriva quella
dell'anagrafica, perché la catena passa dalla commessa e lì la colonna non c'è. «Arriva fino alla
fattura» è quindi un **pezzo da costruire**, non una cosa che c'è già.

Le attività portano già la provenienza (`sorgente_tipo_id`, `sorgente_id`, `sorgente_riga`):
quindi la riga di partenza si ritrova. La D-RD-3 sceglie se la descrizione si **copia** lungo la
catena o si **rilegge** dalla provenienza.

### 3.4 Le note di riga

* Ci sono già tutte le colonne che servono. Il `CHECK` combinato di ogni partizione tiene insieme
  `anchor_tipo = 'RIGA'`, `target_riga_id` e `posizione IN ('BEFORE','AFTER')`, e la FK
  `target_riga_id → <documento>_righe(id)` tiene la riga.
* ⚠️ **La FK sulla riga non garantisce che la riga sia di quel documento.** Una nota con
  `target_id = 1` e `target_riga_id` di una riga del documento 2 supera il `CHECK` e la FK. Il BE lo
  controlla (`riga_belongs_to_parent`), il DB no. È il difetto S-A10 del magazzino, anche sulle
  vendite.
* **Nessuna funzione DB copia una nota** da un documento al successivo (le funzioni del §3.3 non
  toccano `vendite.note`). Fra le partizioni c'è `note_attivita_fatturabili`: è un ponte possibile
  verso la fattura, ma oggi nessuno lo usa.
* **Il reso non ha la sua partizione di note** (D-RD-8).
* `visibile` e `solo_stampa` sono senza `COMMENT`. Due booleani danno quattro combinazioni, e cosa
  vuol dire «non visibile ma solo in stampa» non è scritto da nessuna parte. Tid chiede una sola
  scelta: la nota si stampa o no (D-RD-5).
* Nella pagina [vendite/note](/dbzero/vendite/manual/note) è segnato da tempo un aperto:
  «se le note devono essere immutabili dopo l'emissione, valuta un trigger». Oggi una nota di una
  fattura emessa si può ancora modificare. Se la nota va in stampa, la stampa di una fattura emessa
  cambia (D-RD-9).

### 3.5 `riga_nr`: chi lo assegna, chi lo legge

**Chi lo assegna** su una riga inserita a mano: il backend, con
`SELECT COALESCE(MAX(riga_nr), 0) + 1`. È la stessa regola copiata in quattro repository
(`ordini_repository`, `ddt_repository`, `resi_repository`, `pipeline_repository`), e senza lucchetto
sulla testata: due inserimenti concorrenti sullo stesso documento si scontrano sull'indice univoco.
Le funzioni DB che generano un documento lo numerano da sé (`v_riga_nr + 1`, `row_number()`,
`ordinality`). Con la regola del 2, è un building block DB da estrarre, e le copie BE si ritirano
nello stesso giro (fase 3, §7).

**Chi lo legge** (50 oggetti fra funzioni e viste, 2026-12-07). Lo usano per due cose:

* **ordinare** (viste di dettaglio, `vw_fattura_righe_esposte`, generazione dei documenti a
  valle): vogliono proprio la posizione, e restano coerenti;
* **dire «la riga N»** nei messaggi (`fn_check_*_emettibile`, guard di transizione): leggono la
  posizione **nel momento del messaggio**, ed è ciò che l'operatore vede a video. Restano coerenti.

Nessun lettore usa `riga_nr` come **chiave** di un legame fra documenti: i legami passano dall'`id`
(`preventivo_riga_id`, `ordine_riga_id`, `sorgente_riga`). Quindi D-RD-1 non rompe nessun legame.

### 3.6 Verifiche (fatte il 2026-12-07)

* **V-1 Reso e nota di credito.** Il backend crea la riga del reso come **copia** della riga del DDT,
  descrizione compresa (`resi_repository`, «snapshot dalla riga DDT»): la tratta DDT → reso è a
  posto. Le note del DDT non passano: si aggiunge la copia, nel BE (§7). La nota di credito di un
  reso nasce da `fn_accredita_riga_reso`, che scrive un'**attività di commessa** con
  `fattura_riga_rettificata_id`: passa dalla commessa, quindi la D-RD-3 la copre già. La sua
  descrizione è quella della riga di fattura rettificata.
* **V-2 Acquisti.** Oggi nessuno scrive righe d'acquisto: né una funzione DB né il backend
  (`backend/apps/acquisti` è solo l'ossatura). Le tabelle (`acquisti.ordini_righe`, `ddt_righe`,
  `note_ordini`, `note_ddt`) **escono dal perimetro** (Tid, 2026-12-07: «per acquisti metti tutto
  nel documento acquisti, lo faremo dopo»): struttura e regole sono passate ad
  [analisi-simmetria-acquisti-vendite](analisi-simmetria-acquisti-vendite.md) §9-quater, e si fanno
  coi lotti di quell'analisi. I building block di questo brief nascono generici, così gli acquisti
  li agganciano senza riscriverli.
* **V-3 Note nel BE.** `note_repositories.py` ha un repository per preventivo, contratto, offerta,
  ordine, DDT e fattura, ma solo ordini, DDT e offerte hanno le rotte cablate (`urls_*`). Preventivi,
  contratti e fatture vanno cablati (§7). Il reso non ha la partizione (D-RD-8).
* **V-4 Una riga di fattura raggruppa più attività.** `FattureRigheService._aggrega` fonde le
  attività con la stessa chiave (fattura, articolo, prezzo, unità di misura, competenza, kit,
  rettifica) in **una** riga, e la descrizione è quella della **prima attività** del gruppo
  (oggi tutte uguali, perché sono dell'anagrafica). Le righe sono poi ordinate per **codice
  articolo** (`_chiave_ordinamento`, decisione di Tid del 2026-08-31: prima era l'UUID,
  «deterministico e illeggibile»). Con la descrizione e le note che arrivano dai documenti nascono
  tre domande, D-RD-10 … D-RD-12. ⚠️ La riga 5 del §7, scritta prima di questa verifica, diceva
  «l'ordine segue la sorgente»: era una **revoca** della decisione del 2026-08-31 non dichiarata.
  È ritirata, e la scelta torna a Tid (D-RD-12).

## 4. Guide verificate (2026-12-07)

| Guida o nota di dominio | Esito |
| --- | --- |
| [gestione-preventivi](../../../guide/gestione-preventivi.md) | **guida indietro**: dice cosa viaggia con la riga verso l'ordine (la data, §«La data di consegna richiesta»), non dice niente di posizione, descrizione e note. Si aggiorna nel giro |
| [gestione-ordini](../../../guide/gestione-ordini.md) §3.2, §3.4 | **guida indietro**: nomina `descrizione` e le note partizionate, ma non la posizione né che cosa passa al DDT |
| [gestione-ddt](../../../guide/gestione-ddt.md) §3.5 | **guida indietro**: stessa cosa |
| [fatturazione](../../../guide/fatturazione.md) | **guida indietro**: da dove nasce la descrizione della riga di fattura non è scritto. Non c'è una decisione da revocare: l'anagrafica è un default implicito della pipeline |
| [gestione-contratti](../../../guide/gestione-contratti.md) | **guida indietro** se D-RD-6 aggiunge descrizione e posizione al contratto; altrimenti coerente. ⚠️ Corretto dal §8 (A1): con la D-RD-6 com'è scritta, **lo sviluppo la contraddice** (§2.2: la riga è un modificatore del listino) |
| [gestione-listini](../../../guide/gestione-listini.md) | **coerente**: cita `contratti_righe` per i prezzi, che il brief non tocca. ⚠️ Corretto dal §8 (A1): il brief tocca `contratti_righe` (posizione e descrizione); l'esito dipende dalla D-RD-13 |
| [statistiche-del-planner](../../../guide/statistiche-del-planner.md) | **coerente**: legge le quantità del DDT |
| [acquisti/_dominio-acquisti](../../../dbzero/acquisti/_dominio-acquisti.md) | **fuori perimetro** dal 2026-12-07: si aggiorna col cantiere degli acquisti (§9-quater dell'analisi) |

**Orfani**: `vendite.note_ddt`, `note_fatture`, `note_preventivo` e `resi_righe` non li cita
nessuna guida. Le note hanno solo la pagina `dbzero/vendite/manual/note.md`, che è tecnica.
Le note di riga sono un concetto che l'operatore usa, quindi manca **una guida delle righe del
documento** (posizione, descrizione, note, cosa viaggia lungo la catena). Proposta: scriverla come
esito di questo brief, al posto di ripetere lo stesso paragrafo in cinque guide. Decide Tid (D-RD-9-bis,
nella fase 5).

## 5. Decisioni

| # | Domanda | Proposta | Stato |
| --- | --- | --- | --- |
| D-RD-1 | Che cos'è `riga_nr` | La posizione nel documento, spostabile; l'identità è l'`id` | ✅ Tid 2026-12-07 |
| D-RD-2 | Lunghezza unica della descrizione: 150 o 200 | **200**, `NOT NULL` ovunque. Con 150 il preventivo perderebbe 50 caratteri che oggi ammette, e la descrizione di riga deve poter essere **più lunga** di quella dell'articolo (150): è il motivo per cui la si modifica. Il reso scende da 255 a 200: la riceve dal DDT, quindi non gli serve di più. Il preventivo diventa `NOT NULL`: una riga senza descrizione prende quella dell'articolo quando nasce, come fa già lo smistamento | ✅ Tid 2026-12-07, come proposto |
| D-RD-3 | Come arriva la descrizione in fattura | **(a) si copia**: colonna `descrizione` su `commesse_attivita` e `attivita_fatturabili`, scritta da `fn_upsert_commessa_attivita` con la descrizione della riga sorgente (dell'articolo per consumi e oneri), e letta dalla pipeline al posto di `art.descrizione`. È lo stesso schema del prezzo (`prezzo_snapshot`): la fattura dice ciò che il documento ha venduto. (b) si rilegge dalla provenienza in fattura: niente colonne nuove, ma la pipeline deve conoscere ogni tipo di sorgente, e consumi e oneri non hanno una riga sorgente con la descrizione | ✅ Tid 2026-12-07, come proposto |
| D-RD-4 | Quali note di riga viaggiano, e come | **Tutte le note di riga** della riga sorgente si copiano sulla riga nuova, col loro flag di stampa: la scelta di stamparle l'ha già fatta l'operatore. Fra documenti (preventivo → ordine → DDT, offerta → ordine/contratto, reso → DDT) le copiano le funzioni DB del §3.3. Verso la fattura le legge la pipeline dalla **provenienza** dell'attività e le scrive in `note_fatture`: le note non passano dalla commessa. Le note di **testata** non viaggiano: sono del documento | ✅ Tid 2026-12-07, come proposto. ⚠️ Messa in discussione dal §8 (A2, D-RD-14; B2: manca la revisione del preventivo) |
| D-RD-5 | Il flag «si stampa» | **Un solo significato**: `visibile` = la nota si stampa (a video si vede sempre, con un'icona se non si stampa). `solo_stampa` si ritira, dopo aver censito i lettori (V-3). In alternativa, si scrive il `COMMENT` delle due colonne e restano tutte e due | ✅ Tid 2026-12-07, come proposto |
| D-RD-6 | Contratti ed eccezioni d'offerta | **Sì a posizione e descrizione** anche lì: un'offerta e un contratto si stampano come gli altri documenti, e l'offerta passa la descrizione all'ordine e al contratto | ⚠️ **Riaperta** dal §8 (A1, D-RD-13): la premessa contraddice gestione-contratti §2.2 |
| D-RD-7 | Quando si può spostare una riga | **Solo quando le righe sono modificabili**, cioè sotto il lucchetto `a05` di oggi (bozza). Un documento emesso ha la sua stampa, e non si rinumera | ✅ Tid 2026-12-07, come proposto |
| D-RD-8 | Le note del reso | Una partizione `note_resi`, come gli altri documenti (un tipo di nota è una riga di `tipi_entita.csv` più la sua partizione) | ✅ Tid 2026-12-07, come proposto |
| D-RD-9 | Note di un documento emesso | Seguono il lucchetto delle righe: fuori bozza non si scrivono e non si cancellano. Chiude l'aperto di `manual/note.md` | ✅ Tid 2026-12-07, come proposto. ⚠️ Messa in discussione dal §8 (A4, D-RD-16) |

| D-RD-10 | Due attività dello stesso gruppo con descrizioni **diverse** | **La descrizione entra nella chiave di raggruppamento**: con descrizioni uguali le attività si fondono come oggi, con descrizioni diverse diventano due righe. L'alternativa, una descrizione scelta fra le altre, ne perde una senza dirlo | ✅ Tid 2026-12-07, come proposto |
| D-RD-11 | Le note di riga su una riga di fattura che raggruppa più attività | **Tutte le note delle righe sorgente** vanno sulla riga di fattura, nell'ordine delle attività e poi del loro `seq`; due note con lo stesso testo e la stessa posizione si scrivono una volta sola | ✅ Tid 2026-12-07, come proposto. ⚠️ Con la D-RD-10, messa in discussione dal §8 (A3, D-RD-15) |
| D-RD-12 | L'ordine delle righe in fattura | **Resta quello del 2026-08-31 (codice articolo)**: una fattura raccoglie più documenti, e ordinarla per sorgente spezzerebbe lo stesso articolo in punti diversi. Sulla fattura generata lo spostamento a mano **non c'è**: la rigenerazione di un lotto in bozza ricalcola `riga_nr` e cancellerebbe l'ordine scelto. La posizione scelta dall'operatore vale sui documenti che compone lui (preventivo, offerta, contratto, ordine, DDT, reso) | ✅ Tid 2026-12-07, come proposto |

Fuori perimetro, da dire in chiaro: nella **fattura elettronica** la nota di riga non ha un campo
suo. Se deve entrare nell'XML (riga descrittiva, `AltriDatiGestionali`) è una decisione a parte,
del tracciato. Qui la nota va nella stampa.

## 6. Giri

Nessun range ancora: il via e i numeri li dà Tid (fase 1).

* **Giro 1, struttura**: le colonne di D-RD-2, D-RD-3, D-RD-5, D-RD-6 e la partizione di D-RD-8.
  La conversione `ordine → riga_nr` riempie le righe esistenti con `row_number()` sull'ordinamento di
  oggi (`ordine NULLS LAST, id`) e poi aggiunge `NOT NULL` e l'indice univoco. Il DDL di partenza
  si prende dalla doc auto-generata o dal catalogo, non dagli YAML.
* **Giro 2, verbi e catena**: i tre building block (assegnazione di `riga_nr`, spostamento,
  appartenenza della nota alla testata) e le funzioni del §3.3. Lo spostamento rinumera in due
  passate (prima in negativo, poi la posizione finale) sotto `FOR UPDATE` della testata, così
  l'indice univoco resta com'è e non serve renderlo differibile.

## 7. Passo BE/FE (elenco chiuso, dopo il giro 2)

1. **Ritirare le quattro copie** di `MAX(riga_nr) + 1` (`ordini_repository`, `ddt_repository`,
   `resi_repository`, `pipeline_repository`): `riga_nr` lo assegna il DB.
2. **Spostare una riga**: un endpoint per documento che chiama il verbo, e a video le frecce su/giù
   (o il trascinamento) nella griglia delle righe, attive solo quando le righe sono modificabili.
3. **Note di riga a video**: sotto la riga a cui sono ancorate (`BEFORE` sopra, `AFTER` sotto),
   con creazione e modifica dal menu di riga, e il flag di stampa di D-RD-5. Le note sono esposte
   su tutti i documenti del perimetro (V-3).
4. **Descrizione modificabile** nel form di riga, a 200 caratteri, su tutti i documenti.
5. **Pipeline di fatturazione**: la descrizione dall'attività (D-RD-3) e nella chiave di
   raggruppamento (D-RD-10); la copia delle note di riga dalla provenienza (D-RD-4, D-RD-11).
   L'ordine delle righe secondo D-RD-12. ⚠️ Fino alla V-4 qui c'era «segue la sorgente»: ritirato
   (§3.6).
5-bis. **Reso**: la copia delle note di riga del DDT sulla riga del reso, come già fa con la
   descrizione (V-1). **Note**: le rotte per preventivi, contratti e fatture (V-3).
6. **Stampe**: righe per `riga_nr`, note di riga sopra e sotto secondo `posizione` e `seq`, solo
   quelle da stampare.
7. **Guide**: le sezioni applicative indicate al §4.

8. **Garanzie ritirate** (§9): censisci i lettori di `riga_nr` che contano sulla sua **stabilità**
   (ristampa fedele, storico, selezione a video, export), quelli della colonna `ordine` di
   preventivi, contratti ed eccezioni d'offerta, e chi scrive `preventivi_righe.descrizione` a
   NULL. Si fa all'arrivo del giro (`/arrivi-db`), prima di cominciare.

## 8. Analisi critica (2026-12-07)

Fatta sulla doc auto-generata e sulle guide; i due punti che chiedevano il catalogo (V-5, V-6)
sono verificati su dbdev e sullo scratch, stesso giorno (§8.2). Le decisioni le prende Tid: le proposte sono
scritte accanto, nessuna è presa.

### 8.1 Errori di modello

**A1 — La D-RD-6 parte da una premessa che la guida dei contratti smentisce.**
[gestione-contratti](../../../guide/gestione-contratti.md) §2.2: una riga di `contratti_righe`
«non è un "articolo da ordinare" come in un preventivo, ma un **modificatore** che sovrascrive o
integra il listino» (OVERRIDE, ESCLUSIONE, ADESIONE, AGGIUNTA). Vale lo stesso per
`offerte_commerciali_eccezioni`. Quindi «posizione e descrizione come gli altri documenti» non
regge sulla struttura:

* le righe dell'offerta che vengono dal listino **senza eccezione** non hanno una riga propria:
  niente posizione, niente descrizione, niente nota (la FK `fk_offnote_riga` punta
  all'eccezione);
* una ESCLUSIONE con `riga_nr` e `descrizione NOT NULL` è un articolo che in stampa non compare;
* `vendite.fn_offerta_righe_espanse` non ordina per `ordine`: una posizione sulle eccezioni
  non decide l'ordine dell'offerta espansa.

L'esito del §4 su gestione-contratti era «guida indietro»: con la D-RD-6 com'è scritta è
**lo sviluppo la contraddice**, cioè un cambio di modello. Anche gestione-listini «coerente perché
il brief non tocca `contratti_righe`» non era vero (§4, corretto).

**D-RD-13** — Dove sta la posizione (e la descrizione) di una riga dell'offerta espansa e del
contratto, se l'operatore la deve scegliere. Strade: (a) fuori perimetro, contratto e offerta
restano come oggi e la descrizione all'ordine viene dall'articolo o dall'eccezione; (b) la
posizione e la descrizione solo sulle eccezioni che diventano righe stampate (OVERRIDE,
ADESIONE, AGGIUNTA), non sulla ESCLUSIONE, e l'ordine dell'espansione le usa; (c) una struttura
di righe dell'offerta distinta dalle eccezioni. Proposta della sessione: nessuna finché non è
chiaro se l'offerta si stampa come elenco scelto dall'operatore o come listino filtrato.

**A2 — Le note verso la fattura usano la strada che la D-RD-3 ha scartato per la descrizione.**
La D-RD-3 rifiuta la (b) perché «la pipeline deve conoscere ogni tipo di sorgente»; la D-RD-4 fa
esattamente questo per le note (la pipeline BE le rilegge dalla provenienza). La stessa regola
(«arriva fino alla fattura») ha due meccanismi, uno nel DB e uno nel BE. La partizione
`note_attivita_fatturabili` (solo ancoraggio RIGA) esiste già ed è il ponte simmetrico al
prezzo e alla descrizione: scartata senza un argomento.

**D-RD-14** — Le note verso la fattura: (a) come la D-RD-4, la pipeline le legge dalla
provenienza; (b) si copiano sull'attività quando nasce (`note_attivita_fatturabili`) e la pipeline
le porta dall'attività alla riga di fattura. Proposta: (b), per coerenza con la D-RD-3.

**A3 — D-RD-10 e D-RD-11 non sono coerenti fra loro.** Due attività con descrizioni diverse
diventano due righe; due attività con la stessa descrizione e note **diverse** («lotto A»,
«lotto B») si fondono, e le note si accodano sulla riga unica: il legame fra nota e quantità
si perde.

**D-RD-15** — (a) le note di riga entrano nella chiave di raggruppamento, come la descrizione;
(b) la fusione resta e la perdita del legame è accettata, scritta nella guida. Proposta: (a).

**A4 — La D-RD-9 blocca anche le note che non si stampano.** Il motivo dichiarato è «la stampa di
un documento emesso non cambia»; con la D-RD-5 una nota non stampata non cambia la stampa.
Bloccarla vieta le annotazioni interne su un documento emesso. La D-RD-9 non dice nemmeno se il
lucchetto vale per le note di **testata**.

**D-RD-16** — Fuori bozza: (a) tutte le note bloccate (D-RD-9 com'è); (b) bloccate solo le note da
stampare, e il passaggio del flag verso «si stampa»; le interne restano libere. E le note di
testata: stesso trattamento delle note di riga, sì o no. Proposta: (b), testata compresa.

**A5 — Lo spostamento può fallire per un articolo spento.** ⚠️ **Smentita dalla V-5** (§8.2): i
trigger sono `UPDATE OF attivo, articolo_id`, e la doc auto-generata non mostra la lista delle
colonne. Il testo originale resta come vicolo cieco: la doc auto-generata non basta per dire su
quali UPDATE scatta un trigger. Testo originale: i trigger
`trg_*_righe_a10_articoli_require_attivo_ins_upd` scattano su **ogni** UPDATE (nella doc
auto-generata non hanno `WHEN`), e il corpo di `dbops.trgfn_child_requires_active_parent` non
salta quando la FK non cambia. Controesempio di struttura: ordine in bozza con una riga di un
articolo spento dopo l'inserimento; spostare una riga sopra di essa la rinumera, e la
rinumerazione risponde `E_ATTIVO_PADRE_NON_ATTIVO`. La rinumerazione in due passate raddoppia
anche gli UPDATE che attraversano audit, storico e gli altri trigger di riga.

**A5-bis — Lo stesso rischio, su un altro trigger: l'erogazione di contratti e offerte** (dalla
V-5). Su `contratti_righe` e `offerte_commerciali_eccezioni`,
`trgfn_righe_guard_erogazione_perimetro` scatta su **ogni** UPDATE e non guarda `OLD`: richiama
`script.fn_check_riga_erogazione`, che rilegge lo stato **di oggi** (l'utility del documento,
`config.listini_tipologie_utilities`, `vendite.fn_articolo_erogazioni` dell'articolo).
Controesempio di struttura: contratto in bozza, poi cambia la configurazione delle erogazioni
dell'articolo o le tipologie ammesse per l'utility; una riga scritta prima, mai toccata, non
supera più il controllo, e spostare una riga sopra di essa la rinumera e fallisce con
`E_RIGA_EROGAZIONE_FUORI_PERIMETRO`. Conta solo se la D-RD-13 dà la posizione a contratti e
offerte. Sulle altre righe (preventivi, ordini, DDT, resi) i trigger che scattano senza lista di
colonne o confrontano `OLD` (lucchetto, provenienza, pending, componenti, data di consegna con
`OLD`, padri esistenti con `OLD`) o controllano solo la riga stessa
(`trgfn_righe_guard_quantita_per_fonte`, `trgfn_ordini_righe_guard_onere_senza_data_consegna`).
Da sapere anche: su ordini e DDT `trgfn_storico_generic` scrive una riga di storico per ogni
UPDATE, quindi la rinumerazione in due passate ne scrive due per riga spostata.

**D-RD-17** — (riscritta dopo la V-5) Se la D-RD-13 dà la posizione a contratti e offerte:
(a) `trgfn_righe_guard_erogazione_perimetro` scatta solo sulle colonne che controlla
(`UPDATE OF articolo_id, tipo_eccezione, tipo_erogazione, fonte_quantita_attesa`), come i
trigger `a10` degli articoli; (b) resta com'è e lo spostamento fallisce finché la riga non viene
corretta. Proposta: (a), è il significato della regola («non si **scrive** una riga fuori
perimetro»). Indipendente dalla D-RD-13: lo storico della rinumerazione, (a) due righe per
spostamento accettate, (b) una passata sola con l'indice differibile. Proposta: (a).

### 8.2 Pezzi che mancano

**B1 — Manca la sezione «Garanzie ritirate»** (AGENTS.md §«Una garanzia ritirata si censisce»).
Aperta al §9, col censimento DB fatto il 2026-12-07 (passo 2-ter) e la richiesta al BE/FE al §7, riga 8.

**B2 — La D-RD-4 non nomina la revisione del preventivo.** `fn_crea_revisione_preventivo` copia
la descrizione (§3.3), ma non è nell'elenco delle tratte che copiano le note. Va nella decisione
insieme alla D-RD-14.

**B3 — Il ciclo di vita della posizione è scritto a metà.**

* La cancellazione di una riga lascia un buco (1, 2, 4): si compatta o no? Il messaggio
  «la riga N» lo rende visibile all'operatore.
* L'inserimento **in mezzo** non c'è: solo in coda più lo spostamento. Va detto.
* Il building block dell'assegnazione non dice il meccanismo (trigger `BEFORE INSERT`, verbo)
  né il lucchetto sulla testata: senza `FOR UPDATE` della testata ripete la collisione sull'indice
  univoco del §3.5.

**D-RD-18** — Buchi alla cancellazione: (a) restano; (b) il DB compatta sotto il lucchetto della
testata. Inserimento in mezzo: (a) no, coda + spostamento; (b) sì, con la posizione nel verbo.
Proposta: compattare (b) e inserimento in coda (a).

**B4 — Le note scritte a mano su una fattura in bozza.** ✅ Confermato dalla V-6: tutte le FK
`target_riga_id` delle partizioni di `vendite.note` sono `ON DELETE CASCADE`, anche
`fk_fatture_note_riga`. La rigenerazione di un lotto in bozza cancella in silenzio le note aggiunte a mano alla
fattura: la pipeline ricopia solo quelle delle sorgenti. La D-RD-12 tratta solo l'ordine.

**D-RD-19** — Sulla fattura generata le note di riga a mano: (a) non si scrivono, come lo
spostamento; (b) si scrivono e la rigenerazione le perde, dichiarato; (c) si scrivono sulle
sorgenti o sull'attività, non sulla fattura. Proposta: (a) o (c), da scegliere con la D-RD-14.

**B5 — S-A10 del magazzino: chi scrive il building block.** I due brief dicono «una volta sola»
ma nessuno dice chi lo costruisce: il magazzino lo rimanda a «quando nasce il verbo delle
note». **D-RD-20** — Lo costruisce questo brief (giro 2) e il magazzino lo aggancia, oppure il
contrario. Proposta: questo brief, che il verbo delle note lo usa per primo.

**Verifiche sul catalogo** (passo 2-bis):

* **V-5** ✅ 2026-12-07, dbdev e scratch uguali. I trigger `a10` degli articoli non hanno
  `WHEN`, ma sono tutti `UPDATE OF`: `attivo, articolo_id` su preventivi, contratti, ordini,
  DDT e resi; `articolo_id` e `kit_articolo_padre_id` sulle fatture. Un UPDATE del solo
  `riga_nr` non li fa scattare: **A5 smentita**. Il corpo vivo di
  `trgfn_child_requires_active_parent` non confronta `OLD`, ma con la lista delle colonne non
  serve. Allargata ai trigger di riga che scattano su ogni UPDATE: ne nasce l'A5-bis.
* **V-6** ✅ 2026-12-07, dbdev e scratch uguali. Le sette FK `target_riga_id` (preventivo,
  contratto, offerta → eccezioni, ordini, DDT, fatture, attività fatturabili) sono tutte
  `ON DELETE CASCADE` (`confdeltype = 'c'`): **B4 confermato**, e cancellare una riga cancella
  le sue note anche sugli altri documenti.

### 8.3 Punti minori

**D-RD-21** — raccoglie le scelte piccole, una riga ciascuna:

* **Il nome `visibile`.** Con la D-RD-5 vuol dire «si stampa»: il nome inganna chi legge.
  Proposta: rinominarlo (per esempio `in_stampa`); le rotture BE sono ammesse.
* **I lettori di `solo_stampa`.** La D-RD-5 dice «dopo aver censito i lettori (V-3)», ma la V-3 ha
  censito le rotte delle note, non i lettori della colonna: il censimento è da fare (DB nel
  giro 1, BE come richiesta al §7). Nella riga decisa è rimasta l'«alternativa»: da togliere
  quando Tid conferma.
* **D-RD-12, ordinamento.** Con la D-RD-10 due righe dello stesso articolo con descrizioni diverse
  hanno lo stesso codice: serve un secondo criterio deterministico (proposta: la descrizione, poi
  la prima attività del gruppo).
* **D-RD-2, `fatture_righe.kit_descrizione_padre`** è `varchar(150)`: si allinea a 200 o resta
  fuori, con il motivo.

Difetti di forma del brief (si correggono senza decisione, al prossimo giro sul brief):

* al §5 una riga vuota prima di D-RD-10 spezza la tabella: D-RD-10 … D-RD-12 non sono resi come
  tabella;
* la «D-RD-9-bis» del §4 non esiste al §5 (la guida delle righe del documento);
* il §6 dice «il via e i numeri li dà Tid (fase 1)»: è il passo 3;
* la riga «Riparte» ripete due volte «lo sviluppo non parte senza il via»;
* «Lavoro da committare: questo brief» era stantio (il brief era nel commit `1fc53f804`);
  aggiornato con questa analisi.

## 9. Garanzie ritirate (censimento DB fatto il 2026-12-07)

Censimento in tre sedi, su dbdev in sola lettura: `pg_depend` (viste, funzioni `BEGIN ATOMIC`),
i corpi PL/pgSQL (`pg_proc.prosrc`, che `pg_depend` non vede) e le liste di `INSERT` dei pgTAP.
Le funzioni `dbops.fn_pgtap_*` sono fixture: contano coi pgTAP. I numeri di file sono **fatti
datati** (2026-12-07), servono a dire dove lavorare, non a decidere.

| Oggetto | La proprietà che i lettori davano per scontata | Esito DB | Lettori BE/FE |
| --- | --- | --- | --- |
| `riga_nr` (ordini, DDT, fatture, resi) | assegnato all'inserimento, **non cambia più** | nessun lettore ne dipende (§9.1) | richiesta al §7, riga 8 |
| `ordine` (preventivi, contratti, eccezioni d'offerta) | la colonna esiste, ed è la chiave di ordinamento | **da adeguare nel giro 1**: 4 viste, 1 funzione `BEGIN ATOMIC`, 9 funzioni PL/pgSQL, 2 funzioni che la espongono nel `RETURNS`, 14 pgTAP (§9.2) | richiesta al §7, riga 8 |
| `resi_righe.descrizione` | ammette fino a 255 caratteri | **un lettore la tronca già oggi**; 2 viste e 1 funzione `BEGIN ATOMIC` bloccano il cambio di tipo (§9.3) | richiesta al §7, riga 8 |
| `preventivi_righe.descrizione` | ammette NULL (e allora vale quella dell'articolo) | 2 lettori leggono il NULL; 48 pgTAP scrivono righe senza descrizione (§9.4) | richiesta al §7, riga 8 |

### 9.1 `riga_nr` non è più stabile

Lettori: le 7 viste di `pg_depend` (`vw_{ordini,ddt}_righe_{dettaglio,iva_base}`,
`vw_fattura_righe_{esposte,lista}`, `vw_resi_righe_dettaglio`), `vendite.fn_situazione_merce_ordine`
e 29 funzioni PL/pgSQL (altre tre la nominano solo nei commenti: `fn_check_preventivo_emettibile`,
`trgfn_preventivi_guard_transizione`, `trgfn_ordini_guard_transizione`). Letti uno per uno, fanno quattro cose:

* **ordinano** (`ORDER BY riga_nr, id`): i `fn_check_*`, `fn_posta_ddt`, `fn_posta_reso`,
  `fn_genera_ddt_*`, `fn_chiudi/riapri_riconsegna_reso`, il plafond
  (`anagrafiche.fn_consuma_plafond_titolo_iva_righe`, `fn_restituisci_plafond_nota_credito`, sulle
  fatture, che non si spostano: D-RD-12). Vogliono la posizione di adesso: **non ne dipendono**;
* **dicono «la riga N»** in un messaggio (`fn_check_ddt_emittibile`, `fn_check_ddt_merce`,
  `fn_check_reso_merce`, `fn_check_fattura_emettibile`, `fn_check_ordine_confermabile`,
  `fn_check_ordine_riga_data_consegna_confermata`, `fn_check_ddt_riga_correggi_qta_evasa`, `fn_ddt_merce_da_movimentare`,
  `fn_reso_merce_da_rientrare` e sette trigger di guardia): leggono il numero nel momento del messaggio. **Non ne dipendono**;
* **numerano** un documento nuovo (`fn_genera_ddt_da_ordine`, `fn_genera_ddt_riconsegna`,
  `fn_genera_ordine_da_offerta`, `fn_push_preventivo_a_ordine`): scrivono, non leggono. Sono le
  copie che il building block di assegnazione assorbe (fase 3);
* **mostrano il numero di una riga di un altro documento**: `vendite.fn_documento_legami` (la
  riga dell'ordine, del preventivo, del reso da cui viene la riga). È l'unico lettore che
  incrocia due documenti. **Non ne dipende** per la D-RD-7: si sposta solo una riga in bozza, e
  il numero mostrato è quello di adesso anche se cambia.

Nessuna tabella conserva il `riga_nr` di un'altra (colonne `*riga_nr*` solo sulle righe stesse),
e i parametri `jsonb` dei verbi di generazione indicano le righe per `id`, non per numero.

### 9.2 La colonna `ordine` sparisce

Solo sulle tre tabelle del perimetro (`*_righe_componenti` restano fuori, §3.1).

* **Viste** (`pg_depend`, bloccano il `DROP COLUMN`): `vw_preventivi_righe_dettaglio`,
  `vw_preventivi_righe_smistabili_commessa`, `vw_preventivi_righe_smistabili_ordine`,
  `vw_preventivi_smistamento_righe`. Si ricreano nello stesso changeSet, con `riga_nr`.
* **Funzione `BEGIN ATOMIC`** (`pg_depend`, blocca il `DROP COLUMN`):
  `script.fn_check_offerta_kit_con_componenti` (`ORDER BY e.ordine, e.id`). Esito con la D-RD-13.
* **Funzioni PL/pgSQL**:
  * ordinano: `script.fn_check_preventivo_emettibile` (`ORDER BY pr.ordine NULLS LAST, pr.id`),
    `vendite.fn_crea_revisione_preventivo` (`ORDER BY pr.ordine, pr.id`),
    `vendite.fn_push_preventivo_a_ordine` (`row_number() OVER (ORDER BY v.ordine NULLS LAST, v.id)`):
    passano a `riga_nr`;
  * **usano `ordine` come numero di riga nei messaggi**: `script.fn_check_prezzi_autorizzati`
    (`r.ordine::integer AS k_riga`, e `e.ordine` sulle eccezioni). Con righe allo stesso `ordine`
    (il `DEFAULT` è 0, e la colonna ammette NULL) il messaggio dice lo stesso numero per righe diverse: è un difetto del modello di
    oggi, e `riga_nr` lo chiude;
  * copiano: `vendite.fn_crea_revisione_preventivo` (scrive `ordine` sulla revisione),
    `vendite.fn_crea_revisione_offerta` e `vendite.fn_push_offerta_a_contratto` (eccezione →
    eccezione, eccezione → riga di contratto). Esito con la D-RD-13;
  * **espongono** `ordine smallint` nel `RETURNS TABLE`: `vendite.fn_documento_righe_eccezione` e
    `vendite.fn_documento_righe_preview`. Cambia la firma del risultato: `DROP` + `CREATE`, e il BE
    che legge il campo è nella richiesta del §7, riga 8;
  * falsi positivi della ricerca, controllati: `fn_available_actions_*` e
    `trgfn_righe_default_erogazione_da_articolo` leggono l'`ordine` di altre tabelle (azioni,
    erogazioni); `fn_resolve_emittente_*` hanno un modo `'ordine'`; i `.ordine` di
    `fn_documento_righe_preview` e `fn_crea_revisione_preventivo` su `crc`, `occ`, `prc` sono dei
    componenti.
* **pgTAP**: 13 file scrivono `ordine` su `preventivi_righe`, uno su `contratti_righe`
  (`test-contratto-righe-lista-uom-riga-v1`), nessuno sulle eccezioni. Due lo usano anche per
  riconoscere le righe nelle asserzioni (`test-data-consegna-vs-data-documento-v1`,
  `test-fn-crea-revisione-preventivo-riga-completa-v1`): passano a `riga_nr`.

### 9.3 `resi_righe.descrizione` scende da 255 a 200

* ⚠️ **Controesempio di struttura, già oggi**: `vendite.fn_genera_ddt_riconsegna` copia la
  descrizione del reso (fino a 255) sulla riga del DDT di riconsegna (fino a 150). Una
  descrizione di reso oltre i 150 caratteri fa fallire la riconsegna con un errore di lunghezza,
  come il preventivo → ordine del §3.2. La D-RD-2 (tutte a 200) chiude anche questo.
* Bloccano il cambio di tipo (`pg_depend`): le viste `vw_resi_righe_dettaglio`,
  `vw_resi_da_riconsegnare` e la funzione `BEGIN ATOMIC` `vendite.fn_resi_da_accreditare`. Si
  ricreano nel changeSet; il comportamento di PG sulla funzione si prova con
  `scripts/prova_changeset.py`.
* La conversione deve dire che cosa fa di un valore oltre i 200 caratteri, che il modello oggi
  ammette (decisione del giro 1: troncare con un segno, o rifiutare la migrazione).
* Altri lettori: `vendite.fn_annulla_accredito_riga_reso` (non scrive descrizioni di riga),
  `dbops.fn_pgtap_crea_reso` (fixture). Nessun pgTAP scrive `resi_righe` direttamente.
* Lo stesso cambio di tipo (150 → 200) su ordini, DDT e fatture trova una vista ciascuno:
  `vw_ordini_righe_dettaglio`, `vw_ddt_righe_dettaglio`, `vw_fattura_righe_esposte`.

### 9.4 `preventivi_righe.descrizione` diventa `NOT NULL`

* Leggono il NULL: `vendite.fn_push_preventivo_a_ordine` (`COALESCE(v_riga.descrizione,
  articolo)`), che con la colonna `NOT NULL` perde il ramo e si semplifica, e
  `script.fn_check_preventivo_emettibile` (`COALESCE(v_riga_des, 'senza descrizione')` nel
  messaggio). `vendite.fn_crea_revisione_preventivo` copia il valore, NULL compreso.
* Le 4 viste di `pg_depend` la espongono: `NOT NULL` non le blocca.
* **Scrivono righe senza descrizione**: 48 pgTAP su 49 che inseriscono in `preventivi_righe`
  (fatto datato). Con `NOT NULL` e basta si rompono tutti.

### 9.5 Che cosa cambia per i giri (dal censimento)

* **Ordine dei giri.** La fase 2 mette `NOT NULL` su `riga_nr` (preventivi, contratti) e su
  `descrizione` (preventivi) nel giro 1, e il building block che li riempie quando la riga nasce
  senza nel giro 2. Fra i due giri ogni `INSERT` che non li scrive fallisce: pgTAP (§9.2, §9.4) e
  BE. Il default della descrizione (dall'articolo, come dice la D-RD-2) e l'assegnazione di
  `riga_nr` vanno **nello stesso giro** del `NOT NULL`, cioè nel giro 1, e come trigger `BEFORE
  INSERT` nel DB, non nel BE.
* **I changeSet del giro 1 ricreano viste e funzioni**: 4 viste e una funzione `BEGIN ATOMIC` per
  `ordine`, 2 viste e una funzione per la descrizione del reso, 3 viste per ordini, DDT e fatture.
  Il DDL si prende dalla doc auto-generata o dal catalogo.
* **Regressione**: i pgTAP che nominano `preventivi_righe`, `contratti_righe`,
  `offerte_commerciali_eccezioni`, `resi_righe` e le funzioni del §9.2, con
  `scripts/prova_changeset.py --pgtap`.
