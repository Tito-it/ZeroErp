# Brief DB — Le righe del documento: posizione, descrizione e note che viaggiano fino alla fattura

## ⏭️ Chi riparte — aggiornato al 2026-12-07

**Riparte: Tid, col via al giro 1 e il range dei changeSet (§6). Tutte le decisioni sono prese** (D-RD-1 … D-RD-12, 2026-12-07); lo sviluppo non parte senza il via. **Gli acquisti sono fuori perimetro dal 2026-12-07**: passati ad [analisi-simmetria-acquisti-vendite](analisi-simmetria-acquisti-vendite.md) §9-quater (Tid: «lo faremo dopo»). Verifiche V-1 … V-4 fatte il 2026-12-07 (§3.6). D-RD-2 … D-RD-9 decise da Tid il 2026-12-07 come proposto (§5); lo sviluppo non parte senza il suo via. Il brief nasce il 2026-12-07 da una
richiesta di Tid (§1), che ha dato il via al tema trasversale sui documenti lo stesso giorno. Il
censimento sul catalogo è fatto (§3). Nessuno sviluppo, nessun changeSet, nessun range.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 0 | sessione DB | ✅ 2026-12-07 Censimento: colonne, catena della descrizione, note, guide con esito | §3, §4 | — |
| 1 | Tid | ✅ 2026-12-07 Decisioni D-RD-2 … D-RD-9, come proposto | §5 | 0 |
| 1-bis | sessione DB | ✅ 2026-12-07 Verifiche V-1 … V-4 | §3.6 | 1 |
| 1-ter | Tid | ✅ 2026-12-07 D-RD-10 … D-RD-12, come proposto; gli acquisti passano all'analisi degli acquisti | §5, §3.6 | 1-bis |
| 3 | Tid | Il via al giro 1 e il range dei changeSet | §6 | 1-ter |
| 4 | sessione DB | Giro 1: la struttura | §6, fase 2 | 3 |
| 5 | sessione DB | Giro 2: i verbi e la catena | §6, fase 3 | 4 |
| 6 | team BE/FE | Il passo applicativo, in un passaggio solo | §7 | 5 |
| 7 | sessione DB | Guide nello stesso giro, poi l'archiviazione | §4, §6 fase 5 | 6 |

Decisioni aperte di Tid: il via al giro 1 e il range; la guida delle righe del documento (§4, fase 5). Lavoro da committare: questo brief.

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

**Fase 2 — Giro DB 1: la struttura** (dopo il via e il range)
- [ ] `riga_nr` su preventivi, contratti e (secondo D-RD-6) eccezioni d'offerta, al posto di `ordine`
- [ ] `descrizione` alla lunghezza di D-RD-2, `NOT NULL`, su tutte le righe di vendita (gli acquisti: §9-quater dell'analisi)
- [ ] `descrizione` sulle tratte che non la hanno (D-RD-3, D-RD-6)
- [ ] I flag di stampa delle note (D-RD-5); la partizione delle note del reso (D-RD-8)

**Fase 3 — Giro DB 2: i verbi e la catena**
- [ ] Building block: `riga_nr` assegnato dal DB quando la riga nasce senza (ritira le quattro copie BE, §3.5)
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
| [gestione-contratti](../../../guide/gestione-contratti.md) | **guida indietro** se D-RD-6 aggiunge descrizione e posizione al contratto; altrimenti coerente |
| [gestione-listini](../../../guide/gestione-listini.md) | **coerente**: cita `contratti_righe` per i prezzi, che il brief non tocca |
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
| D-RD-4 | Quali note di riga viaggiano, e come | **Tutte le note di riga** della riga sorgente si copiano sulla riga nuova, col loro flag di stampa: la scelta di stamparle l'ha già fatta l'operatore. Fra documenti (preventivo → ordine → DDT, offerta → ordine/contratto, reso → DDT) le copiano le funzioni DB del §3.3. Verso la fattura le legge la pipeline dalla **provenienza** dell'attività e le scrive in `note_fatture`: le note non passano dalla commessa. Le note di **testata** non viaggiano: sono del documento | ✅ Tid 2026-12-07, come proposto |
| D-RD-5 | Il flag «si stampa» | **Un solo significato**: `visibile` = la nota si stampa (a video si vede sempre, con un'icona se non si stampa). `solo_stampa` si ritira, dopo aver censito i lettori (V-3). In alternativa, si scrive il `COMMENT` delle due colonne e restano tutte e due | ✅ Tid 2026-12-07, come proposto |
| D-RD-6 | Contratti ed eccezioni d'offerta | **Sì a posizione e descrizione** anche lì: un'offerta e un contratto si stampano come gli altri documenti, e l'offerta passa la descrizione all'ordine e al contratto | ✅ Tid 2026-12-07, come proposto |
| D-RD-7 | Quando si può spostare una riga | **Solo quando le righe sono modificabili**, cioè sotto il lucchetto `a05` di oggi (bozza). Un documento emesso ha la sua stampa, e non si rinumera | ✅ Tid 2026-12-07, come proposto |
| D-RD-8 | Le note del reso | Una partizione `note_resi`, come gli altri documenti (un tipo di nota è una riga di `tipi_entita.csv` più la sua partizione) | ✅ Tid 2026-12-07, come proposto |
| D-RD-9 | Note di un documento emesso | Seguono il lucchetto delle righe: fuori bozza non si scrivono e non si cancellano. Chiude l'aperto di `manual/note.md` | ✅ Tid 2026-12-07, come proposto |

| D-RD-10 | Due attività dello stesso gruppo con descrizioni **diverse** | **La descrizione entra nella chiave di raggruppamento**: con descrizioni uguali le attività si fondono come oggi, con descrizioni diverse diventano due righe. L'alternativa, una descrizione scelta fra le altre, ne perde una senza dirlo | ✅ Tid 2026-12-07, come proposto |
| D-RD-11 | Le note di riga su una riga di fattura che raggruppa più attività | **Tutte le note delle righe sorgente** vanno sulla riga di fattura, nell'ordine delle attività e poi del loro `seq`; due note con lo stesso testo e la stessa posizione si scrivono una volta sola | ✅ Tid 2026-12-07, come proposto |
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
