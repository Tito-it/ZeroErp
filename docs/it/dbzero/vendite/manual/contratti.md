## 📘 Documentazione Concettuale – Tabella `vendite.contratti`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) — le eccezioni del contratto rispetto al listino
> * [vendite.contratti_utilities](/dbzero/vendite/tabelle/contratti_utilities) — la scheda di fornitura
> * [vendite.contratti_indirizzi](/dbzero/vendite/tabelle/contratti_indirizzi) — gli indirizzi
> * [vendite.note_contratto](/dbzero/vendite/tabelle/note_contratto) — le note del contratto
> * [vendite.offerte_commerciali](/dbzero/vendite/tabelle/offerte_commerciali) — l'offerta da cui il contratto può nascere
> * [vendite.fatture_atti](/dbzero/vendite/tabelle/fatture_atti) — il posto dei riferimenti dell'atto in fattura
> * [anagrafiche.istanze_utilities](/dbzero/anagrafiche/tabelle/istanze_utilities) — il punto di fornitura
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — l'intestatario economico
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — il cliente
> * [config.utilities](/dbzero/config/tabelle/utilities) — il dominio tecnico
> * [config.stati_doc_contratti](/dbzero/config/tabelle/stati_doc_contratti) — il vocabolario degli stati
> * [config.transizioni_stati_contratti](/dbzero/config/tabelle/transizioni_stati_contratti) — la matrice dei passaggi
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — il catalogo dei tipi di documento d'origine
>
> Approfondimento funzioni:
>
> * [vendite.fn_create_contratto](/dbzero/vendite/funzioni/fn_create_contratto) — la nascita a mano
> * [vendite.fn_push_offerta_a_contratto](/dbzero/vendite/funzioni/fn_push_offerta_a_contratto) — il contratto che nasce da un'offerta
> * [vendite.fn_cambia_stato_contratto](/dbzero/vendite/funzioni/fn_cambia_stato_contratto) — il verbo di stato
> * [vendite.fn_annulla_contratto](/dbzero/vendite/funzioni/fn_annulla_contratto) — l'annullo di una bozza
> * [vendite.fn_cessa_contratto](/dbzero/vendite/funzioni/fn_cessa_contratto) — la cessazione con la sua data
> * [vendite.fn_cessa_contratti_scaduti](/dbzero/vendite/funzioni/fn_cessa_contratti_scaduti) — la cessazione alla scadenza
> * [vendite.trgfn_contratti_guard_transizione_stato](/dbzero/vendite/funzioni/trgfn_contratti_guard_transizione_stato) — le condizioni dei passaggi
> * [vendite.trgfn_contratti_freeze_listino_versione](/dbzero/vendite/funzioni/trgfn_contratti_freeze_listino_versione) — il listino all'attivazione
> * [vendite.trgfn_doc_testata_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_testata_lock_fuori_bozza) — che cosa della testata si cambia fuori bozza
> * [vendite.trgfn_doc_guard_delete_solo_bozza](/dbzero/vendite/funzioni/trgfn_doc_guard_delete_solo_bozza) — si cancella solo la bozza vuota
> * [vendite.fn_get_contratto_attivo](/dbzero/vendite/funzioni/fn_get_contratto_attivo) — quale contratto vale per una fornitura
> * [vendite.fn_contratti_addebiti_maturati_con_provenienza](/dbzero/vendite/funzioni/fn_contratti_addebiti_maturati_con_provenienza) — che cosa il contratto addebita
> * [script.trgfn_guard_sorgente](/dbzero/script/funzioni/trgfn_guard_sorgente) — il guard unico della provenienza
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — il contratto dalla bozza alla cessazione
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — verbi, stati e legami comuni a tutti i documenti
> * [Generazione di un cliente](/guide/generazione-cliente) — da dove arrivano billing account e istanza
> * [Gestione delle istanze utility](/guide/gestione-delle-istanze-utility) — l'istanza a cui il contratto si lega
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — il modello della provenienza
> * [Linee guida SQL](/linee-guida-sql) — il ciclo di stato con la finestra di validità (§7c)

---

