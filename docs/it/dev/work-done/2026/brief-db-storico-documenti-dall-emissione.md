# Brief DB — Lo storico dei documenti parte dall'emissione

## ⏭️ Chi riparte — aggiornato al 2026-12-02

**✅ Chiuso il 2026-12-02.** Riparte: nessuno. Il giro è applicato su dbdev ed è in `Tito-dev` (PR #330); il
censimento del team BE/FE è fatto: nessun lettore applicativo dipende dalle garanzie ritirate, e non torna
nessuna richiesta al DB (§6.1). Il residuo è una parte dello sviluppo `acquisti` (D-E-2, §4): ordini e DDT
d'acquisto tornano in classe `E` quando il cantiere li porta nel modello del documento; lo cita
`PROJECT_CONTEXT.md` nel cantiere `acquisti`. Nasce alla chiusura di
[brief-db-storico-scrivibile-dall-app](brief-db-storico-scrivibile-dall-app.md) (giro 3, §5.3 e
R-5 di §5.8), per decisione di Tid del 2026-12-01.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | ✅ D-E-0: l'ok al tema (2026-12-01) | §4 | — |
| 2 | team DB | ✅ L'analisi: il fatto della fattura, i vocabolari, le righe, il censimento lato DB, le guide (2026-12-01) | §3-bis | — |
| 3 | Tid | ✅ D-E-1 … D-E-6 (2026-12-01; D-E-2 per `acquisti` lo stesso giorno) | §4 | 2 |
| 4 | team DB | ✅ L'analisi critica: la riga orfana, il ritorno in bozza delle righe, la lettura alla data (2026-12-01) | §3-ter | 3 |
| 5 | Tid | ✅ D-E-7, D-E-8 (2026-12-01); D-E-9 (a), D-E-10 (a) (2026-12-02) | §4 | 4 |
| 6 | team DB | ✅ Il giro: changeSet `20261201-31` … `-34`, CSV del registro, pgTAP, prova sullo scratch; guida e note senza i «non ancora» (2026-12-02) | §5.1 | 5 |
| 7 | Tid | ✅ Apply, pgTAP col runner, doc rigenerata (2026-12-02); ✅ commit «DB: lo storico dei documenti parte dall'emissione» (sessione DB); ✅ push e PR #330, in `Tito-dev` | — | 6 |
| 8 | team BE/FE | ✅ Il censimento dei lettori applicativi: nessuno dipende, nessuna richiesta al DB (2026-12-02) | §6.1 | 7 |
| 9 | team BE/FE | ✅ Archiviazione in `work-done/`, su richiesta di Tid (2026-12-02) | — | 7, 8 |

**Decisioni aperte di Tid:** nessuna.
**Da committare:** l'esito del censimento BE/FE (§6.1) e l'archiviazione, sul branch `dev/backend-tid`.

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-01. **A chi:** Tid e team DB.
>
> **Brief vicini verificati** (2026-12-01, ricerca su `storico`, `trgfn_storico_generic`, `storicizz` in
> `work-in-progress/`):
> * [brief-db-storico-continuo-versioni-e-tabelle](brief-db-storico-continuo-versioni-e-tabelle.md): il fratello,
>   nato insieme. Tocca lo stesso trigger (`script.trgfn_storico_generic`) per un'altra regola, «niente versione se
>   la riga non cambia». I due giri riscrivono la stessa funzione: chi parte secondo riparte dal corpo vivo del
>   primo, e l'ordine lo dice Tid. ⚠️ Dall'analisi critica del fratello (2026-12-01, §7.4 e §7.2): chi parte primo
>   scrive **una sola sezione di decisione** «si scrive una versione?», dopo i controlli del proprietario e del
>   registro e prima dello scope, e R-5 vi aggiunge un motivo. La regola di R-5 vale solo se nessun `BEFORE UPDATE`
>   modifica `NEW` dopo lo storico: il presidio lo porta il blocco A2 del giro del fratello. ⚠️ Superato il 2026-12-01: il fratello ha un giro C che porta lo storico ad `AFTER` (F-1 **b**, Tid); questo brief parte dopo quel giro, dal corpo vivo `AFTER`.
> * `integrazione-ai-sviluppo-v2`: un campo `ai_initiated` nelle tabelle `storico.*`, sviluppo futuro. Stesse
>   tabelle, altro tema.
> * Nessun altro brief aperto parla dello storico dei documenti.
>
> **Guide verificate**: ⚠️ la tabella qui sotto è l'esito preliminare dell'apertura; quello dell'analisi
> (`guide_coinvolte.py --oggetti`, 13 oggetti, 2026-12-01) è al §3-bis.6.
>
> Esito **preliminare** dell'apertura (`scripts/guide_coinvolte.py --oggetti`, 12 oggetti, 2026-12-01):
>
> | Guida o nota | Esito |
> | --- | --- |
> | `storicizzazione-tabelle` | **indietro**, ed è lo scopo del giro: dice «finché il trigger non legge la classe, le tabelle `E` si storicizzano come le `C`, bozza compresa». Si riscrive nel giro |
> | nota `dbzero/storico/_tabelle-storico` | **indietro** sullo stesso punto, si riscrive nel giro |
> | `modello-documento-di-vendita` | da rileggere: descrive `script.fn_doc_stato_modello`, che il giro usa e forse estende (D-E-2) |
> | `documenti-e-stampe`, nota `dbzero/acquisti/_dominio-acquisti` | da rileggere: le versioni dei template e i documenti d'acquisto entrano in classe E |
> | `automazione-db`, `audit-e-tracciabilita` | da rileggere: nominano il trigger e il registro |
> | `architettura-multi-face-auth`, `architettura-permessi-e-autorizzazioni`, `fatturazione`, `gestione-dei-pagamenti`, `integrazione-ai`, `sorgente-polimorfa`, `catasto-delle-istanze`, `generazione-cliente`, `gestione-degli-indirizzi`, `presidi-e-registri-del-debito` | trovate per tabella; nessuna frase sullo storico dei documenti: **coerenti** per assenza, da confermare |

## 0. Il piano da percorrere

**Le decisioni**
- [x] D-E-0: l'ok al tema (Tid, 2026-12-01)
- [x] Il fatto della fattura: che cosa la pipeline riscrive su una fattura `EMESSA` di un lotto non definitivo (§3-bis.1, 2026-12-01)
- [x] I vocabolari, stato per stato, e le righe nella cancellazione a cascata (§3-bis.2 … .4, 2026-12-01)
- [x] D-E-1, D-E-3 … D-E-6, D-E-2 per magazzino e template (Tid, 2026-12-01)
- [x] D-E-2 per `acquisti`: nel cantiere `acquisti` (Tid, 2026-12-01)
- [x] L'analisi critica (§3-ter, 2026-12-01)
- [x] D-E-7: la riga orfana si scrive se l'archivio del padre si chiude con una cancellazione (Tid, 2026-12-01)
- [x] D-E-8: la testata che entra o esce dall'emissione apre o chiude le versioni delle sue righe (Tid, 2026-12-01)
- [x] D-E-9 (a): il giro cancella le versioni dei documenti oggi non emessi (Tid, 2026-12-02)
- [x] D-E-10 (a): per una tabella `E` la lettura alla data non ripiega sulla riga di oggi (Tid, 2026-12-02)
- [x] La guida del concetto «riga → testata» e del blocco fuori bozza: guida `modello-documento-di-vendita` §7 (2026-12-02)

**Il giro**
- [x] Il censimento dei lettori lato DB della garanzia che si ritira (§6, 2026-12-01)
- [x] La richiesta al BE/FE e il suo esito (§6.1, 2026-12-02: nessun lettore dipende)
- [x] Il via di Tid e il range dei changeSet: dal `20261201-31` (2026-12-02)
- [x] I pgTAP rossi sui casi di R-5 e del §3-ter (`storico/test-storico-dall-emissione-v1`, 22 test, rosso senza i changeSet, 2026-12-02)
- [x] ChangeSet e prova sullo scratch: `-31` … `-34` e il CSV simulato, 22/22; quindici pgTAP vicini invariati (§5.1, 2026-12-02)
- [x] Guida `storicizzazione-tabelle`, note `_tabelle-storico` e `magazzino/_documenti-interni` sulla regola decisa, con «il trigger non la applica ancora» (2026-12-01; cita anche `magazzino.inventari`, l'orfano del §3-bis.6)
- [x] Guida e note riallineate a ciò che il giro fa, togliendo i «non ancora»; `audit-e-tracciabilita` e `gestione-degli-indirizzi` indietro sul trigger, corrette (2026-12-02)
- [x] Apply, pgTAP col runner verdi, doc rigenerata (Tid, 2026-12-02)
- [x] Commit «DB: lo storico dei documenti parte dall'emissione» (sessione DB, 2026-12-02)
- [x] Push e PR (Tid, PR #330)
- [x] Archiviazione (2026-12-02)

## 1. Il problema, sul modello

Lo storico risponde a «com'era prima che qualcuno lo cambiasse». Un documento in bozza non è ancora un fatto:
l'impiegato aggiunge e toglie righe, i totali si ricalcolano, una bozza di fattura il reset del lotto la cancella.
Conservarne ogni passaggio riempie l'archivio di lavoro, e confonde chi lo legge. Il documento conta da quando è
**emesso**, cioè da quando diventa un impegno verso il cliente o il fornitore.

Oggi il trigger dello storico non sa niente dello stato del documento: le tabelle in classe E si storicizzano come le
C, bozza compresa.

## 2. Le decisioni già prese

* **D-S-5** (Tid, 2026-11-27): i documenti generati dai lotti si storicizzano dall'emissione. La condizione la
  guarda il DB, dallo stato del documento, non da un flag scritto dall'app.
* **D-S-10** (Tid, 2026-11-27): vale per tutti i documenti, non solo per quelli dei lotti. La condizione è un
  attributo dello stato nel vocabolario, non un elenco di codici nel trigger.
* **R-5** (Tid, 2026-12-01): la regola del trigger.
  * **Si scrive se `OLD` o `NEW` è emesso.**
  * **Bozza → emesso**: si apre la prima versione con `NEW`, valida dal momento dell'emissione. La bozza non si
    salva.
  * **Emesso → bozza**, dove il modello lo ammette: si chiude la versione aperta, e non se ne apre una nuova. La
    riemissione ne apre una nuova; nel mezzo la storia ha un vuoto, il tempo passato in bozza.
  * **Bozza → bozza**: niente.
  * **Cancellazione di un emesso**: si scrive come in classe C. Oggi la ferma il guard «si cancella solo in
    bozza», ma la regola non si appoggia al guard.
  * **Le righe** seguono la loro testata. Quando la testata non si trova più (cancellazione in cascata), la riga
    **si scrive**: nel dubbio si conserva la prova.
  * ⚠️ Corretta da D-E-6 e poi da D-E-7 (la riga orfana) e completata da D-E-8 (le righe all'emissione e al
    ritorno in bozza), §4.

## 3. Fatti di struttura (catalogo di dbdev, 2026-12-01)

* **Come scrive oggi il trigger** (`script.trgfn_storico_generic`, corpo vivo). All'`INSERT` non scrive niente. Al
  primo `UPDATE` salva `OLD` come versione «da sempre» (`valid_from` 1950-01-01, operazione 1) e apre `NEW`. Dopo,
  chiude e apre a ogni `UPDATE`; al `DELETE` chiude e apre `OLD` con operazione 3. Con R-5, sulle tabelle E la prima
  versione si apre all'emissione, con la sua data.
* **Il registro «tabella → colonna di stato → vocabolario» esiste**: è `script.fn_doc_stato_modello`, il BB del
  modello del documento. Copre dieci testate di `vendite`: preventivi, offerte, contratti, ordini, DDT, resi,
  commesse, fatture, lotti, versioni di listino.
* ⚠️ Superato dal §3-bis.2: «emesso = non iniziale» non regge per l'annullamento di una bozza e per la fattura.
  **L'attributo «emesso» esiste già, in negativo**: ogni vocabolario di quel BB ha la colonna `iniziale`, la bozza.
  «Emesso» = «lo stato non è quello iniziale», senza un attributo nuovo. ⚠️ Da verificare all'analisi, vocabolario
  per vocabolario, che dopo `iniziale` non ci sia un altro stato che è ancora lavoro.
* **Le tabelle in classe E nel registro** `config.storico_set_storicizza` sono 25:
  * dentro il BB (le testate) o figlie di una testata del BB: `vendite.preventivi`, `ordini`, `ordini_righe`, `ddt`,
    `ddt_righe`, `ddt_righe_prelievi`, `resi`, `resi_righe`, `resi_righe_accrediti`, `resi_righe_rientri`,
    `resi_righe_rinunce`, `fatture`, `fatture_scadenze`;
  * con un vocabolario che ha `iniziale`, ma fuori dal BB: `acquisti.ordini`, `ordini_righe`, `ddt`, `ddt_righe`
    (usano `config.stati_doc_ordini` e `config.stati_doc_ddt`);
  * con lo stato in un `varchar`, senza vocabolario: `magazzino.inventari`, `inventari_righe`, `rettifiche`,
    `rettifiche_righe`, `trasferimenti`, `trasferimenti_righe`, `documenti.template_documenti_versioni`;
  * senza uno stato: `shop.ricevute`, che nasce già emessa.
* **La fattura** (`config.stati_doc_fiscale`): `DRAFT` è `iniziale`, poi `EMESSA`, `INVIATA`, `REGISTRATA`,
  `DEFINITIVA`, `ANNULLATA`. ⚠️ Corretto al §3-bis.1: il fiscale si congela da **`DEFINITIVA`**, non da `INVIATA`
  (`congela_fiscale` è vero su `DEFINITIVA`, `INVIATA`, `REGISTRATA`, `ANNULLATA`). Il fatto da prendere all'analisi:
  che cosa la pipeline riscrive su una fattura `EMESSA` di un lotto non ancora definitivo.
* ⚠️ Superato dal §3-ter.5: la mappa dello scope non è la strada «riga → testata».
  **Le righe trovano la testata** risalendo al padre, come fa già `dbops.fn_storico_risolvi_scope` per lo scope.

## 3-bis. L'analisi (sessione DB, 2026-12-01)

Fatti di struttura, letti dal catalogo di dbdev (corpi vivi, vocabolari, matrici, FK, trigger) il 2026-12-01.

### 3-bis.1 Il fatto della fattura

Il modello dice già che `EMESSA` **è lavorazione**, non un fatto:

* il commento di `config.stati_doc_fiscale.congela_fiscale`: «false = il ricalcolo è ammesso (bozza e
  lavorazione)». `EMESSA` ha `congela_fiscale = false`; il primo stato congelato è `DEFINITIVA` (ordine 30), la
  numerazione. La guida `fatturazione` lo scrive uguale: `DRAFT` ed `EMESSA` sono **pre-fiscali**;
* su una fattura `EMESSA` la pipeline riscrive: le scadenze (`vendite.fn_genera_scadenze_fattura`: `DELETE` e
  `INSERT` di tutte le rate, ammesso finché `congela_fiscale` è falso), la data del documento e le rate
  (`fn_imposta_data_documento_lotto`, stesso filtro), i totali (`fn_ricalcola_totali_fattura`), i fondi e l'IVA
  (task dello step `EMESSA`);
* `EMESSA → DRAFT` è nella matrice (`solo_lotto`): è il rerun dello step. Ed è **l'unico ritorno allo stato
  iniziale** in tutte le matrici delle tabelle E (§3-bis.2);
* il rollback del lotto (`fn_annulla_lotto_da_draft`, guida `fatturazione`; il `DELETE` è in
  `vendite.fn_cleanup_fatture_by_ids`) **cancella** le fatture pre-fiscali, `EMESSA` comprese.

Con R-5 letta su «non iniziale», ogni giro della pipeline su un lotto `EMESSA` scriverebbe versioni della fattura,
una versione «cancellata» per ogni rata a ogni rigenerazione delle scadenze, e una cancellazione storicizzata a ogni
rollback. È il lavoro che R-5 voleva tenere fuori. Sul modello la risposta a D-E-1 è **(b)**, con la soglia giusta:
`DEFINITIVA`, cioè `congela_fiscale`, che è già la sede unica della soglia (D15, Tid 2026-08-29).

### 3-bis.2 I vocabolari, stato per stato

| Vocabolario | Stato iniziale | Passaggi dall'iniziale | Ritorni all'iniziale |
| --- | --- | --- | --- |
| `stati_doc_preventivi` | `DRAFT` | `EMESSO`, **`ANNULLATO`** | nessuno |
| `stati_doc_ordini` (vendite e acquisti) | `DRAFT` | `CONFERMATO`, **`ANNULLATO`** | nessuno |
| `stati_doc_ddt` (vendite e acquisti) | `DRAFT` | `EMESSO`, **`ANNULLATO`** | nessuno |
| `stati_doc_reso` | `DRAFT` | `CONFERMATO`, **`ANNULLATO`** | nessuno |
| `stati_doc_fiscale` | `DRAFT` | `EMESSA`, **`ANNULLATA`** (lotto), `DEFINITIVA` (lotto, `ammesso = false`) | `EMESSA → DRAFT` (lotto) |

Due fatti:

* **Ogni matrice porta la bozza ad annullato.** Lo stato annullato non è `iniziale`: con «emesso = non iniziale» una
  bozza annullata lascia una versione, senza essere mai stata un impegno. Lo stato da solo non distingue
  «annullato dopo l'emissione» da «annullato in bozza»: è lo stesso stato. → **D-E-4**.
* **Il ritorno in bozza di R-5 esiste solo per la fattura del lotto.** Con D-E-1 (b) cade dentro la lavorazione e
  non scrive niente. Il caso resta nella regola (il modello lo ammette in un vocabolario futuro), ma oggi nessuna
  matrice lo raggiunge: il suo pgTAP si costruisce su una tabella di prova.

Le colonne che i vocabolari hanno già, e che cosa dicono: `iniziale` (dove si nasce, tutti), `emissione` (lo stato
in cui porta «Emetti», sei vocabolari, non la fattura; lo legge `fn_stato_emissione_id`), `fase` (`APERTO` coincide
con `iniziale` in tutti), `is_abortito`, `congela_fiscale` (solo la fattura). Nessuna dice da sola «da qui il
documento è un fatto» per tutti: «non iniziale» sbaglia sull'annullamento, `emissione` è uno stato solo e non i
successivi, `congela_fiscale` c'è solo sulla fattura.

### 3-bis.3 Le righe nella cancellazione a cascata: R-5 al contrario

Le righe sono legate alla testata con `ON DELETE CASCADE` (`ordini_righe`, `ddt_righe`, `ddt_righe_prelievi`,
`resi_righe` e le tre figlie, `fatture_scadenze`, le righe d'acquisti e di magazzino). Il trigger del figlio scrive
quando la testata è **già** cancellata (lo dice il commento di `fn_storico_risolvi_scope`: «NORMALE in un DELETE a
cascata»). E la cancellazione di una testata è ammessa **solo in bozza** (i guard).

Quindi il caso normale, «si cancella una bozza», produce per ogni riga una riga orfana, e R-5 («la riga orfana si
scrive») scrive per ognuna due versioni (quella «da sempre» di `OLD` e la cancellazione), con lo scope a `NULL`
perché la testata, mai emessa, non ha un archivio da cui risalire: versioni invisibili a tutti (fail-closed). È
esattamente l'archivio di lavoro che R-5 voleva evitare, e accade alla cancellazione più comune. → **D-E-6**.

⚠️ Il criterio qui sotto, «la testata ha un archivio», è corretto da D-E-7 (§3-ter.1): l'archivio del padre deve
chiudersi con una cancellazione.

La strada c'è già: `fn_storico_risolvi_scope`, quando il padre non è più vivo, **legge l'archivio del padre**.
Applicata qui: una riga orfana si scrive se la sua testata ha un archivio (cioè è stata un fatto, prima o poi), e
tace se non ce l'ha (era una bozza). «Nel dubbio si conserva» resta per il caso in cui l'archivio non si può
leggere.

### 3-bis.4 La prima versione di una riga, e di un documento nato emesso

Il trigger è montato `AFTER UPDATE OR DELETE`: l'`INSERT` non scrive. All'emissione cambia la testata, **non le
righe**: con R-5 la testata apre la sua prima versione all'emissione, le righe nessuna. La prima versione di una
riga nasce al suo primo cambio dopo l'emissione, e oggi il trigger fotografa `OLD` come valida **dal 1950**. Così
«com'era il documento alla data X» trova la testata dall'emissione e le righe da sempre, o niente.

Lo stesso per un documento che **nasce già emesso**: `shop.ricevute` (nessuno stato), e le testate fuori dal
modello, che non hanno il trigger «si nasce nello stato iniziale» (`trgfn_doc_stato_iniziale` è montato sulle dieci
testate di `vendite` e su `acquisti.ordini`, `acquisti.ddt`; non su magazzino né sulle versioni dei template). → **D-E-5**.

### 3-bis.5 Le famiglie fuori dal BB

* `script.fn_doc_stato_modello` ha **13 consumatori** (fra gli altri `fn_doc_azioni_permesse`, `fn_doc_passaggio`,
  `fn_doc_scrivi_stato`, il trigger `trgfn_doc_stato_solo_dal_verbo`) e restituisce anche la **matrice** dei
  passaggi. ⚠️ Corregge il §4 D-E-2: aggiungere `acquisti` al BB **non** è «basta aggiungerli»: accende per gli
  acquisti tutto il modello del documento (passaggi, porta del verbo). È il lavoro del cantiere `acquisti`, non di
  questo giro.
* Magazzino: lo stato è un `varchar(16)` con `CHECK (DRAFT, CONFIRM, POSTED, CANCEL)`; i verbi `fn_posta_*` portano a
  `POSTED`. Nessuna funzione del catalogo scrive `CONFIRM`: se sia ancora lavoro lo dice il dominio, non il DB.
  `magazzino.inventari` è nella sezione «orfani» di `guide_coinvolte.py`: nessuna guida lo cita.
* Versioni dei template: `varchar(30)` con `CHECK (BOZZA, PUBBLICATA, OBSOLETA)`, e `valido_dal` obbligatorio fuori
  dalla bozza; la pubblicazione è `documenti.fn_pubblica_template_documento_versione`.
* Fuori perimetro, da sapere: `vendite.commesse` è nel BB ma nel registro è in classe **C**; offerte, contratti e
  versioni di listino sono nel BB e **fuori** dal registro (nessuno storico). Nessuno dei due è materia di questo giro.

### 3-bis.6 Le guide (esito dell'analisi)

`guide_coinvolte.py --oggetti`, 13 oggetti, 2026-12-01: 16 guide, 2 note.

| Guida o nota | Esito |
| --- | --- |
| `storicizzazione-tabelle` | **indietro**, ed è lo scopo del giro: «finché il trigger non legge la classe, le tabelle `E` si storicizzano come le `C`, bozza compresa» e la versione iniziale dal 1950 (passi 4.1 e regola 9). La definizione della classe E («la bozza è lavoro, il documento emesso è un fatto») è **coerente** con R-5 e regge la lettura di D-E-1 (b) e D-E-4 |
| nota `dbzero/storico/_tabelle-storico` | **indietro** sullo stesso punto, si riscrive nel giro |
| `fatturazione` | **coerente**: `DRAFT`/`EMESSA` pre-fiscali, `DEFINITIVA` numera; è la fonte di D-E-1 (b) |
| `modello-documento-di-vendita` | **coerente**: il giro legge `iniziale` e il BB senza cambiarli. Se D-E-4 sceglie un attributo nuovo del vocabolario, la guida lo deve nominare (§3, «nascere»): **indietro** in quel caso |
| `automazione-db`, `audit-e-tracciabilita` | **coerenti**: nominano il trigger e il registro, non la regola di scrittura |
| `gestione-degli-indirizzi` | **coerente**: usa `fn_get_snapshot_as_of` su tabelle C |
| `documenti-e-stampe`, nota `_dominio-acquisti` | **coerenti** per assenza: nessuna frase sullo storico; da toccare solo se D-E-2 porta dentro template e acquisti |
| `architettura-multi-face-auth`, `architettura-permessi-e-autorizzazioni`, `gestione-dei-pagamenti`, `termini-di-pagamento`, `integrazione-ai`, `sorgente-polimorfa`, `catasto-delle-istanze`, `generazione-cliente`, `presidi-e-registri-del-debito` | **coerenti** per assenza: trovate per tabella, nessuna frase sullo storico dei documenti |
| orfano `magazzino.inventari` | ✅ citato il 2026-12-01 (Tid): nella guida `storicizzazione-tabelle` («Vedi anche» e §«Un documento si storicizza dall'emissione»), nella nota `storico/_tabelle-storico` e nella nota `magazzino/_documenti-interni` (§«Lo storico»), con rettifiche e trasferimenti |

## 3-ter. L'analisi critica (sessione DB, 2026-12-01)

Corpi vivi di `script.trgfn_storico_generic`, `dbops.fn_storico_risolvi_scope`, `script.fn_get_snapshot_as_of`,
la mappa `dbops.storico_scope_policy` e i trigger delle righe, letti dal catalogo di dbdev il 2026-12-01; una prova
in `ROLLBACK` sullo scratch, con tabelle temporanee.

### 3-ter.1 La riga orfana: «ha un archivio» non basta → D-E-7

**Fatto provato** (scratch, testata → riga → nipote con `ON DELETE CASCADE`, un trigger `AFTER DELETE` su
ognuna): nella cascata i trigger scattano **dall'alto in basso**, prima la testata, poi le righe, poi i nipoti, e
ognuno trova già cancellato tutto ciò che sta sopra. Le azioni delle FK accodano i trigger dei figli in fondo alla
coda dell'istruzione che ha cancellato la testata. Quando scatta la riga, quindi, la testata **ha già scritto, o
non ha scritto, la sua cancellazione**.

Il criterio di D-E-6, «la testata ha un archivio», sbaglia in due casi che il modello ammette:

* un documento emesso, tornato in bozza e cancellato: la testata ha un archivio ma, cancellata in bozza, tace;
  le righe scriverebbero;
* le versioni di bozza scritte **prima** del giro, quando le `E` si storicizzavano come le `C`: anche quelle sono
  un archivio (§3-ter.3).

Il criterio giusto è il gesto del padre: **la riga orfana si scrive se l'archivio del padre si chiude con una
cancellazione** (`tipo_operazione = 3`). Vale per catena: la riga intermedia scrive la sua cancellazione solo se
la testata era emessa, e il nipote (`ddt_righe_prelievi`, `resi_righe_accrediti`, `_rientri`, `_rinunce`) legge
quella. La regola poggia sull'ordine dei trigger: un pgTAP a tre livelli lo fissa.

### 3-ter.2 Il ritorno in bozza lascia aperte le versioni delle righe → D-E-8

R-5 chiude al ritorno in bozza la versione della **testata**. Le righe non cambiano in quel momento, e la loro
versione aperta resta aperta. In bozza il blocco delle righe (`vendite.trgfn_doc_righe_lock_fuori_bozza`) le
lascia modificare, e i cambi non si scrivono. Dopo la riemissione l'archivio dice che le righe avevano i valori di
prima per tutto il vuoto **e dopo la riemissione**, finché non cambiano di nuovo: falso anche nel tratto in cui il
documento è di nuovo un fatto. La formula di D-E-5 per le righe («dalla prima versione nell'archivio della
testata») sbaglia per la stessa ragione: dopo una riemissione l'emissione che conta è l'ultima.

Oggi nessuna matrice raggiunge il caso (`EMESSA → DRAFT` della fattura è sotto la soglia di D-E-1); il modello lo
ammette, e la matrice del magazzino ha il ritorno in bozza (§4). La cura di D-E-8: la testata che **entra**
nell'emissione apre una versione per ognuna delle sue righe, quella che **esce** le chiude. Le righe seguono la
testata alla lettera, e D-E-5 per le righe si semplifica: valgono dall'emissione.

### 3-ter.3 La lettura alla data ripiega sulla riga di oggi → D-E-9, D-E-10

`script.fn_get_snapshot_as_of`, quando nell'archivio non trova una versione valida alla data chiesta,
**restituisce la riga com'è oggi**, senza dirlo. Prima del giro succedeva di rado: dal primo cambio in poi ogni riga
ha una versione «dal 1950». Dopo il giro, per una tabella `E`:

* una data **prima dell'emissione**, o nel vuoto di un ritorno in bozza, non trova versioni e riceve la riga di
  oggi, cioè un documento che a quella data non era quello → D-E-10;
* un documento che **oggi è in bozza** e ha versioni scritte prima del giro tiene aperta l'ultima: i suoi cambi
  in bozza non scrivono più, e la lettura alla data di oggi restituisce quella fotografia vecchia invece della riga
  viva → D-E-9. Lo stesso archivio vecchio è il secondo caso del §3-ter.1.

Il §6 diceva «una data prima dell'emissione non trova più la versione»: è corretto qui.

### 3-ter.4 Il ramo «prima storicizzazione» del trigger

La sezione 4.1 del trigger, quando non trova una versione aperta, fotografa `OLD` come valida dal 1950. Per una
testata `E` la versione aperta manca proprio all'emissione e alla riemissione, e 4.1 salverebbe la bozza che R-5
esclude. Nel giro 4.1 non vale per le `E`: la prima versione è `NEW` (§5).

### 3-ter.5 Riga → testata: tre strade, se ne usa una

Il §3 risaliva dalla riga alla testata con la mappa dello scope (`dbops.storico_scope_policy`, modo `PADRE`). Quella
mappa dice **da dove si prende l'emittente**, non chi è la testata: oggi coincidono per le righe di `vendite`, ma
una riga che domani porta l'emittente scritto su di sé esce dalla strada. Le funzioni che rispondono già a «riga
→ testata → stato» sono quelle del blocco delle righe fuori bozza: `script.fn_get_testata_id_di_riga`,
`script.fn_get_stato_testata_documento`, `script.fn_doc_lock_montaggi`. Il blocco non è montato su
`fatture_scadenze`, `resi_righe_accrediti` e `resi_righe_rinunce`. Regola del 2: il giro sceglie una fonte, dice
perché, e non ne apre una terza (§5).

### 3-ter.6 Fatti per il giro

* **Le due letture di «emesso»** (non iniziale; `congela_fiscale` per la fattura) si distinguono dal vocabolario:
  quello che ha `congela_fiscale` si legge da lì. Un «se è `vendite.fatture`» nel trigger è l'elenco di codici che
  D-S-10 esclude.
* **Una tabella `E` che non si risolve** (nessuna testata del modello del documento) non ha oggi una regola. Senza
  una, D-E-2 («gli acquisti tornano in `E` senza altro lavoro») non lo presidia nessuno (§5).
* **Le righe dei documenti di vendita emessi sono bloccate** (`vendite.trgfn_doc_righe_lock_fuori_bozza`), salvo
  le colonne che il montaggio ammette fuori bozza. Dopo l'emissione una riga scrive solo per quelle colonne, e
  `fatture_scadenze`, che il blocco non ha.
* Fuori perimetro: `preventivi_righe` e `fatture_righe` non sono nel registro. Lo storico di preventivo e fattura
  non ha comunque le righe.

### 3-ter.7 Le guide

`guide_coinvolte.py --oggetti` sugli oggetti nuovi del §3-ter (2026-12-01):

| Guida o nota | Esito |
| --- | --- |
| `storicizzazione-tabelle` | **indietro** su D-E-7 e D-E-8: corretta il 2026-12-01 (la riga orfana, le righe all'emissione e al ritorno in bozza) e il 2026-12-02 (§«`fn_get_snapshot_as_of`»: per le `E` niente ripiego, D-E-10, col «non ancora») |
| `gestione-degli-indirizzi` | **coerente**: la lettura alla data, su tabelle `C` |
| `gestione-contratti` | **coerente**: descrive il blocco delle righe fuori bozza, che il giro legge senza cambiarlo |
| `audit-e-tracciabilita` | **indietro** (2026-12-02, sul giro): §2.4 diceva una versione a ogni UPDATE e DELETE; aggiunta la classe `E` |
| `gestione-degli-indirizzi` | **indietro** sul trigger, dal giro del fratello: diceva «prima di ogni UPDATE»; ora «dopo». La regola sulle tabelle `C` resta coerente |
| `automazione-db`, `generazione-cliente` | **coerenti**: il montaggio del trigger, e tabelle in classe `C` |
| orfani `fn_doc_lock_montaggi`, `fn_get_stato_testata_documento`, `fn_get_testata_id_di_riga` | ✅ (Tid, 2026-12-02) descritti nella guida `modello-documento-di-vendita`, §7 «Fuori dalla bozza il documento è fermo», col blocco che li usa e la regola 7 del §2 |

## 4. Le decisioni

**Prese da Tid il 2026-12-01** («accetto le tue proposte»), sull'analisi del §3-bis:

| # | Decisione |
| --- | --- |
| D-E-0 | Ok al tema. Con D-E-2 e D-E-3 il perimetro si riduce alle testate di `vendite` del BB e alle loro righe |
| D-E-1 | **(b)**: la fattura si storicizza da `congela_fiscale`, cioè da `DEFINITIVA`. `EMESSA` è lavorazione |
| D-E-2 | **(c)** per magazzino (inventari, rettifiche, trasferimenti, con le righe) e versioni di template: restano in classe `C` finché il loro stato non è in un vocabolario. **`acquisti`** (Tid, 2026-12-01): va nel **cantiere `acquisti`**, fermo; fino ad allora ordini e DDT d'acquisto, con le righe, sono in classe `C` come il magazzino. ⭐ **Parte dello sviluppo `acquisti`**: quando il cantiere porta ordini e DDT d'acquisto nel modello del documento (`fn_doc_stato_modello`, con la matrice), le quattro tabelle tornano in classe `E` nel CSV del registro, e il trigger le tratta come quelle di `vendite` senza altro lavoro |
| D-E-3 | **C** per `shop.ricevute` |
| D-E-4 | **(a)**: la bozza annullata lascia una versione. «Emesso» = «non iniziale» per i vocabolari del BB, `congela_fiscale` per la fattura; nessuna colonna nuova |
| D-E-5 | **(b)**: la prima versione vale dall'emissione per la testata, dal più tardo fra l'emissione della testata e la `data_insert` per una riga, dalla `data_insert` per un documento nato emesso. ⚠️ Per le righe superata da D-E-8: valgono dall'emissione, che la testata dà loro; una riga aggiunta dopo l'emissione, dove il documento lo ammette, dalla sua `data_insert` |
| D-E-6 | **(b)**: la riga orfana legge l'archivio della testata; si scrive se la testata ha un archivio, tace se non ce l'ha. Corregge R-5 (Tid, 2026-12-01). ⚠️ Il criterio è corretto da D-E-7 |
| D-E-7 | (Tid, 2026-12-01, §3-ter.1) La riga orfana si scrive se **l'archivio del padre si chiude con una cancellazione** (`tipo_operazione = 3`), altrimenti tace. Vale a ogni livello della cascata, che scatta dall'alto in basso |
| D-E-8 | (Tid, 2026-12-01, §3-ter.2, strada a) La testata che **entra** nell'emissione apre una versione per ognuna delle sue righe, quella che **esce** (ritorno in bozza) le chiude. In bozza le righe non scrivono |

| D-E-9 | **(a)** (Tid, 2026-12-02, §3-ter.3) Il giro cancella dalle shadow le versioni dei documenti che **oggi** non sono emessi, con le loro righe: sono tutte lavoro, scritte con la regola delle `C`. I documenti emessi tengono il loro archivio com'è |
| D-E-10 | **(a)** (Tid, 2026-12-02, §3-ter.3) Per una tabella in classe `E`, `script.fn_get_snapshot_as_of` non ripiega sulla riga di oggi: senza una versione valida alla data risponde NULL, «a quella data il documento non era un fatto». Le tabelle `C` tengono il ripiego |

Le due schede, nella forma in cui sono state chieste, restano come storia:

* **D-E-9 — Le versioni scritte prima del giro.** Le tabelle `E` hanno oggi versioni di bozza, scritte con la
  regola delle `C`. (a) Il giro cancella le versioni dei documenti che **oggi** non sono emessi: sono tutte lavoro;
  i documenti emessi tengono il loro archivio com'è. (b) Il giro le chiude e le lascia. **Proposta: (a).** Con (b)
  restano versioni che la regola nuova non scriverebbe, e il §3-ter.1 deve tenerne conto; non siamo in produzione.
* **D-E-10 — La lettura alla data prima dell'emissione.** (a) Per una tabella `E`, `fn_get_snapshot_as_of` non
  ripiega sulla riga di oggi: risponde NULL, «a quella data il documento non era un fatto». (b) Il ripiego resta, e
  la guida e la richiesta al BE lo dicono. **Proposta: (a).** Con D-E-8 un documento emesso ha sempre una versione
  dall'emissione in poi: il ripiego scatta solo dove la risposta vera è «non c'era». Nessun chiamante lato DB
  (§6); quelli applicativi li censisce la richiesta al BE.

Con D-E-2 e D-E-3 il CSV del registro cambia classe a `acquisti.ordini`, `ordini_righe`, `ddt`, `ddt_righe`, `magazzino.inventari`, `inventari_righe`, `rettifiche`,
`rettifiche_righe`, `trasferimenti`, `trasferimenti_righe`, `documenti.template_documenti_versioni`,
`shop.ricevute`: da `E` a `C`, nel giro. Il comportamento di oggi non cambia (il trigger tratta già le `E` come `C`).
Un fatto per quando i documenti interni di magazzino passeranno al modello: la loro matrice ammette il ritorno in
bozza (da confermato), il caso di R-5 che oggi solo la fattura del lotto raggiunge.

Le schede qui sotto sono la forma in cui le decisioni sono state chieste; restano come storia.

* **D-E-0 — L'ok al tema.** Il tema tocca tutte le famiglie di documenti: vendite, acquisti, magazzino, template,
  shop. `AGENTS.md` vuole l'ok esplicito di Tid. Il fermo sui temi trasversali dei documenti di vendita
  (`PROJECT_CONTEXT.md`) ammette un tema che poggia su un pezzo comune già fatto: qui è `fn_doc_stato_modello`, che
  però copre solo `vendite`.
* **D-E-1 — Da quando parte lo storico della fattura.** (a) dall'emissione, `EMESSA`, come gli altri documenti;
  (b) dal congelamento del fiscale, se la pipeline riscrive ancora una fattura emessa. ⚠️ La soglia scritta qui
  all'apertura, `INVIATA`, era sbagliata: è `DEFINITIVA` (§3). **Proposta: (b)**, letta da `congela_fiscale`, che è
  già la sede unica della soglia: il fatto del §3-bis.1 dice che `EMESSA` è lavorazione, e il modello lo scrive già.
* **D-E-2 — I documenti fuori dal BB.** ⚠️ Corretto al §3-bis.5: per acquisti **non** basta aggiungerli a
  `fn_doc_stato_modello`, che porta con sé la matrice e tredici consumatori. Le strade: (a) il trigger legge un elenco
  di stati di bozza per tabella; (b) i documenti prendono un vocabolario con l'attributo ed entrano nel BB, che è un
  lavoro dei loro domini (per `acquisti` è il cantiere aperto); (c) restano C finché un loro cantiere non li porta al
  modello. **Proposta: (c)** per magazzino e template: (a) sarebbe una seconda sede della bozza, accanto al
  vocabolario (D-S-10 la esclude). Le righe seguono la testata, e restano C con lei. ⚠️ Per `acquisti` (c) apre
  un'asimmetria con `vendite`, che `PROJECT_CONTEXT.md` vuole chiusa «subito, non in una fase due»: gli ordini e i DDT
  d'acquisto hanno già lo stato iniziale imposto e i vocabolari di `vendite`. Quindi o il giro porta `acquisti` nel
  BB (con la matrice: lavoro del cantiere `acquisti`, da concordare), o il giro aspetta quel passo. Decide Tid.
* **D-E-3 — `shop.ricevute`.** Senza stato, nasce emessa: passa in classe C, oppure resta E con «sempre emessa»?
  **Proposta: C.** Un documento che nasce emesso si storicizza dal primo cambio come un dato deciso; la sola
  differenza con E sarebbe la data della prima versione, che è D-E-5.
* **D-E-4 — La bozza annullata** (§3-bis.2). Ogni matrice ammette bozza → annullato, e lo stato annullato non è
  `iniziale`. (a) Si scrive: una versione, l'annullamento («nel dubbio si conserva», R-5 letta alla lettera);
  (b) non si scrive: «emesso» diventa un attributo nuovo dello stato, falso sulla bozza e sull'annullato, e la regola
  diventa «si scrive se `OLD` è emesso, o `NEW` lo è» — ma allora un documento annullato **dopo** l'emissione non
  lascia versioni ai cambi successivi (che i guard dei terminali comunque fermano) e la cancellazione di un annullato
  tace; (c) un attributo nuovo «storicizza» del vocabolario, vero dagli stati che sono un fatto, che assorbe anche
  `congela_fiscale` per la fattura (D-E-1) e l'annullato resta vero: equivale ad (a) con una sede esplicita.
  **Proposta: (a)**, senza colonne nuove: «emesso» = «non iniziale» per i vocabolari del BB, `congela_fiscale` per la
  fattura. La versione dell'annullamento di una bozza è una per documento e dice un fatto vero (il documento è stato
  annullato). (c) è da considerare solo se Tid vuole **una** regola per tutti i vocabolari invece di due letture.
* **D-E-5 — Da quando vale la prima versione** (§3-bis.4). Oggi `OLD` vale dal 1950. Per le tabelle E: (a) resta il
  1950; (b) la testata dalla sua emissione (è già R-5: la prima versione è `NEW` al passaggio), una **riga** dal più
  tardo fra l'emissione della sua testata (la prima versione nell'archivio della testata) e la sua `data_insert`, un
  documento **nato emesso** dalla sua `data_insert`. **Proposta: (b)**: è ciò che il §3 prometteva («la prima
  versione si apre all'emissione, con la sua data») e che senza questa regola le righe non avrebbero.
* **D-E-6 — La riga orfana** (§3-bis.3). R-5 dice «si scrive», e al caso più comune (la cancellazione di una bozza,
  l'unica ammessa) scrive due versioni invisibili per ogni riga. (a) Si scrive sempre, come R-5; (b) la riga orfana
  legge l'**archivio** della testata, come fa già `fn_storico_risolvi_scope`: si scrive se la testata è stata un
  fatto, tace se non ha archivio; «nel dubbio si conserva» resta per l'archivio che non si può leggere.
  **Proposta: (b)**. È una correzione di R-5 (Tid, 2026-12-01), non una revoca della sua intenzione: la regola resta
  «si conserva la prova di un fatto», e una bozza cancellata non lo è.

## 5. Il giro, a grandi linee

* Il trigger, per una tabella E, risolve la testata (sé stessa o il padre), ne legge lo stato tramite
  `fn_doc_stato_modello` e decide con la regola di R-5, corretta da D-E-7 e D-E-8. La classe la legge dal
  registro, che oggi il trigger consulta solo per sapere se la tabella c'è. La decisione sta nella sezione
  «si scrive una versione?» che c'è già (0.2), come un motivo in più.
* **Riga → testata**: una fonte sola, scelta nel giro fra quelle del §3-ter.5, col perché. La mappa dello scope no.
  ✅ Scelta (2026-12-02): la FK a una colonna con `ON DELETE CASCADE` verso un'altra madre `E`
  (`dbops.fn_storico_appartenenze`). È il contratto dell'appartenenza, lo stesso su cui poggia D-E-7, e vale per
  ogni famiglia che entra in classe `E` senza un registro in più. Sul catalogo di dbdev ogni riga `E` ne ha una
  sola, anche le nipoti (fatto di struttura, 2026-12-02); un pgTAP lo presidia.
* **«Emesso»**: dal vocabolario che `fn_doc_stato_modello` restituisce; se ha `congela_fiscale` si legge quella,
  altrimenti «non `iniziale`» (§3-ter.6). Nessun nome di tabella nel trigger.
* **Il passaggio della testata** (D-E-8): bozza → emesso apre la versione `NEW` della testata e una per ogni riga
  (a ogni livello); emesso → bozza le chiude tutte. Il ramo 4.1, «OLD dal 1950», non vale per le `E` (§3-ter.4).
  Il tipo di operazione della prima versione si decide nel giro, scritto nel commento. ✅ Tipo 1, come la
  versione iniziale: è la nascita del documento come fatto (2026-12-02).
* **Una tabella `E` che non si risolve** a una testata del modello: si scrive come in classe `C` («nel dubbio si
  conserva»), e un pgTAP vuole che ogni `E` del registro si risolva.
* **Le versioni scritte prima del giro** (D-E-9 a): un changeSet cancella dalle shadow delle tabelle `E` le
  versioni dei documenti oggi non emessi e delle loro righe, dopo il cambio di classe e prima che il trigger nuovo
  scriva. Le shadow condivise (`storico.ddt`, `storico.ordini`…) si filtrano con `origine_schema`: gli acquisti,
  tornati in classe `C`, non si toccano.
* **La lettura alla data** (D-E-10 a): `script.fn_get_snapshot_as_of` legge la classe dal registro e, per una `E`,
  non ripiega sulla riga viva. Nuova revisione della funzione, col suo pgTAP: una data prima dell'emissione → NULL;
  la stessa data su una tabella `C` → la riga di oggi, come prima.
* Il registro: le dodici tabelle di D-E-2 e D-E-3 da `E` a `C`, nel CSV.
* pgTAP rossi prima del changeSet, uno per ogni caso (piano, §0), su una testata e sulle sue righe, costruiti e
  non pescati; il ritorno in bozza su una tabella di prova.
* Guida `storicizzazione-tabelle` e nota `_tabelle-storico` riallineate a ciò che il giro fa.

### 5.1 Il giro fatto (sessione DB, 2026-12-02)

| File | Che cosa |
| --- | --- |
| `20_code/dbops/20261201-31-create-fn-storico-documento-emesso` | `dbops.fn_storico_appartenenze` (le FK a cascata fra madri `E`), `dbops.fn_storico_emesso` (il documento è un fatto? dalla testata, dalla riga, dall'archivio del padre), `dbops.fn_storico_segui_testata` (le righe aprono e chiudono con la testata, a ogni livello). INVOKER: le chiama il trigger come proprietario |
| `20_code/script/20261201-32-update-trgfn-storico-generic-documenti-dall-emissione` | Il trigger: la classe dal registro; nella sezione 0.2 il motivo della classe `E` (bozza → bozza niente, APRE, CHIUDE, SCRIVE); all'apertura `NEW` tipo 1 e niente versione iniziale; versione iniziale di una `E` dalla `data_insert`. Corpo dal vivo, rollback al vivo |
| `20_code/storico/20261201-33-delete-versioni-documenti-non-emessi` | D-E-9: cancella le versioni dei documenti oggi non emessi, vivi o ricordati dall'archivio, e delle loro righe a ogni livello, comprese le orfane di una bozza cancellata. Filtra `origine_schema`. Irreversibile |
| `20_code/script/20261201-34-update-fn-get-snapshot-as-of-documenti-senza-ripiego` | D-E-10: per una madre `E` niente ripiego sulla riga di oggi. Firma e privilegi invariati, la firma ora porta la ragione dei tipi nudi |
| `80_data/sql/config/storico_set_storicizza.csv` | Le dodici tabelle di D-E-2 e D-E-3 da `E` a `C`; in `E` restano le tredici di `vendite` |
| `db/pgtap/storico/test-storico-dall-emissione-v1.sql` | 22 test, runner owner: forma (ogni `E` risale a una testata, un'appartenenza sola), la soglia sui vocabolari veri, il ciclo di un ordine costruito (bozza, emissione, ritorno in bozza, riemissione, cancellazioni a tre livelli con una nipote di prova), la bozza annullata, la lettura alla data |

**La prova** (`scripts/prova_changeset.py` sullo scratch, 2026-12-02), coi quattro changeSet e il CSV simulato in
uno YAML nello scratchpad: il pgTAP del giro **22/22**, e senza i changeSet rosso dalla prima asserzione. Quindici
pgTAP vicini con lo stesso esito prima e dopo: i cinque di `storico/`, `dbops/test-storico-scope-madre-costruita-v1`,
`script/test-doc-lock-montaggio-v1`, `script/test-fn-available-actions-ordine-v1`,
`vendite/test-ddt-stati-dal-vocabolario-v1`, `test-delete-righe-documento-bozza-v1`,
`test-delete-testate-solo-bozza-vuota-v1`, `test-pipeline-definitiva-numerazione-stampa-v1`,
`test-sync-lotto-fatture-stato`, `test-fn-genera-ddt-da-ordine-v1`, `config/test-stradario-riclassificazione-unico`.
`storico/test-storico-scritto-dal-proprietario-v1` ha 3 rossi prima e dopo: sono di perimetro, rossi da owner per
costruzione. Presidi verdi: `guardrail_forme_changeset` (dopo aver dato la ragione a `p_id` di
`fn_get_snapshot_as_of`), `guardrail_comment_al_presente`, `guardrail_sql_letterali`,
`guardrail_timestamp_senza_fuso`, `guardrail_pgtap_preambolo`, `guardrail_pgtap_testo_catalogo`.

**I limiti della prova, da sapere all'apply:**

* gira da owner: l'esito come applicazione arriva col runner;
* il mirror del CSV non ha SQL da estrarre: è simulato da un `UPDATE` della classe;
* il ritorno in bozza nessuna matrice vera lo ammette: il pgTAP aggiunge alla matrice degli ordini
  `CONFERMATO → DRAFT` e la percorre col verbo vero;
* la cancellazione di una riga di un documento emesso la fermano il blocco fuori bozza e quello della cancellazione:
  il pgTAP li spegne per quel solo caso, per provare la riga orfana di D-E-7;
* la pulizia di D-E-9 è eseguita per intero sullo scratch, ma quante versioni cancella su dbdev lo dice l'apply
  (un `NOTICE` per tabella).

**L'apply** (Tid, 2026-12-02): i quattro changeSet `EXECUTED` su dbdev, i pgTAP verdi col runner, la doc
auto-generata rigenerata (pagine di `dbops.fn_storico_appartenenze`, `fn_storico_emesso`,
`fn_storico_segui_testata`; quelle di `script.trgfn_storico_generic` e `fn_get_snapshot_as_of` col COMMENT nuovo).
Riletti sul catalogo di dbdev lo stesso giorno: in classe `E` restano le tredici tabelle di `vendite`; in
`storico.ordini` nessuna versione di un ordine oggi in bozza (fatto datato, il controllo della pulizia).

⚠️ **Da guardare dopo l'apply** (§13 delle linee guida): una scrittura su una riga `E` chiama
`dbops.fn_storico_emesso`, che a ogni chiamata legge le appartenenze da `pg_constraint` e la testata viva. Non
dipende dalla riga e si potrebbe calcolare una volta; se una scrittura massiva (le scadenze rigenerate della
fattura) pesa, è la prima cosa da misurare.

Il numero `20261201-30` resta libero: il range dato da Tid partiva dal `-31`.

## 6. Garanzie ritirate e richiesta al BE/FE

| Garanzia che si ritira | Lettori lato DB | Esito |
| --- | --- | --- |
| «una bozza lascia versioni» | Censiti il 2026-12-01 (`pg_proc.prosrc`, viste, `db/pgtap`): nessuna funzione né vista legge una shadow E per nome, oltre al trigger; le funzioni generiche (`dbops.fn_ensure_storico_table`, `fn_run_automations_storico*`, `fn_storico_arma_scope`, `fn_storico_backfill_scope*`, `fn_storico_risolvi_scope`, `dbops.vw_storico_scope_da_dichiarare`) lavorano sulla forma della shadow o sull'ultima versione, non contano sulla bozza. I pgTAP del trigger costruiscono tabelle di prova in classe **C** (`test-storico-scope-congelato-v1`, `test-storico-dopo-la-scrittura-v1`); `test-ricevute-nella-grammatica-documenti-v1` e `test-documenti-storico-disabled` guardano solo che la shadow esista e il tipo della chiave | non ne dipendono. ⚠️ Con D-E-6 (b) `fn_storico_risolvi_scope` non cambia, ma la riga orfana di una bozza smette di arrivarci |
| «la prima versione di una riga vale dal 1950» (sulle tabelle E diventa «dall'emissione», D-E-5 e D-E-8) | `script.fn_get_snapshot_as_of`: per una data prima dell'emissione, o nel vuoto di un ritorno in bozza, oggi non trova una versione e **restituisce la riga di oggi** (§3-ter.3; ⚠️ corretto il 2026-12-01, prima diceva «non trova più la versione»); con D-E-10 (a) risponde NULL. `fn_get_record_id_as_of` non ha ripiego: risponde NULL già oggi. Nessun chiamante lato DB (censito il 2026-12-01) | non ne dipende lato DB; i lettori applicativi nella richiesta qui sotto |
| «la lettura alla data trova sempre qualcosa per un record che esiste» (`fn_get_snapshot_as_of` ripiega sulla riga viva) | La stessa funzione: per le tabelle `E` il ripiego si ritira (D-E-10 a). Nessun chiamante lato DB | non ne dipende lato DB; i lettori applicativi nella richiesta qui sotto |
| «le versioni di bozza dei documenti restano nell'archivio» (D-E-9 a le cancella per i documenti oggi non emessi) | Nessuna funzione né vista legge una shadow `E` per nome, oltre al trigger (censimento del 2026-12-01, prima riga) | non ne dipende lato DB |

Richiesta al team BE/FE: **«censisci chi legge lo storico di un documento, e chi conta di trovarci la bozza, una
versione valida da prima dell'emissione, o la riga di oggi quando a quella data non c'era una versione»** (audit,
ristampa, confronti fra versioni). Dopo il giro, per un preventivo, ordine, DDT, reso o fattura di vendita e le loro
righe: `script.fn_get_snapshot_as_of` risponde **NULL** per una data prima dell'emissione (per la fattura, prima di
`DEFINITIVA`) o nel tempo passato in bozza; le versioni di bozza dei documenti oggi non emessi spariscono
dall'archivio. Non è un elenco chiuso.

### 6.1 L'esito del censimento applicativo (sessione BE/FE, `dev/backend-tid`, 2026-12-02)

Cercati in `backend/` (compresi `backend/scripts/`) e `frontend/src/`: le due funzioni di lettura alla data, ogni
`storico.` scritto nel codice, `valid_from` / `valid_to` / `tipo_operazione`, `fn_audit_summary`,
`vw_audit_sources`, la ristampa e gli strumenti dell'assistente AI. Ogni lettore con il suo motivo:

| Lettore | Che cosa legge | Esito |
| --- | --- | --- |
| `script.fn_get_snapshot_as_of`, `script.fn_get_record_id_as_of` | — | **nessun chiamante** nel BE né nel FE: il ripiego ritirato da D-E-10 non lo usa nessuno |
| Pannello audit (`amm_software_repository.list_audit_log`, `get_audit_summary`; `AuditLogView.vue`, store `auditLog`) | Le shadow che `script.vw_audit_sources` elenca, con `fn_audit_summary` | **non ne dipende**: l'elenco lo decide il catalogo `dbops.audit_sources`, e nessuna delle tredici tabelle `E` di `vendite` vi è censita (CSV `80_data/sql/dbops/audit_sources.csv`). Il `FROM` lo costruisce da `storico_table`, senza nomi propri: se una tabella `E` entrasse nel pannello, mostrerebbe le versioni dall'emissione, che è la storia del documento come il modello la vuole. Non serve un ramo per la classe |
| Timeline dei permessi (`core/db/permissions_audit_repository.py`) | Shadow dei permessi e delle identità (`storico.user_override_*`, `profili_accesso_*`, `identita_digitali`…) | **non ne dipende**: tabelle `C`, fuori dal giro |
| Ristampa fedele (`documenti/services/document_generation_service.ristampa_fedele`) | Il contesto **congelato** del documento generato e la versione di template con cui nacque | **non ne dipende**: non legge lo storico. `documenti.template_documenti_versioni` resta in classe `C` (D-E-2) |
| Contesto di stampa della fattura (`vendite/services/fattura_document_context_builder.py`) | Le colonne di snapshot della riga viva (`emittente_snapshot`, `cliente_snapshot`, satellite `fatture_indirizzi`) | **non ne dipende**: sono colonne congelate della fattura, non versioni dello storico |
| Diario delle operazioni (`core/services/tracciamento_service.py`) | `dbops.audit_log`, il log delle operazioni | **non ne dipende**: non è una shadow |
| Assistente AI, `vendite_tools` «storico revisioni» | Le revisioni del preventivo (righe vive, un numero più revisioni) | **non ne dipende**: «storico» qui è la catena delle revisioni, non lo storico delle versioni |

Nessun confronto fra versioni di un documento, nessuna lettura alla data e nessuna vista della bozza esistono oggi
nell'applicazione: **non torna nessuna richiesta al team DB**, e non c'è lavoro BE/FE in questo giro.

⚠️ Da sapere per chi costruirà un lettore (audit di un documento, confronto fra versioni): per una tabella `E`
la risposta NULL di `fn_get_snapshot_as_of` vuol dire «a quella data il documento non era un fatto», non
«errore»; e la storia di un documento ha un vuoto per il tempo passato in bozza dopo un ritorno.

**Guide verificate** (`guide_coinvolte.py --oggetti script.fn_get_snapshot_as_of script.fn_get_record_id_as_of
script.vw_audit_sources`, 2026-12-02): `storicizzazione-tabelle` **coerente** (descrive già il NULL per le `E`);
`gestione-degli-indirizzi` **coerente** (cita le due funzioni per tabelle in classe `C`). Orfano
`script.vw_audit_sources`: dettaglio interno del pannello, descritto dalla nota `dbops/manual/audit_sources` che la
cita nel «Vedi anche»; nessuna guida da scrivere.

## Registro

| Data | Chi | Che cosa |
| --- | --- | --- |
| 2026-12-01 | DB | Brief aperto, non iniziato, alla chiusura di `brief-db-storico-scrivibile-dall-app` (giro 3, R-5 decisa da Tid). Fatti di struttura del §3: il registro della classe E c'è già (`fn_doc_stato_modello`, con `iniziale`), ma copre solo `vendite` |
| 2026-12-01 | DB | Analisi (§3-bis): `EMESSA` è lavorazione e la soglia della fattura è `DEFINITIVA` (corretto il §3); ogni matrice porta la bozza ad annullato; la cancellazione di una bozza rende orfane tutte le righe, e R-5 le scriverebbe; le righe non hanno versione all'emissione; `acquisti` non entra nel BB «solo per lo storico». Censimento lato DB: nessun lettore dipende. Guide: due indietro, le altre coerenti. Nuove decisioni D-E-4 … D-E-6, proposte su D-E-1 … D-E-3 |
| 2026-12-01 | DB | Tid accoglie le proposte: D-E-0, D-E-1 (b), D-E-2 (c) per magazzino e template, D-E-3 C, D-E-4 (a), D-E-5 (b), D-E-6 (b); resta D-E-2 per `acquisti`. Guida `storicizzazione-tabelle` e note `_tabelle-storico`, `magazzino/_documenti-interni` scritte sulla regola decisa, col «non ancora applicata»; citato `magazzino.inventari` |
| 2026-12-01 | DB | D-E-2 per `acquisti` (Tid): nel cantiere `acquisti`, fermo; fino ad allora classe `C`. Nessuna decisione aperta. Guida, note e `PROJECT_CONTEXT.md` allineati |
| 2026-12-01 | DB | Analisi critica (§3-ter): la cascata scatta dall'alto in basso (prova sullo scratch); «la testata ha un archivio» sbaglia; al ritorno in bozza le righe restano aperte; la lettura alla data ripiega sulla riga di oggi (corretto il §6); il ramo 4.1 salverebbe la bozza; la mappa dello scope non è «riga → testata». Tid decide D-E-7 (la cancellazione nell'archivio del padre) e D-E-8 (strada a: le righe seguono la testata all'emissione e al ritorno in bozza); restano D-E-9, D-E-10. Guida `storicizzazione-tabelle` corretta sui due punti |
| 2026-12-02 | DB | Tid decide D-E-9 (a), cancellare le versioni dei documenti oggi non emessi, e D-E-10 (a), niente ripiego sulla riga di oggi per le `E`. Nessuna decisione aperta; §5 e §6 completati, la richiesta al BE/FE è pronta. I tre orfani del §3-ter.7 descritti nella guida `modello-documento-di-vendita` (§7, regola 7 del §2) |
| 2026-12-02 | DB | Il giro (§5.1): changeSet `20261201-31` … `-34`, CSV del registro, pgTAP `storico/test-storico-dall-emissione-v1`; fonte «riga → testata» = FK a cascata, prima versione tipo 1. Prova sullo scratch verde (22/22, quindici vicini invariati). Guide e note senza i «non ancora»; `audit-e-tracciabilita` e `gestione-degli-indirizzi` corrette. Riparte Tid con l'apply |
| 2026-12-02 | Tid | Apply su dbdev, pgTAP verdi col runner, doc rigenerata. Verificati sul catalogo: i quattro changeSet eseguiti, il registro con le sole tredici tabelle `E` di `vendite`, nessuna versione di ordini in bozza. Restano commit e PR, poi la richiesta al BE/FE |
| 2026-12-02 | DB | Commit «DB: lo storico dei documenti parte dall'emissione» dei file del giro (indice privato: fuori il lavoro dell'altra sessione). Restano push e PR |
| 2026-12-02 | BE/FE | PR #330 in `Tito-dev`. Censimento dei lettori applicativi (§6.1): le funzioni alla data non hanno chiamanti, il pannello audit non ha tabelle `E`, ristampa e stampa leggono contesti congelati. Nessuno dipende, nessuna richiesta al DB |
| 2026-12-02 | BE/FE | Archiviato in `work-done/2026/` su richiesta di Tid; link aggiornati in `PROJECT_CONTEXT.md`, `mappa-concentrica.md`, `registro-residui-aperti.md` e nei due brief fratelli |
