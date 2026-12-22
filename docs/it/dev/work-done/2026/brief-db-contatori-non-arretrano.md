# Brief DB — I contatori dei registri non arretrano

## ⏭️ Chi riparte — aggiornato al 2026-12-22

**Chiuso il 2026-12-22.** Il giro è applicato su dbdev e sullo scratch, coi pgTAP verdi e la doc auto-generata rigenerata (§6.6), e committato. Anche `20261222-06`, che rimette i `%TYPE` nella firma del motore col corpo identico (§6.7), è applicato su dbdev coi test verdi. La fattura numerata e non inviata (la strada A e la procedura di recupero, §3.4 e §4.1) continua in [brief-db-fattura-numerata-non-inviata](../../work-in-progress/brief-db-fattura-numerata-non-inviata.md), aperto e non iniziato. Le due voci minori del §3.4 sono nel registro dei residui, alla voce «Residui di `work-done/2026/brief-db-contatori-non-arretrano.md`».

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ~~Tid~~ | ~~Il range dei changeSet~~: `20261222-01` … `-05` (2026-12-22) | §5 | — |
| 2 | ~~sessione DB~~ | ~~I cinque changeSet nel repo, ultima prova sullo scratch~~ (2026-12-22) | §6 | — |
| 3 | ~~sessione DB~~ | ~~Verifica critica, in una sessione nuova (`/verifica-db`)~~ (2026-12-22) | §6.5 | — |
| 4 | ~~Tid~~ | ~~Apply, pgTAP col runner, doc auto-generata, commit~~ (2026-12-22) | §6.6 | — |
| 5 | ~~sessione DB~~ | ~~Archiviazione in `work-done/`~~ (2026-12-22) | — | — |