### 🎯 Scopo Principale

La testata del contratto commerciale: l'accordo che lega un billing account a una fornitura (istanza e utility), con un ambito, un periodo di validità e uno stato.

Da qui dipendono le righe, la scheda di fornitura, gli indirizzi e le note del contratto, e da qui parte il giro che porta in commessa le una
tantum e i canoni. Il contratto è anche il primo posto in cui si cerca il prezzo di ciò che il cliente compra.

---

### A chi e a che cosa si riferisce

* **Billing account**: l'intestatario economico.
* **Istanza utility**: il punto di fornitura.
* **Utility**: il dominio tecnico (gas, energia, commercio).

I tre vanno d'accordo per vincolo: la terna dev'essere quella del billing account. Il cliente non è scritto sul contratto: si ricava dal billing account e
dall'istanza.

Azienda emittente e utility si scelgono alla creazione e non si cambiano più, nemmeno in bozza (`E_DOC_EMITTENTE_IMMUTABILE`, `E_DOC_UTILITY_IMMUTABILE`).
Billing account e istanza si possono cambiare in bozza: indirizzi d'anagrafica e scheda di fornitura seguono allora il cliente nuovo.

---

### Numero, uid e data

* Il **numero** lo dà il generatore dei codici quando chi crea non lo indica, e poi non si cambia (`E_CODICE_NON_MODIFICABILE`).
* L'**uid** serve alle integrazioni e compone la chiave delle righe che il contratto manda in commessa.
* La **data** del documento, se non indicata, è il giorno di oggi dell'azienda. Si cambia solo in bozza.

---

### Periodo e sovrapposizioni

Il contratto vale da `valido_dal` a `valido_al`, ultimo giorno **compreso**; senza `valido_al` è aperto. L'**ambito** separa accordi diversi sulla stessa
fornitura; se non si indica è `COMMODITY`.

Due contratti dello stesso billing account, istanza, utility e ambito non possono valere insieme: lo garantisce il vincolo `ex_contratti_no_overlap`. Conta solo
chi è **vincolante**, cioè né annullato né in bozza (`partecipa_overlap_snapshot`): una bozza può sovrapporsi a un contratto in corso, e un contratto cessato
continua a occupare il suo periodo. Il conflitto si scopre quindi all'attivazione, che lo dice col numero dell'altro contratto
(`E_CONTRATTO_OVERLAP_ESISTENTE`).

⭐ Un vincolo non può leggere un'altra tabella: per questo la riga porta una copia di che cosa il suo stato significa (`is_abortito_snapshot`,
`is_draft_snapshot`), che un trigger tiene allineata a ogni scrittura, anche se qualcuno la scrive a mano. Dalla stessa copia dipende l'indice che ammette un
solo contratto vivo per offerta. È un vincolo di esclusione e non un unico temporale, perché il secondo non ammette una condizione parziale.

---

### Da quale documento nasce: l'offerta

Un contratto può nascere da un'offerta commerciale, e lo dichiara con le colonne della provenienza: il tipo (`OFFERTA_COMMERCIALE`) e la chiave dell'offerta, che
si riconosce dall'uid. Un contratto nato da solo le ha tutte vuote. Le scrive il passaggio dall'offerta; il guard della provenienza verifica che l'offerta
esista e ne blocca la cancellazione finché un contratto la cita.

* ⭐ Un'offerta genera al più un contratto vivo (`uq_contratti_sorgente_offerta`): quello annullato conserva la provenienza ma non conta.
* Fuori bozza la provenienza è ferma (`E_DOC_SORGENTE_FUORI_BOZZA`).

`parent_contratto_id` collega invece un contratto al precedente (rinnovo, subentro, variante). È facoltativo, si scrive in bozza e non lo compila
nessun automatismo.

---

### Con listino o senza: la forma la dicono i dati

Il contratto è uno solo. La sua forma deriva da ciò che è compilato, e l'operatore non sceglie una modalità:

| Forma | Quando | Che cosa comporta |
| --- | --- | --- |
| Con listino | `listino_id` è indicato | le righe sono le eccezioni al listino; la variazione globale è facoltativa |
| Senza listino (negoziato puro) | `listino_id` è vuoto | per attivarlo serve almeno un'AGGIUNTA col suo prezzo |

Le righe (`vendite.contratti_righe`) non ricopiano il listino: dicono solo in che cosa il contratto se ne scosta.

| Tipo di riga | Significato | Prezzo sulla riga |
| --- | --- | --- |
| `OVERRIDE` | prezzo del cliente per un articolo del listino | sì |
| `ESCLUSIONE` | articolo del listino che non si vende a questo cliente | no |
| `AGGIUNTA` | articolo fuori listino | sì |
| `ADESIONE` | articolo del listino che il cliente prende, al prezzo del listino | no |

La **variazione globale** si applica ai prezzi del listino ed è una percentuale o un valore fisso. Il listino dev'essere della stessa utility e della stessa
azienda del contratto (`E_DOC_LISTINO_UTILITY_DIVERSA`, `E_DOC_LISTINO_EMITTENTE_DIVERSO`); il controllo scatta alla nascita e quando uno dei tre cambia, e i
contratti già scritti non si rigiudicano. La tendina del form legge la stessa regola. In bozza il listino non si cambia sotto righe già caricate
(`E_DOC_LISTINO_CAMBIO_CON_RIGHE`) e non si toglie finché ci sono eccezioni che ne dipendono (`E_DOC_LISTINO_RIMOZIONE_CON_ECCEZIONI`).

---

### ⭐ Il contratto segue il listino, salvo i prezzi bloccati

Di norma il contratto non porta una versione di listino: ogni periodo prende quella in vigore al suo primo giorno. Con i **prezzi bloccati**
(`listino_versione_bloccata`) ne tiene una sola, `listino_versione_id`, per tutta la durata: la fissa l'attivazione, o arriva dall'offerta che il cliente ha
firmato.

Senza la scelta la versione resta vuota, e una versione scritta lo stesso si toglie da sola. Se in bozza cambia il listino, la versione di quello vecchio si
toglie anche a prezzi bloccati. La scelta vuole un listino, e fuori bozza non si cambia.

---

### Categoria del cliente e valuta: fotografate alla nascita

* La **categoria** viene dal billing account quando il contratto nasce, e poi è del contratto: una riclassificazione successiva del cliente non la tocca. In
  bozza si può cambiare.
* La **valuta**, se chi crea non la indica, la dà `vendite.fn_get_valuta_id`: quella del billing account, poi dell'azienda, poi del gestore. Se nessuno ne ha una
  il contratto non nasce (`E_CONFIG_MANCANTE`).

---

### Gli stati, e chi li scrive

Un contratto **nasce sempre in bozza**: uno stato diverso alla nascita è rifiutato (`E_DOC_STATO_INIZIALE_NON_VALIDO`). Poi lo stato lo scrivono solo i verbi;
un aggiornamento diretto della colonna è rifiutato (`E_DOC_STATO_SOLO_DAL_VERBO`).

| Da | A | Chi lo chiede | Condizioni |
| --- | --- | --- | --- |
| DRAFT | ATTIVO | l'operatore, con l'azione `emetti_contratto` | listino coi prezzi, prezzi autorizzati, indirizzi del cliente, righe ammesse, nessun contratto vincolante sovrapposto |
| DRAFT | ANNULLATO | l'operatore | conferma dei legami; nessuna riga già emessa |
| ATTIVO | CESSATO | l'operatore con `emetti_contratto`, o la scadenza | la data di fine c'è ed è arrivata |

Ogni altro passaggio è rifiutato (`E_CONTRATTO_STATO_TRANSIZIONE_INVALIDA`): una bozza si annulla e non si cessa, un contratto attivo si cessa e non si annulla,
da CESSATO e ANNULLATO non si esce. Chiedere lo stato che il contratto ha già è un errore suo (`E_DOC_GIA_NELLO_STATO`).

I passaggi li dice la matrice di configurazione, e che cosa uno stato **significa** (bozza, attivo, cessato, annullato) lo dicono le colonne del vocabolario, non
il codice.