**Decisioni aperte di Tid:** nessuna; il lock estratto col seme confermato il 2026-12-22 (§6.2).

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-21; analisi critica e revisione il 2026-12-22 (§2, §3, §4
> riscritte per sostituzione, le parti superate marcate ⚠️). **A chi:** Tid e team DB.
> **Origine:** la verifica critica di `20261221-40` … `-42` (le cifre in aumento,
> [brief-db-revisione-script](../../work-in-progress/brief-db-revisione-script.md) §8.1). Lì la domanda era se un numero già consegnato
> possa tornare: la risposta è nel §6.7 della guida, «un contatore non torna mai indietro», ma la garanzia la dà il
> motore e non la tabella (§2).
> **Brief vicini verificati** (2026-12-21):
>
> * [brief-db-revisione-script](../../work-in-progress/brief-db-revisione-script.md): §8.1, le cifre in aumento. Non tocca i contatori, ed è
>   una revisione dello schema `script`, mentre il guard sta in `vendite`. Lì resta un rimando a questo brief.
> * [brief-db-revisione-script-censimento](../../work-in-progress/brief-db-revisione-script-censimento.md): nomina `last_numero` solo come
>   predicato delle due check dei registri, che leggono e non scrivono.
> * Archiviati, letti per la storia delle decisioni:
>   [brief-db-prefisso-sul-registro-e-allineamento-contatori](brief-db-prefisso-sul-registro-e-allineamento-contatori.md)
>   (il riallineamento al massimo emesso, `20260831-39`),
>   [brief-db-registri-numerazione-chiave-del-contatore](brief-db-registri-numerazione-chiave-del-contatore.md)
>   (la chiave e il seme del secchio nuovo),
>   [brief-be-fe-crud-registri-di-numerazione](brief-be-fe-crud-registri-di-numerazione.md) (il
>   «guard dei progressivi» che nomina è quello della disattivazione). Nessuno ha deciso di lasciare la tabella
>   scrivibile: il tema non è mai stato posto.
>
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti` su `vendite.registri_fatturazione_progressivi`,
> `vendite.fn_get_next_progressivo`, `vendite.registri_fatturazione`, 2026-12-21):
>
> * [numerazione-documenti-e-codici](../../../guide/numerazione-documenti-e-codici.md): **guida indietro**, da
>   aggiornare nel giro. Il §6.7 dice che un contatore non torna mai indietro, ed è vero del motore; non dice che la
>   tabella oggi lo lascia abbassare. Dopo il giro lo dirà della tabella. ⚠️ (2026-12-22) È indietro anche su un
>   secondo punto: dice che la regola del massimo emesso «vale per un registro nuovo», ma il seme del motore legge solo
>   i contatori dello **stesso** registro; la regola sui documenti storici l'ha applicata una volta il `20260831-39`.
>   Il residuo è nel §3.4.
> * [fatturazione](../../../guide/fatturazione.md): **coerente**. Descrive il contatore come transazionale (riga 1231 al
>   2026-12-21), non come immutabile. Dice anche che dopo la DEFINITIVA non si torna indietro e che ciò che è uscito
>   si ripara con la nota di credito: è la base della motivazione di Q-1 (§4.1).
> * [automazione-db](../../../guide/automazione-db.md): ~~coerente, nomina il registro e non i contatori~~ ⚠️
>   (2026-12-22) **coerente, e decide la forma del giro**: DELETE_BLOCK (§4.4) e LOCK_COLUMNS coprono Q-2 e Q-3 senza
>   un guard scritto a mano (§4). La tabella è già nell'ambito delle automazioni: ha `a09` e `a10` generati.
> * (2026-12-22, rilanciato sui file e sugli oggetti del giro)
>   [architettura-permessi-e-autorizzazioni](../../../guide/architettura-permessi-e-autorizzazioni.md): **coerente**.
>   La porta del giro passa da `script.fn_porta_manutenzione_aperta`, come §7.4 chiede a una porta di manutenzione: non
>   è un'eccezione «con la sola GUC». Le altre guide dell'elenco nominano `fn_log_and_raise_error` o i cataloghi
>   degli errori, che il giro usa senza cambiarli.
> * Note di dominio: nessuna.
> * (2026-12-22, verifica critica, `--oggetti` sugli oggetti nuovi del giro e sui due registri del framework)
>   [distinta-dei-kit](../../../guide/distinta-dei-kit.md), [unita-di-misura](../../../guide/unita-di-misura.md),
>   [presidi-e-registri-del-debito](../../../guide/presidi-e-registri-del-debito.md) e le note `magazzino/_documenti-interni`
>   e `magazzino/_verbi-di-scrittura`: **coerenti**. Nominano il registro dei lucchetti per le loro tabelle, e il giro
>   lo usa senza cambiarlo.
> * (2026-12-22, dopo l'apply: `--oggetti` sui sei oggetti del giro, più una ricerca per parola nelle guide su
>   contatore, numerazione, progressivo, buchi, riallineamento)
>   * [automazione-db](../../../guide/automazione-db.md) «Le porte di manutenzione»: **era indietro**, elencava le porte
>     di due guard di `vendite` e non quella del guard nuovo. Aggiornata;
>   * [numerazione-documenti-e-codici](../../../guide/numerazione-documenti-e-codici.md): il guard era un nome orfano,
>     ora è nel «Vedi anche». Il §6.7 dice anche che l'anno nuovo, sotto `ANNUALE`, riparte da 1;
>   * [fatturazione](../../../guide/fatturazione.md) (il contatore transazionale, l'advisory lock),
>     [cruscotti-fatturazione](../../../guide/cruscotti-fatturazione.md) §7.2 (il numero non si riusa e non si buca),
>     [gestione-dei-pagamenti](../../../guide/gestione-dei-pagamenti.md) (il codice della distinta dal registro),
>     [gestione-ddt](../../../guide/gestione-ddt.md) §15.2 (il numero all'emissione): **coerenti**;
>   * fuori dalle guide, la pagina `manual/` di `fn_get_next_progressivo` era indietro su tre punti: il secchio nuovo
>     «creato con `last_numero = 0`» (superato dal seme, `20260908-10`), i buchi «in caso di rollback» (il numero fa
>     rollback col documento), e lock e seme non ancora nelle due sedi. Aggiornata, con la sezione rev 2026-12-22.

## 1. Il problema

Un documento numerato su un registro prende il suo numero da `vendite.registri_fatturazione_progressivi`: una riga
per registro, anno e serie, con `last_numero`, l'ultimo numero consegnato. Se `last_numero` scende, il numero dopo è
uno **già consegnato**.

Il vincolo di unicità del documento non sempre lo vede. Sta su registro, anno, serie e numero, e i documenti nati
prima dei registri hanno il registro vuoto: una riga vuota e una piena non collidono mai (guida §6.7). È il difetto
che il `20260831-39` ha riparato una volta, riallineando i contatori al massimo emesso.

## 2. Cosa c'è oggi (2026-12-21)

* **Il motore va solo avanti.** `vendite.fn_get_next_progressivo`, sotto lock, fa `last_numero + 1`, e porta
  `ultima_data` avanti con `GREATEST`. ~~Un contatore nuovo nasce dal massimo degli altri contatori dello stesso
  registro e della stessa serie, non da zero.~~ ⚠️ (2026-12-22) Il seme è più stretto: un contatore nuovo nasce dal
  massimo dei contatori dello stesso registro e della stessa serie **che possono collidere con lui**. Per un secchio
  continuo (`anno = 0`) sono tutti; per un secchio d'anno solo il secchio continuo, se c'è. Sotto `ANNUALE`, senza
  secchio continuo, il seme è 0.
* **`ultima_data` è il pavimento del cancello fiscale delle date** (guida §6.3): la legge
  `vendite.fn_get_pavimento_sequenza`. La pagina `manual/` della tabella dice già che «non arretra mai», ma anche lì
  la garanzia la dà il motore e non la tabella.
* **Il riallineamento una tantum**, `20260831-39`: `GREATEST` col massimo già emesso dai documenti storici.
* **Un presidio sui dati**: il test 4 di `vendite/test-numero-prefisso-registro-v1` verifica che nessun contatore sia
  sotto il massimo emesso. Guarda le righe presenti: su un database vuoto passa senza provare niente.
* **Nessun guard sulla tabella.** I trigger sono due: `script.trgfn_padri_esistenti` e
  `dbops.trgfn_child_requires_active_parent` verso il registro. Il ruolo dell'app ha i diritti di scrittura come
  sulle altre tabelle.

⇒ ~~Passano tre scritture~~ ⚠️ (2026-12-22) Passano cinque scritture, e ognuna ridà un numero già consegnato o
toglie il pavimento delle date:

1. `UPDATE … SET last_numero = <meno di adesso>`;
2. `DELETE` di un contatore che ha numerato: il motore lo ricrea col seme, che sotto `ANNUALE` vale quasi sempre 0
   (punto sopra), e la riga nuova ha `ultima_data` a `NULL`, cioè **senza pavimento**;
3. `UPDATE` della chiave (`registro_id`, `anno`, `serie`): il contatore si sposta, e quello che lascia riparte come
   nel punto 2;
4. *(aggiunto il 2026-12-22)* `UPDATE … SET ultima_data = <prima di adesso o NULL>`: il numero non si ripete, ma una
   fattura si può retrodatare sotto l'ultima numerata;
5. *(aggiunto il 2026-12-22)* `INSERT` diretto di un secchio che non c'è ancora, sotto il seme: per esempio il secchio
   continuo (`anno = 0`) messo a 0 prima che il motore lo crei, dopo un cambio di `reset_policy`. Il motore lo trova e
   prosegue da lì.

Il motore non fa nessuna delle cinque. Serve un codice nuovo che scriva sulla tabella senza passare da lui, o un
intervento a mano. Il modello lo ammette, quindi si chiude ora (regola zero).

⚠️ Il `TRUNCATE` non è fra le cinque per l'app: i grant di `90_end` le concedono `SELECT, INSERT, UPDATE, DELETE`
e non il `TRUNCATE`. Il giro lo verifica sul catalogo con `has_table_privilege`, e non lo dà per scontato. Il diritto
ce l'ha il proprietario della tabella, che ha anche `DISABLE TRIGGER`: è Q-6.

**Perché i permessi non bastano** (vicolo cieco, 2026-12-22): il motore è `SECURITY INVOKER`, quindi l'app deve
avere `INSERT` e `UPDATE`. Togliere all'app il `DELETE` non ferma la cascata dal registro, e un `REVOKE` a
`zeroerp_app` fuori dal giro dei grant è vietato (linee-guida-sql §11.8). Servono i trigger.

## 3. Censimento (2026-12-21)

### 3.1 Chi scrive la tabella, nel DB

* `vendite.fn_get_next_progressivo`: `INSERT` del contatore nuovo e `UPDATE` a `last_numero + 1`. Non abbassa e non
  cancella.
* `20260831-39`: `GREATEST`, solo verso l'alto. Già applicato.
* `20260825-10`: riempie `ultima_data`, non tocca `last_numero`. Già applicato.
* ⚠️ (2026-12-22) «Già applicato» vale per dbdev, non per un database ricostruito da zero, dove i due changeSet
  rigirano. Il `20260825-10` sta in `80_data`, quindi gira **dopo** `20_code` e attraversa il guard nuovo. Deve
  passare perché porta `ultima_data` da `NULL` a un valore, ma lo dice la prova, non questa riga. Il `20260831-39`
  sta in `00_schema` e gira prima che il trigger esista. Lo chiedono le linee guida trigger, §«I trigger generati»:
  un trigger nuovo passa anche dai seed già scritti.
* La FK `fk_registri_progressivi_registro` è `ON DELETE CASCADE`: **cancellare un registro cancella i suoi
  contatori** (Q-2).

### 3.2 Il backend

Legge e basta: `backend/apps/vendite/db/registri_repository.py`, una `SELECT` (riga 336 al 2026-12-21). Censito in
lettura dalla sessione DB. Nessuna richiesta al team BE/FE.

### 3.3 I pgTAP che scrivono la tabella

| pgTAP | Scrittura | Col guard |
| --- | --- | --- |
| `script/test-fn-check-registro-disattivabile-v1` | `UPDATE … SET attivo = false` | passa (Q-4) |
| `vendite/test-documenti-numerazione-trasloco-v1` | `UPDATE … SET attivo = false` | passa (Q-4) |
| `vendite/test-registri-motore-trasloco-v1` | `UPDATE … SET last_numero = 99`, da un valore più basso | passa: sale |
| `vendite/test-registri-progressivi` | `DELETE` nella pulizia finale | da togliere: il test chiude in `ROLLBACK` |
| `vendite/test-limite-emissione-v1` | `DELETE` nella pulizia finale | da togliere: il test chiude in `ROLLBACK` |
| `vendite/test-ricalcola-riepiloghi-iva` | `DELETE` nella pulizia finale | da togliere: il test chiude in `ROLLBACK` |
| `vendite/test-fatture-righe-esigibilita-split` | `DELETE` nella pulizia finale | da togliere: il test chiude in `ROLLBACK` |

Le quattro pulizie cancellano anche il registro, quindi con Q-2 accolta si fermerebbero pure lì. Che i quattro test
aprano con `BEGIN` e chiudano con `ROLLBACK` è verificato sul file; che la pulizia sia davvero superflua lo dice la
prova del giro.

⚠️ (2026-12-22) **La ricerca per nome della tabella non vede le cascate.** Chi cancella un registro cancella i suoi
contatori senza nominarli. In più, cercando `DELETE FROM vendite.registri_fatturazione` in `db/pgtap`:

| pgTAP | Scrittura | Col guard |
| --- | --- | --- |
| `vendite/test-famiglie-documento-crud-v1` (riga 258) | `DELETE` dei registri `PGTAP-FAM` | passa: quei registri non numerano, quindi non hanno contatori. Lo conferma la prova |

Il giro ripete la ricerca in due passi, come chiedono le linee guida trigger: i file che nominano la tabella o il
registro, e poi fra quelli chi scrive. La ricerca va fatta anche sugli elenchi che vanno a capo.

### 3.4 Fuori perimetro, dichiarato

Le sequenze di database dei codici automatici (`config.sistema_codici`, `script.fn_generate_codice`): un `setval` le
abbassa allo stesso modo, ma non sono righe di una tabella e un trigger non le vede. Se vanno presidiate è un'altra
decisione. ➡️ Alla chiusura (2026-12-22) è nel registro dei residui.

Aggiunti il 2026-12-22:

* **La finestra fra DEFINITIVA e INVIATA.** La fattura riceve il numero entrando in DEFINITIVA e va allo SDI nello
  step dopo. Un errore trovato in mezzo oggi si ripara solo con la nota di credito. Il rimedio giusto è correggere
  il contenuto **tenendo numero e data** (§4.1): è uno sviluppo sulla macchina a stati della fattura, non sul
  contatore, e **si apre a parte** (Tid, 2026-12-22), insieme alla procedura che libera i numeri (§4.1). ➡️ Dal
  2026-12-22 in [brief-db-fattura-numerata-non-inviata](../../work-in-progress/brief-db-fattura-numerata-non-inviata.md).
* **Il registro nuovo della guida §6.7.** Un registro nuovo nasce dal seme, cioè da 0, non dal massimo emesso
  dall'azienda. Il varco è già stretto: la coppia prefisso+suffisso è unica dentro l'emittente (pagina `manual/` di
  `registri_fatturazione`), e cancellare e ricreare un registro che ha numerato lo chiude Q-2. Restano due registri
  della stessa azienda entrambi **senza** prefisso né suffisso, che il vincolo parziale lascia convivere con la
  stessa forma. Va segnalato a Tid. ➡️ Alla chiusura (2026-12-22) è nel registro dei residui. Nel giro la guida si corregge: deve dire che cosa fa il motore, non promettere
  di più.
* **`attivo` non ferma il motore.** `fn_get_next_progressivo` non filtra `attivo`: un contatore spento continua a
  numerare. È coerente con Q-4, perché spegnere serve a spegnere il registro, ma va dichiarato nella pagina
  `manual/`.
* **Il `COMMENT` della tabella è stantio**: dice «registro/anno[/mese]/serie», e il mese è stato tolto il 2026-09-01.
  Si corregge nel giro.

### 3.5 I lettori DB che contano sulla proprietà (2026-12-22)

Il giro **aggiunge** una garanzia, non ne ritira una. I lettori servono a dire **cosa si rompe** oggi senza di lei,
che è l'argomento del brief:

| Lettore | Che cosa legge | Che cosa si rompe se il valore scende |
| --- | --- | --- |
| `vendite.fn_get_next_progressivo` | `last_numero`, e il massimo dei secchi per il seme | ridà un numero già consegnato |
| `vendite.fn_get_pavimento_sequenza` (e da lui `fn_get_pavimento_data_documento`) | `max(ultima_data)` sul registro e sulla serie | il cancello delle date si apre: una fattura si retrodata |
| `script.fn_check_registro_forma_modificabile` | `last_numero > 0` | un contatore riportato a 0 riapre prefisso, suffisso e lunghezza di un registro che ha numerato |
| `script.fn_check_registro_disattivabile` | `attivo` | niente: Q-4 lascia `attivo` libero |

Le altre funzioni che nominano la tabella (`fn_get_pavimento_lotto`, `fn_get_data_minima_numerabile_lotto`,
`fn_calcola_data_documento`, `fn_imposta_data_documento_lotto`) le legge il giro, per dire per ognuna se dipende dalla
proprietà e perché.

## 4. Le decisioni per Tid

Ognuna con la proposta della sessione DB. ✅ **Q-1 … Q-6 accolte da Tid come proposte, 2026-12-22.**

> ⚠️ **Superata il 2026-12-22**, dalla lista riscritta qui sotto. La prima stesura, per la storia:
>
> * ~~Q-1. `last_numero` non scende mai, per nessuno, neanche per il migratore o il super admin.~~ Non regge: il
>   proprietario ha `TRUNCATE` e `DISABLE TRIGGER`, e un trigger di riga non vede il primo (Q-6). Ignorava inoltre
>   `ultima_data`.
> * ~~Q-2. Un contatore con `last_numero > 0` non si cancella; uno a 0 sì.~~ Il ramo «a 0» non ha casi nel modello:
>   il motore crea e incrementa nella stessa chiamata, e un contatore a 0 nasce solo da un `INSERT` diretto.
>   Condizionarlo avrebbe chiesto un guard a mano dove il framework ha DELETE_BLOCK.
> * ~~Q-3. La chiave non si cambia, su un contatore che ha numerato.~~ Stesso motivo: il motore non cambia mai la
>   chiave, quindi la condizione non serve, e LOCK_COLUMNS la ferma senza codice scritto a mano.
> * ~~Q-4. `attivo` resta modificabile, e lo fanno due pgTAP.~~ La decisione resta; il motivo «lo fanno due pgTAP»
>   era colore (regola zero) e se ne va.
> * ~~Il codice d'errore nuovo, uno o uno per caso.~~ Il framework porta i suoi codici. Ne resta uno nuovo, quello
>   del guard di monotonia.

* **Q-1. `last_numero` e `ultima_data` non scendono mai, dall'applicazione?** *Proposta:* sì. `last_numero` sale
  soltanto. `ultima_data` sale soltanto, e un `NULL` può diventare una data ma non il contrario. È un guard scritto a
  mano su `UPDATE`, perché nessun building block del framework fa la monotonia. La fase la sceglie il giro con le
  linee guida trigger: il valore può cambiare, quindi non è un `a03`. La motivazione e le eccezioni sono nel §4.1.
* **Q-2. Un contatore non si cancella, nemmeno per cascata dal registro?** *Proposta:* sì, con **DELETE_BLOCK**
  (automazione-db §4.4): una riga nel registro del framework, nessun guard a mano. Il trigger è `BEFORE DELETE` di
  riga e scatta anche sulla cascata da `fk_registri_progressivi_registro`. Ne discende che un registro che ha
  numerato non si cancella, coerente con la regola che già non lo lascia spegnere
  (`script.fn_check_registro_disattivabile`). La porta di manutenzione del migratore resta, come su ogni tabella
  del framework (Q-6).
* **Q-3. La chiave del contatore (`registro_id`, `anno`, `serie`) non si cambia?** *Proposta:* sì, senza condizioni,
  con **LOCK_COLUMNS** sulle tre colonne, dichiarate nel registro dei lucchetti con un codice di classe
  `CONFLITTO_STATO` (automazione-db: «una colonna che è identità ha un codice suo»). Il motore non cambia mai la
  chiave.
* **Q-4. `attivo` resta modificabile?** *Proposta:* sì. Spegnere i contatori è il passo che il modello chiede prima
  di spegnere il registro («figli prima, padre poi», `script.fn_check_registro_disattivabile`).
* **Q-5. Un `INSERT` diretto parte almeno dal seme?** *Proposta:* sì. Il guard su `INSERT` chiede
  `last_numero >= seme`. Il seme oggi è scritto dentro il motore: si **estrae** in una funzione che il motore e il
  guard chiamano tutti e due (regola del 2), e il motore la usa nello stesso giro. Due copie del criterio
  «quali secchi possono collidere» prima o poi divergono.
* **Q-6. Il proprietario della tabella?** *Proposta:* la porta del migratore resta, dichiarata, come per
  DELETE_BLOCK e LOCK_COLUMNS: il proprietario può comunque fare `DISABLE TRIGGER`, quindi un «nessuno» non si
  potrebbe far rispettare. Una correzione fatta da lì è un changeSet motivato, come il `20260831-39`. L'alternativa è
  un `BEFORE TRUNCATE` sul modello di `dbops.emittente_modi` (`20261107-35`), che però ferma solo il `TRUNCATE` e non
  il `DISABLE TRIGGER`.

Il codice d'errore del guard di monotonia, uno per `last_numero` e `ultima_data` oppure uno per colonna, lo propone la
sessione DB nel giro, col suo messaggio a catalogo.

### 4.1 Perché il contatore non torna indietro neanche dopo un errore (2026-12-22)

Il dubbio di Tid: «dopo la numerazione si sono commessi errori, e il numeratore va riportato indietro». Le risposte
dipendono da quando è avvenuto l'errore:

| Quando | Rimedio | Il contatore |
| --- | --- | --- |
| L'errore avviene **durante** la numerazione | rollback: il motore è transazionale (guida fatturazione, §«Perché prima del progressivo») | torna indietro da solo, senza buchi |
| La fattura è **numerata (DEFINITIVA)** e non ancora inviata | si corregge il contenuto **tenendo numero e data** | non si muove. È lo sviluppo che si apre a parte (§3.4) |
| La fattura è **scartata dallo SDI** | si rimanda corretta con lo stesso numero e la stessa data (prassi fiscale, da confermare col commercialista) | non si muove |
| La fattura è **arrivata allo SDI** | non si tocca (Tid, 2026-12-22): nota di credito e fattura nuova | va avanti. Resta un salto, che la guida accetta |

Quasi sempre l'errore sta nel **contenuto** (righe, IVA, rate, cliente) e non nel numero. Abbassare il contatore non
lo corregge, e il contatore non sa se il numero che libera è già uscito.

**Alternativa valutata e lasciata a Tid: liberare il numero.** Un verbo «annulla l'ultima numerata non inviata»
toglierebbe il numero alla fattura e riporterebbe indietro il contatore di uno, nella stessa transazione e sotto lo
stesso lock. Ha tre limiti:

* vale solo per le **ultime** fatture della sequenza: un numero in mezzo non si riusa;
* serve solo quando l'errore è nel numero stesso (registro, serie, anno);
* il guard dovrebbe lasciar passare quella sola discesa, e per riconoscerla dovrebbe leggere i documenti, che hanno
  la RLS e stanno su sei famiglie.

È un cambio di modello: revoca «dopo la DEFINITIVA non si torna indietro» (guida fatturazione). Non entra in questo
giro.

⚠️ **Superata in parte il 2026-12-22: Tid vuole la procedura di recupero, come sviluppo a parte.** La regola che ha
dato:

> Una procedura eccezionale toglie il numero alle fatture, che tornano senza numero. Parte **in ordine dalla più
> grande emessa** e scende, e **solo sulle fatture non inviate**. Esempio: numerate 1 … 200, la 180 è stata inviata
> allo SDI. Si possono liberare solo le fatture 181 … 200.

Detto come regola: si libera solo una **coda** della sequenza, sopra il numero più alto già inviato, dall'alto in
giù, senza buchi. Il contatore scende all'ultimo numero che resta. È quindi la sola discesa che Q-1 ammetterà, e la
ammetterà quando lo sviluppo a parte la costruisce. Questo giro tiene Q-1 senza eccezioni.

**La forma della procedura** (Tid, 2026-12-22): «una procedura che indica il primo numero liberabile, e poi va in
sequenza fino alla fine». Sono due pezzi, sul modello `fn_check_*` più verbo che il progetto usa già:

1. **la domanda**: per ogni secchio dice il **primo numero liberabile**, cioè il numero più alto già inviato più uno
   (181 nell'esempio), e l'ultimo emesso (200). Non scrive niente. La lista la usa per mostrare la scelta e il motivo
   del limite: «la 180 è stata inviata»;
2. **il verbo**: riceve il secchio e il numero da cui partire, `N`, con `N` almeno uguale al primo liberabile. Libera
   **tutte** le fatture da `N` all'ultima, nessuna esclusa, in una sola transazione e sotto il lock del contatore.
   Rifiuta un `N` sotto il primo liberabile e un `N` oltre l'ultima. Rifiuta anche se, fra la domanda e il verbo, una
   fattura della coda è stata inviata: la condizione si ricontrolla sotto il lock.

Non si sceglie una fattura qualunque della coda: si sceglie **da dove** partire, e il resto viene da sé. Così la coda
liberata non lascia buchi, e il contatore scende a `N − 1`.

Che cosa questo giro lascia pronto, e che cosa resta a quello sviluppo. Sono appunti, non decisioni:

* **la sequenza è il secchio** (`registro`, `anno` del secchio, `serie`): «la più grande» e «l'ultima inviata» si
  cercano lì dentro;
* **«inviata» va definita sullo stato**: INVIATA e ogni stato dopo, non la sola DEFINITIVA. Va deciso se conta anche
  una fattura consegnata al cliente fuori dallo SDI (stampa, mail);
* **la discesa del contatore entra dalla porta del guard di monotonia**, e solo da un verbo: o una porta
  «GUC + proprietario» spenta dentro il verbo DEFINER, o una regola sui dati («non sotto il numero più alto ancora
  assegnato nel secchio»). Il secondo modo legge i documenti, che hanno la RLS;
* **`ultima_data` scende con lui**, alla data più alta fra le fatture che restano numerate nel secchio: altrimenti
  il cancello delle date tiene fermo un pavimento che non c'è più;
* **i secchi seminati da questo**: un secchio nato dal seme di questo, dopo un cambio di `reset_policy`, porta un
  `last_numero` alto. Liberare sotto quel valore riapre la collisione: la coda si ferma anche lì;
* **la fattura che torna senza numero** passa dal guard del numero fiscale (`trgfn_fatture_guard_numero_fiscale`) e
  dalla matrice degli stati (DEFINITIVA → EMESSA, oggi non ammessa). Il lotto che la contiene cambia stato, e vanno
  considerati i satelliti: scadenze, incassi, note di credito che la richiamano;
* **le altre famiglie**: DDT, ordini e resi non vanno allo SDI, e il loro «uscito» è un altro. Lo sviluppo decide se
  la procedura è della sola fattura.

Va nello **stesso brief** della correzione che tiene il numero (§3.4): sono le due strade per la fattura numerata e
non inviata, e un tema fa un brief solo. ➡️ Aperto il 2026-12-22,
[brief-db-fattura-numerata-non-inviata](../../work-in-progress/brief-db-fattura-numerata-non-inviata.md): questi appunti
sono le sue decisioni D-2 … D-7.

## 5. Il giro

Si fa dopo le decisioni del §4.

* [x] Q-1 … Q-6 decise da Tid (2026-12-22)
* [x] Range dei changeSet da Tid: `20261222-01` … `-05` (2026-12-22)
* [x] Lette per intero `linee-guida-trigger.md` e le sezioni di `linee-guida-sql.md` sui guard e sui codici
  d'errore (§5). Lette in automazione-db le sezioni di DELETE_BLOCK (§4.4) e LOCK_COLUMNS (§4.1) (2026-12-22)
* [x] pgTAP rosso che **costruisce** i casi su un registro suo, `vendite/test-registri-progressivi-non-arretrano-v1`
  (2026-12-22):
  * i rifiuti: abbassare `last_numero`, abbassare `ultima_data` o metterla a `NULL`, cancellare un contatore,
    cancellare il registro (cascata), spostare la chiave, inserire un secchio sotto il seme;
  * i gemelli che passano: salire, `ultima_data` da `NULL` a una data, spegnere, inserire dal seme in su, il motore
    che numera e quello che crea il secchio nuovo
* [x] DELETE_BLOCK e LOCK_COLUMNS dichiarati nei registri del framework, coi codici a catalogo. I trigger li monta il
  runner: il passo di `90_end` lo chiama, non scrive un `CREATE TRIGGER` (2026-12-22)
* [x] Il seme estratto dal motore in una funzione sola; il motore la chiama nello stesso giro (2026-12-22). Insieme al
  seme è uscito anche il lock della sequenza (§6.2)
* [x] Il guard di monotonia su `UPDATE` (Q-1) e su `INSERT` (Q-5), coi codici d'errore e i messaggi a catalogo
  (2026-12-22)
* [x] Tolte le quattro pulizie del §3.3; ricerca dei pgTAP in due passi, cascate comprese (§3.3) (2026-12-22)
* [x] I seed passano dal guard su un database da zero: `20260825-10` (§6.3) (2026-12-22)
* [x] I lettori del §3.5, ciascuno con l'esito; `TRUNCATE` dell'app verificato sul catalogo (§6.3) (2026-12-22)
* [x] Prova sullo scratch, coi pgTAP del §3.3 e il test 4 di `test-numero-prefisso-registro-v1` (§6.4) (2026-12-22)
* [x] Pagina `manual/` della tabella (monotonia, `attivo` che non ferma il motore), `COMMENT` della tabella senza il
  mese, guida `numerazione-documenti-e-codici` §6.7 (la tabella non lo lascia abbassare; il registro nuovo, §3.4)
  (2026-12-22)
* [x] I changeSet nel repo coi numeri del range, e l'ultima prova (§6.4) (2026-12-22)
* [x] Verifica critica (2026-12-22, §6.5)
* [x] Applicato da Tid, pgTAP col runner verdi, doc auto-generata rigenerata (§6.6) (2026-12-22)
* [x] Commit, e il brief in `work-done/` (2026-12-22)

## 6. Il giro, 2026-12-22

### 6.1 Che cosa c'è

| Pezzo | Dove | Q |
| --- | --- | --- |
| `vendite.fn_seme_secchio_progressivo`, `vendite.fn_blocca_sequenza_progressivo` | `20261222-01`, `20_code/vendite` | Q-5 |
| il motore che le chiama, e le sue due copie tolte | `20261222-02`, `20_code/vendite` | Q-5 |
| il guard `trg_registri_fatturazione_progressivi_a10_non_arretra_iu`, `BEFORE INSERT OR UPDATE OF last_numero, ultima_data` | `20261222-03`, `20_code/vendite` | Q-1, Q-5, Q-6 |
| il `COMMENT` della tabella | `20261222-04`, `00_schema/vendite` | — |
| i runner DELETE_BLOCK e LOCK_COLUMNS sullo schema `vendite`, subito | `20261222-05`, `90_end` | Q-2, Q-3 |
| `E_CONTATORE_NON_ARRETRA`, `E_CONTATORE_SOTTO_IL_SEME`, `E_CONTATORE_CHIAVE_IMMUTABILE` (id dei messaggi 1741 … 1743) | `codici_errore.csv`, `messaggi_errore.csv` | — |
| tre lucchetti (`registro_id`, `anno`, `serie`) | `automation_lock_columns.csv` | Q-3 |
| il blocco del DELETE, riga 12, porta `zeroerp.maintenance_progressivi` | `automation_delete_block_ruoli.csv` | Q-2, Q-6 |

I nomi dei file sono `20261222-01-create-fn-seme-e-lucchetto-sequenza-progressivo`,
`-02-update-fn-get-next-progressivo-seme-in-sede`, `-03-create-trgfn-progressivi-guard-non-arretra`,
`-04-comment-registri-fatturazione-progressivi`, `-05-provision-progressivi-delete-block-e-lock` (suffisso `-mctit`).
Il `-05` segue la forma di `20261219-22`: su dbdev il `ci_apply` non rigira le automazioni, e senza il passo i
trigger arriverebbero solo col job della sera.

Il guard usa la porta comune, `script.fn_porta_manutenzione_aperta`: la stessa chiave del blocco del DELETE, una porta
sola per la correzione dei contatori.

### 6.2 Una cosa in più rispetto alle decisioni: il lock

Il guard su `INSERT` legge il seme. Se lo leggesse fuori dal lock del motore, un `INSERT` scritto a mano in
concorrenza con una numerazione vedrebbe il massimo di prima, e il contatore potrebbe nascere sotto il numero
appena consegnato. Per questo il guard prende lo **stesso** lock del motore prima di leggere. Copiare la chiave del
lock in due posti avrebbe dato un lock che prima o poi non serializza più niente: anche il lock è uscito dal motore,
in `vendite.fn_blocca_sequenza_progressivo`, con la chiave invariata. Il motore la chiama al posto del suo
`PERFORM`. È una conseguenza di Q-5, non una regola nuova. ✅ Confermata da Tid il 2026-12-22.

Tid chiede, insieme, che con l'anno nuovo la numerazione riparta da 1: il seme lo rispetta. Un contatore d'anno guarda
solo il contatore senza anno della stessa serie, che esiste solo dopo un cambio di politica, e mai quelli degli anni
prima: sotto `ANNUALE` il seme del 2027 è zero. Lo prova il test 4 di `test-secchio-nuovo-seme-v1`, verde prima e dopo
il giro (§6.4). Il guard su `INSERT` lascia nascere il contatore da 1, perché 1 non è sotto zero.

### 6.3 Seed, lettori, `TRUNCATE`

* **`20260825-10`** ha `runOnChange: false`: su dbdev non rigira. Su un database da zero gira in `80_data`, dopo il
  guard, ma non trova contatori, che nascono solo numerando: tocca zero righe. ⚠️ Se rigirasse su un database con
  dei contatori, assegnerebbe `ultima_data` al massimo delle fatture, che può stare sotto il valore di oggi: il
  guard lo rifiuterebbe. È la cosa giusta, perché quel valore abbasserebbe il pavimento.
* **I quattro lettori del §3.5 ancora da esaminare**: `fn_get_pavimento_lotto`, `fn_get_data_minima_numerabile_lotto`,
  `fn_calcola_data_documento`, `fn_imposta_data_documento_lotto` leggono `ultima_data` come pavimento, attraverso
  `fn_get_pavimento_sequenza`. Contano sulla proprietà, e il guard la rende vera: non c'è niente da adeguare.
* **`TRUNCATE`**: `zeroerp_app` non ce l'ha, verificato sul catalogo dello scratch (`has_table_privilege`,
  2026-12-22). Il `DELETE` sì, ed è quello che ferma DELETE_BLOCK.

### 6.4 La prova sullo scratch (2026-12-22)

Prima prova: `scripts/prova_changeset.py` coi cinque changeSet, ancora nello scratchpad, preceduti da una
simulazione delle righe nuove dei quattro CSV (lo scratch aveva i cataloghi ma non le righe di questo giro):

* **il pgTAP nuovo**: rosso senza l'estratto (5 ok, 14 not ok), e con l'estratto 17 ok e 5 not ok. ⚠️ I cinque rossi
  vengono dallo strumento: la prova gira come `zeroerp_owner`, che è la sessione del migratore, e con la GUC accesa
  la porta **si apre**, come deve (test 12 e 13). Il contatore viene abbassato e cancellato davvero, e i test 18 … 20
  cadono a catena. Rifatta la prova con la GUC spenta: 22 ok su 22. I test 12 e 13 li prova il runner di default,
  che è l'applicazione: si verificano dopo l'apply;
* **verdi, identici prima e dopo**: i cinque del §3.3 che si lanciano, compresi i quattro senza pulizie, e i dieci
  che passano dal motore. Fra questi `test-secchio-nuovo-seme-v1`, che prova il seme estratto. Verdi anche i presidi:
  convergenza di DELETE_BLOCK e LOCK_COLUMNS, immutabilità che parla per prima, riferimenti morti, codici e messaggi;
* **`test-numero-prefisso-registro-v1`**: tre rossi (2, 5, 6), identici prima e dopo. Dipendono dai dati: lo scratch
  non ha registri. Il test 4 passa **a vuoto**, ed è il presidio a vuoto del §2;
* ⚠️ **`test-documenti-numerazione-trasloco-v1` non si lancia con lo strumento**: comincia con un blocco `DO`, prima
  del `BEGIN`. Scrive solo `attivo`, che il guard lascia passare. Lo prova il runner dopo l'apply.

Ultima prova, coi file del repo (2026-12-22). Nel frattempo Tid aveva applicato lo scratch (10:41, col `-43` dell'altra
sessione): i quattro CSV sono entrati da `80_data`, e il `ci_apply` ha già montato `a03_lock_columns_upd` e
`a10_delete_block_dlt` sulla tabella. La simulazione dei CSV non serve più. Le tre preCondition del `-05` sono vere.

* il pgTAP nuovo: senza 12 ok / 10 not ok (il blocco del DELETE e i lucchetti ci sono già, il guard no) → con 17 ok
  / 5 not ok, gli stessi cinque della prima prova; con la GUC spenta, 22 su 22;
* verdi e identici prima e dopo: `test-registri-progressivi` 14, `test-limite-emissione-v1` 19,
  `test-ricalcola-riepiloghi-iva` 12, `test-fatture-righe-esigibilita-split` 8, `test-secchio-nuovo-seme-v1` 5,
  `test-registri-motore-trasloco-v1` 9, `test-famiglie-documento-crud-v1` 28, `test-delete-block-convergenza-v1` 18,
  `test-lock-columns-convergenza` 30, `test-data-documento-v1` 17, `test-numero-documento-cifre-esaurite-v1` 5.

### 6.5 La verifica critica (2026-12-22)

Sessione nuova, sui file del repo. I changeSet non sono applicati su dbdev né sullo scratch (`databasechangelog`). Le
righe dei quattro CSV invece sono già su tutti e due, e su dbdev il blocco del DELETE e i lucchetti della chiave sono già
montati: fino all'apply del `-05` manca solo il guard `a10`.

* **Corretto:** il test 21 del pgTAP nuovo guardava solo il seme. Ora guarda anche il lock (§6.2), e sul guard oltre che
  sul motore: tutti e due chiamano le due sedi, e nessuno dei due ricalcola il massimo o riscrive l'advisory lock.
* **Rivisto senza difetti:** il corpo del motore contro la doc auto-generata (cambiano solo il lock e il seme), il nome
  e la fase del trigger (56 caratteri, `a10` dopo il lucchetto `a03`, prima del guard del padre acceso), `UPDATE OF`
  (nessun altro `BEFORE` scrive le due colonne), l'ordine da zero (il `-04` gira in `00_schema` sopra una tabella che
  c'è già, le preCondition del `-05` leggono `80_data`, che gira prima di `90_end`), `EXECUTE` dell'app sulle due
  funzioni nuove (privilegi di default dello schema `vendite`), campi e id dei CSV (messaggi 1741 … 1743, nessun
  doppio). Nessuno nel backend e nessuna funzione del DB cancella un registro o un contatore. Il pannello generico
  non ha i registri.
* **Prova:** pgTAP nuovo 17 ok / 5 not ok come migratore, cioè i cinque rossi del §6.4; 22 su 22 con la GUC spenta.
  Pre-commit verde sui file del perimetro, e anche `guardrail_pgtap_testo_catalogo`.

### 6.6 L'apply (2026-12-22)

Applicato da Tid su dbdev (`zeroerp`, 10:59) e sullo scratch (`zeroerp_ruoli`, 11:00): i cinque changeSet sono in
`databasechangelog` su tutti e due. Sulla tabella ci sono il lucchetto `a03_lock_columns_upd`, il blocco del DELETE
`a10_delete_block_dlt` e il guard `a10_non_arretra_iu`. Ci sono le due funzioni nuove, e il motore chiama il seme senza
ricalcolare il massimo (catalogo letto il 2026-12-22).

I pgTAP col runner sono verdi, secondo Tid: anche i test 12 e 13 del pgTAP nuovo, che lo strumento di prova non poteva
provare (§6.4), e `test-documenti-numerazione-trasloco-v1`. La doc auto-generata è rigenerata: le pagine nuove di
`fn_seme_secchio_progressivo`, `fn_blocca_sequenza_progressivo` e
`trgfn_registri_fatturazione_progressivi_guard_non_arretra`, e quelle aggiornate del motore, della tabella e
dell'indice di `vendite`.

### 6.7 La firma del motore ri-ancorata, `20261222-06` (2026-12-22)

I guardrail lanciati prima del commit hanno trovato un difetto del `-02`, che né la prova né la verifica critica avevano
visto. Il corpo del motore era preso dalla doc auto-generata, che scioglie i `%TYPE` della firma nei tipi nudi: persi
quelli di `p_registro_id`, `p_data`, `p_competenza_mese` e `p_famiglia_documento`, e il commento che spiega
`p_fattura_id bigint` (`guardrail_forme_changeset`, regole `type-perso` e `id-senza-type`). Il catalogo non cambia,
perché il tipo sciolto è quello di allora; la fonte sì.

Il `-02` era già applicato, e correggerlo sul posto ne avrebbe cambiato il checksum. Stessa forma del
`20261125-38`/`-47`: il `-02` dichiara in testa le due eccezioni come debito chiuso (commenti `#`, fuori dal checksum),
e il `-06` (numero da Tid) ricrea la funzione con la firma di `20261115-16` riga per riga e il corpo del `-02`
identico, verificato sul testo. Prova sullo scratch: `test-limite-emissione-v1` 19, `test-data-documento-v1` 17 e il
pgTAP nuovo con la porta spenta 22, identici prima e dopo. `test-registri-progressivi` lo strumento non l'ha lanciato:
lo scratch era occupato da un'altra sessione.

Applicato da Tid su dbdev il 2026-12-22 (11:19), coi pgTAP verdi; sullo scratch va applicato col prossimo giro. La doc
auto-generata non cambia, perché mostra la firma sciolta dal catalogo.