---

### Come si cessa

* **A mano**, con la data di fine. Oggi: il contratto è cessato subito. Futura: cessazione **programmata**, si scrive solo la data e il contratto resta attivo.
  Passata: rifiutata (`E_CONTRATTO_VALIDO_AL_RETROATTIVO`).
* **Alla scadenza**: la chiusura per scadenze cessa i contratti attivi la cui data di fine è prima di oggi. L'ultimo giorno è compreso, quindi un contratto che
  finisce oggi passa a cessato domani.

Finché il contratto è attivo la data si può ancora spostare o togliere. Se un canone anticipato è già stato addebitato oltre la data nuova, il giro successivo
storna o riaddebita la differenza.

---

### Date e stato: chi comanda

Per i canoni e per le sovrapposizioni comandano le **date**: un contratto cessato genera ancora i periodi dovuti fino alla sua fine, e occupa ancora il suo
periodo. Se la chiusura per scadenze tarda, un contratto finito non vale comunque per i giorni dopo la fine.

La ricerca del contratto per il prezzo e per l'aliquota chiede invece tutte e due le cose, la data dentro il periodo e lo stato attivo **di adesso**: vedi più
sotto.

---

### Che cosa si cambia fuori bozza

* **Fermi** da quando il contratto esce dalla bozza: data e valuta, cliente, condizioni (listino, versione, prezzi bloccati, variazione, ambito, inizio, regole
  del canone, categoria, contratto precedente) e provenienza.
* **Ancora modificabili in ATTIVO**: data di fine, CIG, CUP, codice commessa e `meta`. In CESSATO e ANNULLATO si fermano anche questi (`E_DOC_CHIUSO`).
* **Righe, componenti, indirizzi e scheda di fornitura** si toccano solo in bozza.
* La scadenza di un contratto di un'azienda ritirata si può accorciare, non allungare.

---

### ⛔ Si cancella solo la bozza vuota

Un contratto si cancella solo nello stato in cui nasce, senza righe attive e senza contratti che lo dichiarano come precedente (`E_DELETE_DOC_NON_BOZZA`,
`E_DELETE_DOC_CON_RIGHE`, `E_DELETE_CONTRATTO_CON_SUCCESSIVI`). È la stessa regola delle altre testate di vendita.

---

### I riferimenti dell'atto: CIG, CUP e codice commessa

Dicono da quale atto il contratto nasce: la gara, il progetto d'investimento, e il riferimento di commessa o convenzione che il cliente vuole vedere in fattura.

* ⭐ **Vanno insieme**: nella fattura elettronica stanno nello stesso blocco e nominano lo stesso atto. Separarli vorrebbe dire comporre quel blocco da due
  tabelle con due cicli di vita.
* ⛔ **Non stanno sul cliente**: il cliente è per fornitura, mentre un CIG identifica una gara. Una pubblica amministrazione con tre contratti ha tre CIG, e su
  una riga per fornitura non ci starebbero.
* ⭐ In fattura il livello giusto è la **riga**: una fattura può mescolare righe di contratti diversi, e un campo di testata dovrebbe sceglierne uno solo.
* Negli accordi quadro ogni ordine attuativo può avere un CIG derivato dal «padre»: gli ordini oggi non hanno un posto per scriverlo.

---

### La corsia di fatturazione

`fatturazione_immediata` dice se gli addebiti del contratto si fatturano subito o nel giro differito, come per gli altri documenti che vanno in commessa.

| Valore | Corsia | La fattura arriva a |
| --- | --- | --- |
| vero | immediata (lotto `GIORNALIERO`) | `DEFINITIVA`, con il numero |
| falso (il default) | differita (lotto `MASSIVO`) | `EMESSA`: la numerazione è un atto separato |

**Si stabilisce prima del push.** Il valore passa alla commessa ed entra nella chiave con cui la commessa si sceglie; finché il contratto ha una commessa viva la modifica è
respinta (`E_FATT_IMMEDIATA_NON_MODIFICABILE`). Chi cambia idea dopo usa l'emissione mirata per gruppo fatturabile.

⚠️ Non governa il blocco del prezzo: l'accoppiamento fra i due esiste solo sul preventivo, e qui vanno tenuti indipendenti.

---

### La scheda di fornitura e `meta`

I dati tecnici della fornitura (classe d'utenza, tipo d'uso, parametri) non stanno in testata: stanno nella scheda `vendite.contratti_utilities`, che nasce
dall'anagrafica e in bozza segue il contatore.

`meta` è per le estensioni specifiche (clausole, livelli di servizio, parametri di calcolo), mai per duplicare dati che hanno una colonna.

---

### ⚠️ Che cosa oggi non copre

* **La valuta dell'offerta non arriva al contratto.** Il passaggio dall'offerta non la copia, e il contratto la ricalcola da capo: se l'offerta ne aveva una
  diversa dal default, gli importi restano e la moneta cambia, senza un errore (OC-1).
* **Un contratto cessato non dà più prezzo né tipo d'uso**, nemmeno a un documento datato quando era in vigore: la ricerca chiede che sia attivo adesso (OC-4).
* **La successione dall'offerta accorcia subito il contratto in corso**, prima che il nuovo sia attivo. Se la bozza nuova si annulla, la fine scritta sul vecchio
  resta, e niente lo segnala (OC-5).
* **Un'una tantum si perde** se il contratto finisce o si cessa prima che passi il giro degli addebiti (OC-3).
* **Una bozza vuota che ha la scheda di fornitura non si cancella**: la regola della bozza vuota la ammette, ma la chiave esterna della scheda
  ferma la cancellazione con un errore del database.
* **CIG, CUP e codice commessa non arrivano in fattura.** Il posto c'è (`vendite.fatture_atti`), ma oggi né il database né il backend lo riempiono.

---

### Storico

La tabella non tiene uno storico delle versioni. Chi ha scritto e quando lo dicono le colonne di audit.

---

### Test

* `db/pgtap/vendite/test-contratto-al-modello-v1.sql` — i verbi, la porta sullo stato, la cessazione.
* `db/pgtap/vendite/test-contratto-stati-dal-vocabolario-v1.sql` — le regole seguono le marche del vocabolario.
* `db/pgtap/vendite/test-contratto-attiva-spento-se-sovrapposto-v1.sql` — la sovrapposizione all'attivazione.
* `db/pgtap/vendite/test-contratto-prezzi-bloccati-v1.sql` e `test-contratto-segue-listino-v1.sql` — la versione di listino.
* `db/pgtap/vendite/test-testata-dopo-emissione-rdb-v1.sql` — che cosa si cambia fuori bozza.
* `db/pgtap/vendite/test-delete-testate-solo-bozza-vuota-v1.sql` — la cancellazione.

---

### Note di migrazione

* 2026-05-15 — un modello unico prende il posto delle modalità di prezzo A, B e C (brief-db-refactor-contratti-completo).
* 2026-05-29 — arriva la valuta, fotografata alla nascita.
* 2026-06-02 — le bozze escono dal vincolo di sovrapposizione.
* 2026-07-27 — arriva `fatturazione_immediata`: prima solo un preventivo poteva essere fatturato subito (brief-db-emissione-fattura-per-documento-sorgente).
* 2026-08-29 — CIG, CUP e codice commessa passano dal cliente al contratto (brief-db-be-iva-risolutore-e-regime-cliente).
* 2026-09-22 e 2026-10-10 — i lock dedicati di righe e testata lasciano il posto ai building block comuni (brief-db-testata-dopo-emissione).
* 2026-10-31 — arrivano i verbi della cessazione.
* 2026-11-07 — la provenienza passa al modello comune: si ritira la colonna `offerta_id` con la sua unicità, e la cancellazione passa sotto la regola della
  bozza vuota (brief-db-sorgente-documento-e-riga).
* 2026-12-17 — il contratto segue il listino e arriva la scelta dei prezzi bloccati. La versione scritta sui contratti attivati prima è stata tolta
  (brief-db-listino-versione-chiusa-dalle-date).

---

{% include-markdown "signature-core.md" %}
