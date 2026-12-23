# Linee guida Trigger (PostgreSQL + Liquibase)

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> **Destinatari**: chi scrive o modifica un trigger o una funzione trigger
>
> **Vedi anche**:
>
> * [Linee guida SQL](linee-guida-sql.md) — §5 check e guard, `fn_log_and_raise_error`; §11.5 il divieto di DDL sui trigger generati
> * [Framework di automazione DB](/guide/automazione-db) — i trigger che il database genera da solo (audit, `tx_id`, storico, ATTIVO, lucchetti)

---

## Scopo

Questa pagina è la sede unica delle regole sui **trigger** e sulle **funzioni trigger**: come si
chiamano, in che ordine scattano, su quali eventi, e i casi in cui un trigger scritto bene sulla
carta lascia passare quello che doveva fermare.

Prima di scrivere un trigger, una domanda: **lo genera già il framework?** Audit, `tx_id`, storico,
ATTIVO, lucchetti di colonna, regola del periodo, codice in maiuscolo, chiave che il padre non ha li monta il giro
delle automazioni, dalla struttura della tabella. Quelli non si scrivono a mano (vedi [I trigger generati](#i-trigger-generati)).

---

## Il nome del trigger

```text
trg_<schema_opzionale>_<tabella>_<fase>_<descrizione_breve>_<eventi>
```

| Parte                | Regola                                                                                                  |
| -------------------- | ------------------------------------------------------------------------------------------------------- |
| `trg_`               | sempre                                                                                                  |
| `<schema_opzionale>` | solo se esiste una tabella con lo stesso nome in un altro schema, e **mai** su una tabella storicizzata (vedi sotto) |
| `<tabella>`          | il nome della tabella                                                                                   |
| `<fase>`             | l'ordine di esecuzione, vedi sotto                                                                      |
| `<descrizione_breve>`| snake_case, verbo + oggetto: `guard_codice_forma`, `set_validita`, `only_allowed_tipi`                  |
| `<eventi>`           | `ins`, `upd`, `dlt`, combinati in quest'ordine: `ins_upd`, `upd_dlt`, `ins_upd_dlt`                       |

⛔ **Il prefisso rompe la fase.** PostgreSQL ordina i trigger per nome intero, e la fase governa
l'ordine solo se tutti i nomi della tabella cominciano allo stesso modo: `trg_vendite_fatture_a10_…`
viene dopo `trg_fatture_z50_…` perché «v» viene dopo «f», non per la fase. I trigger generati
(audit, `tx_id`, lucchetti, ATTIVO) non portano lo schema: un trigger scritto a mano col prefisso
finisce in un punto qualsiasi rispetto a loro, e un guard che legge una colonna risolta da un
altro trigger può trovarla non ancora scritta (vedi «Chi legge una colonna gira dopo chi la
risolve», più sotto). Su una tabella storicizzata il prefisso non si mette mai: ogni tabella
storicizzata ha un'omonima in `storico`, quindi la regola qui sopra lo ammetterebbe sempre. Il
nome di un trigger è già unico per tabella: lo schema serve solo a chi legge. Lo stesso vale per un
nome che comincia con un'altra parola o con il nome della tabella accorciato.

⚠️ **63 caratteri.** PostgreSQL tronca i nomi più lunghi; il framework, sui trigger che genera, tronca
e aggiunge un hash. Un trigger scritto a mano che col nome intero della tabella supera i 63 caratteri
non accorcia la tabella: accorcia la descrizione e scrive gli eventi in iniziali, nello stesso ordine
(`iud`, `iu`, `u`): `trg_offerte_commerciali_eccezioni_componenti_a10_guard_bom_iu`. Un nome generato si scrive in un documento o in un test **solo dopo averlo letto**
su `pg_trigger`; in un pgTAP si cerca per **funzione e argomenti**, non per nome.

⚠️ **Il nome generato dipende anche dal database su cui nasce.** Il trigger del lato «in uscita»
della provenienza (`dbops.fn_sorgente_converge_uscita`) mette lo schema nel nome solo se in quel
momento esiste un'altra tabella con lo stesso nome, e chi è già montato non viene rinominato: lo
stesso trigger può chiamarsi in due modi su due database. Un test non lo nomina mai.

⛔ **Un trigger si rimonta per funzione, non per nome.** `DROP TRIGGER IF EXISTS <nome nuovo>` seguito
da `CREATE TRIGGER` lascia in piedi il montaggio col nome storico sui database dove la rinomina non
è mai avvenuta (uno ricostruito da zero che ha saltato quel changeSet), e i due trigger scattano
entrambi. Prima di rimontare si leggono i montaggi della funzione sulla tabella (`pg_trigger.tgfoid`)
su un database nato da zero, e si tolgono con `IF EXISTS` tutti i nomi, storici compresi.

---

## La fase: l'ordine di esecuzione

PostgreSQL esegue i trigger dello stesso momento (`BEFORE` o `AFTER`, per riga) in **ordine
alfabetico di nome**. La fase è il modo di governarlo: la **lettera** dice la zona, il **numero**
ordina dentro la zona.

| Fase       | Zona e uso                                                                                                                                  |
| ---------- | ------------------------------------------------------------------------------------------------------------------------------------------- |
| `a00`      | **il seed di primo impianto**, generato: scatta per primo, così chi viene dopo vede i valori che ha scritto                                 |
| `a01`      | **la forma del valore e i default proposti all'`INSERT`**: riscrive un valore nella forma che guard, indici e lucchetti confrontano (maiuscole, spazi tolti, vuoto → `NULL`), prima di chiunque lo giudichi. Non solleva |
| `a03`      | **non si tocca MAI**: nessuno stato riapre la colonna o la riga (lucchetti di colonna generati, numero assegnato, chiave immutabile, snapshot della stampa) |
| `a05`      | **non si tocca IN QUESTO STATO, o non da questa strada**: documento fuori bozza, righe congelate dalla testata, solo dal verbo, solo dal proprietario |
| `a09`      | **chiave che il padre non ha**, generato (PADRI_ESISTENTI)                                                                                  |
| `a10`      | **verifica e blocco**: i guard della validità del valore nuovo. Se la regola non è rispettata, sollevano l'errore e l'operazione non passa |
| `a15`, `a20` | **derivazioni e normalizzazioni** che vengono dopo i guard: un valore calcolato da altri (`set_validita`, `set_periodo`)                  |
| `m10` … `m50` | passi intermedi (per esempio `m50` per la scadenza `cleanup_at` alla nascita)                                                           |
| `z10` … `z95` | **effetti finali**, a valle di tutto; `z90` è il nome dello storico, generato, che però è `AFTER` e scatta dopo ogni `BEFORE`          |

⭐ **Fra due guard che possono rifiutare la stessa riga, parla quello col nome minore**, e la frase
che l'operatore legge è la sua. Prima l'immutabilità, poi la validità del valore nuovo: se una cosa
non si può cambiare, dire che il valore nuovo era sbagliato manda l'operatore a correggere la cosa
sbagliata. Si governa col nome (`a03` prima di `a05`, `a05` prima di `a10`, e dentro `a10` l'alfabeto
della descrizione) e si presidia con un pgTAP che asserisce **la frase** (`throws_like`), così un
rinomina futura diventa rossa.

⭐ **`a03` o `a05`: c'è un verbo che riporta la riga in uno stato dove la colonna si cambia?** No →
`a03`. Sì, o la regola dice da quale strada si scrive → `a05`. Fra due immutabilità parla prima quella
che vale sempre: su una riga di un ordine confermato, la colonna che non cambia mai riceve «non si
cambia», non «documento fuori bozza». Una porta di manutenzione (una GUC dell'amministratore, una
funzione di correzione) non fa di un guard un `a05`: il lucchetto di colonna generato ne ha una ed è
`a03`. Dentro `a05` l'ordine fra un lucchetto di stato e una regola di
strada resta all'alfabeto: nessuna delle due frasi manda l'operatore su una strada inutile. La forma
di un codice non è immutabilità: la normalizzazione sta in `a01`, il giudizio in `a15`, dopo i generatori
del codice (`a10`).

⛔ **La fase conta solo dietro il prefisso giusto.** PostgreSQL ordina il nome intero, byte per byte:
un trigger col prefisso accorciato (`trg_emittenti_fiscali_ba_…` sulla tabella
`emittenti_fiscali_billing_account`) ordina prima di `trg_emittenti_fiscali_billing_account_a03_…`
qualunque sia la sua fase. Il prefisso è il nome intero della tabella. Lo presidia
`dbops/test-immutabilita-parla-per-prima-v1`: nessun `BEFORE UPDATE` ordina prima del lucchetto di
colonna della sua tabella, tranne `a00` … `a03`, e ogni guard d'immutabilità scritto a mano porta
`trg_<tabella>_a03_` o `trg_<tabella>_a05_`, da un elenco chiuso per funzione. Restano col prefisso
accorciato solo trigger generati, che non si rinominano a mano (audit e `tx_id` di
`offerte_commerciali_eccezioni_componenti`): non sollevano, e i test che cercano «chi parla per
primo» li escludono per funzione.

⛔ **Chi legge una colonna gira dopo chi la risolve.** Un `BEFORE` che legge `NEW.colonna` la vede
com'è **prima** dei trigger che vengono dopo di lui in ordine alfabetico. Un trigger senza fase nel
nome (`trg_<tabella>_normalize_…`, `…_gen_tx_id_…`) ordina dopo tutti gli `_a…_`: un guard o un
default `a10` che legge l'emittente risolto dal normalize, o il `tx_id`, lo trova `NULL`. Prima di
agganciare un `BEFORE` si cerca fra i `BEFORE` della tabella chi scrive le colonne che legge, e si
sceglie la fase perché venga dopo (`z10`). Si presidia con un pgTAP di forma (il `tgname` del
lettore, confrontato in `COLLATE "C"`, è maggiore di quello del risolutore) e con un test di
comportamento che passa dal percorso reale, non da un helper che scrive la colonna in modo esplicito.

⭐ **`a01` è per la forma del valore, non per il suo significato.** Un `a01` non decide niente e non
solleva: rende uguali due scritture dello stesso dato («rssmra…» e «RSSMRA…», «» e `NULL`), così
l'immutabilità non vede un cambio dove non c'è e la presenza non vede un valore dove c'è solo uno
spazio. Una regola sola per ogni strada di scrittura: il verbo e il backend non ricopiano la
normalizzazione. Il codice in maiuscolo lo normalizza la regola generata CODICE_MAIUSCOLO, in `a01`:
un trigger scritto a mano non ne fa una copia.

⭐ **Un default che può non trovare il valore si monta in due passaggi.** Una funzione, due montaggi,
l'argomento dice il passaggio, come CODICE_MAIUSCOLO: `forma` in `a01` propone il valore se lo trova e
altrimenti lascia `NULL`, senza sollevare; `giudizio` in `a10` solleva se è ancora `NULL`. Così il guard
`a03`/`a05` giudica la riga col valore che avrà, e l'errore «non trovato» parla dopo l'immutabilità.
L'argomento non ha default: senza, o diverso, solleva `E_TRIGGER_ARGOMENTI_INVALIDI`. La ricerca è una
sola, senza errore, e il resolver che solleva la chiama. Primo caso:
`pratiche.trgfn_template_flussi_default_definizione` (`pratiche.fn_definizione_pubblicata`, chiamata
da `pratiche.fn_risolvi_definizione`).

Un default che **propone** un valore mancante (lo stato proposto) sta nello stesso
trigger, ma solo all'`INSERT`: in modifica un valore tolto si rifiuta, non si rimpiazza. Le righe
scritte prima che l'`a01` esistesse si normalizzano una volta, nello stesso giro, coi trigger
sospesi, perché la prima scrittura che le tocca non urti l'immutabilità. Primo caso:
`trg_soggetti_a01_normalize_ins_upd` (codice fiscale, partita IVA, P.IVA di gruppo).

Una fase nuova non si inventa: si sceglie la zona che dice il suo posto, e un numero libero dentro.

---

## Il nome della funzione trigger

La funzione **non** porta né fase né eventi: la stessa funzione può servire più trigger, in fasi
diverse.

```text
trgfn_<schema_opzionale>_<tabella>_<descrizione_breve>
es.  trgfn_vendite_ddt_righe_qta_from_operativa
     trgfn_config_stati_prevent_delete_if_used
```

Un building block che serve più tabelle sta nello schema `script` (o `dbops` per gli strumenti) e
non porta il nome di una tabella: `script.trgfn_lock_columns`, `script.trgfn_guard_date_validita`.
Riceve le differenze per tabella come **argomenti del trigger** (`TG_ARGV`).

⚠️ Chi legge quegli argomenti da fuori (una capability, un presidio che interpreta `pg_trigger.tgargs`)
non ricopia la loro grammatica: la estrae in una funzione condivisa che usano sia il trigger sia il
lettore (per la famiglia ATTIVO, `dbops.fn_trigger_attivo_argomenti`). `TG_ARGV` parte da 0,
`dbops.fn_trigger_argomenti` da 1: la funzione condivisa rinumera, e nessun chiamante conta
posizioni. Gli argomenti si leggono per nome e senza valori di riserva: un ripiego che indovina
una colonna dà una colonna sbagliata che non si vede.

⚠️ Una funzione trigger che nasce **prima** del suo primo montaggio accende il presidio dei
riferimenti morti: porta la sua voce di esenzione nello stesso giro, e chi la monta la toglie (vedi
[riferimenti_morti_esenzioni](/dbzero/dbops/tabelle/riferimenti_morti_esenzioni)).

Check e guard — che cosa restituisce una `fn_check_*` e che cosa solleva una `fn_guard_*` — e come si
solleva un errore sono in [Linee guida SQL, §5](linee-guida-sql.md).

---

## `UPDATE` o `UPDATE OF colonna`

### Che cosa fa davvero `UPDATE OF`

`UPDATE OF colonna` **non** vuol dire «quando la colonna cambia». Vuol dire «quando la colonna è
**scritta nel `SET`** dell'istruzione». Da qui due conseguenze, ed entrambe mordono:

| Caso                                                                                              | `UPDATE OF colonna`                                   |
| ------------------------------------------------------------------------------------------------- | ----------------------------------------------------- |
| `SET colonna = <stesso valore>`                                                                   | **scatta**, anche se non cambia niente                |
| la colonna la cambia **un altro trigger `BEFORE`** (un ricalcolo, una normalizzazione, un default) | **non scatta**, anche se il valore è cambiato         |
| la colonna la cambia una FK `ON UPDATE CASCADE`                                                   | scatta (la cascata scrive un `UPDATE … SET`)          |

⛔ **Il secondo caso è quello pericoloso.** Un guard o una propagazione agganciati con `UPDATE OF` su
una colonna **derivata** si aggirano cambiando la colonna da cui deriva. Caso reale: sulle righe dei
documenti `quantita` la calcola un trigger da `qta_operativa`, e la propagazione ai componenti del kit
era `AFTER UPDATE OF quantita`: un `UPDATE` del solo `qta_operativa` cambiava la quantità del padre e
lasciava i componenti con quella vecchia.

### La regola

* **Se il trigger reagisce a un CAMBIO di valore**, si scrive `UPDATE` senza `OF` e il confronto va
  nel `WHEN`: `WHEN (OLD.colonna IS DISTINCT FROM NEW.colonna)`. Il `WHEN` vede la riga **dopo** i
  trigger `BEFORE` che vengono prima in ordine alfabetico; in un trigger `AFTER` vede la riga
  **finale**. È la forma per le propagazioni e per i guard su colonne che altri trigger possono
  scrivere.
* **`UPDATE OF` resta giusto** quando la domanda è proprio «qualcuno ha **chiesto** di scrivere questa
  colonna?», e la colonna non ha scrittori automatici sulla stessa tabella: il lucchetto di colonna,
  un guard su una colonna che solo l'operatore compila. Il corpo confronta comunque `OLD` e `NEW`,
  perché `UPDATE OF` scatta anche a valore uguale.
* Prima di agganciare un trigger con `UPDATE OF colonna`, si guarda se un altro trigger `BEFORE` della
  tabella scrive `NEW.colonna`. Se sì, `OF` è la forma sbagliata.
* Se la logica dipende dal **record intero** (storico, audit), si usa `UPDATE` senza `OF` e senza `WHEN`.
* ⛔ **Una FK di appartenenza non si presidia con un ramo `UPDATE OF` nel guard.** Il guard vede il
  padre nuovo; una riga che cambia appartenenza lascia dall'altra parte i suoi figli e le righe di
  registro che la nominano insieme al genitore. Se cambiarla non lascia coerenti gli uni e le altre,
  la colonna è **identità**: si dichiara in `dbops.automation_lock_columns` con un codice suo, e la
  frase dice che cosa fare al posto del cambio (vedi
  [Automazione DB §4.1](/guide/automazione-db)).

### ⛔ Una colonna nuova entra anche nell'elenco `OF`

Estendere il **corpo** di un guard a una colonna nuova non basta: se il trigger è
`BEFORE INSERT OR UPDATE OF col_a, col_b`, un `UPDATE` della sola colonna nuova non lo fa scattare, e
la riga passa senza essere giudicata. L'`INSERT` invece passa dal guard, quindi tutto sembra
presidiato. Il trigger si ridefinisce con la colonna nell'elenco nello stesso changeSet, e il pgTAP
del guard prova un `UPDATE` che tocca **solo** la colonna nuova.

### Colonne derivate: due trigger, non uno

Dentro un trigger si vedono i **valori**, non quali colonne il chiamante ha messo nel `SET`. Quando
una colonna la deriva il database e da fuori non si scrive, servono due trigger:

* un guard `a10`, `BEFORE INSERT OR UPDATE OF <colonne derivate>`, che rifiuta se il loro valore
  cambia (valore, non menzione: un salvataggio che riscrive tutta la riga deve passare);
* la derivazione `a20`, `BEFORE UPDATE OF <colonna da cui derivano>`, che scrive le derivate in `NEW`
  e non riattraversa il guard.

⚠️ **Il backfill di una colonna derivata non passa dai trigger.** Un `UPDATE` che allinea uno snapshot
fa scattare guard, audit e storico della tabella per una scrittura che non è di dominio, e un guard
può rifiutare uno stato che il modello ammette. Un blocco `DO` legge da `pg_trigger` i trigger non
interni accesi (`tgenabled <> 'D'`), li spegne per nome, fa l'`UPDATE` e li riaccende ciascuno nel suo
modo. Non si usa `DISABLE`/`ENABLE TRIGGER USER`, che riaccenderebbe anche quelli spenti di
proposito. Un dato di dominio, invece, passa dai trigger.

---

## `BEFORE` e `AFTER`: che cosa vede il trigger

* ⛔ **Un `BEFORE ROW` sulla riga che sta cambiando, se rilegge la tabella, legge la riga di ieri.**
  In un `BEFORE UPDATE` la tabella contiene ancora `OLD`. Una funzione di controllo chiamata dal guard
  che rilegge la riga per id fa la sua verifica sui valori vecchi, e un valore sbagliato scritto nella
  stessa istruzione entra senza errore. Le colonne giudicate entrano come **parametri** (i valori di
  `NEW`); dalla tabella si legge solo il resto (righe figlie, cataloghi). Si prova con **una sola**
  istruzione (`SET colonna = X, stato_id = …`), non con due `UPDATE` separati, che sono verdi con
  entrambe le forme. Il parametro non ha `DEFAULT NULL` quando `NULL` è un valore legittimo:
  dimenticarlo deve non compilare, non voler dire «nessun controllo».
* ⚠️ **Un `BEFORE ROW` parla prima dei vincoli della tabella.** Montare un guard anche su `INSERT`
  sposta la sede del rifiuto: lo SQLSTATE passa da `23514` (CHECK) a `P0001` (dominio), e un pgTAP che
  asseriva il vincolo diventa rosso. È un miglioramento — il guard dice i valori ammessi, il CHECK no
  — ma va dichiarato, e il CHECK **resta**, con un'asserzione sua sulla sua esistenza: presidia le
  strade che il trigger non percorre.
* ⛔ **Un guard che decide su una riga correlata non la legge sotto la row level security di chi
  scrive.** Una funzione trigger gira con l'identità di chi scrive: il padre, il figlio, il
  documento collegato fuori dal suo perimetro risultano assenti, e il guard decide su un'assenza
  che non c'è — rifiuta per la ragione sbagliata, o lascia passare. In un trigger differito conta
  per di più il contesto di chi chiude la transazione. La lettura va in una funzione
  `SECURITY DEFINER` del proprietario, con `search_path` fissato, che risponde il minimo che
  serve. ⛔ Se la funzione esegue SQL dinamico **non riceve nomi di tabelle o colonne**: riceve il
  trigger (tabella e nome) e legge gli argomenti dal montaggio, e risponde solo per tabelle del
  proprietario — altrimenti chiunque la chiami legge qualunque colonna. Esempio:
  `dbops.fn_trigger_padre_stato` e `dbops.fn_trigger_figlie_presenti`, le letture dei guard ATTIVO.
  Il caso che lo mostra meglio è la tabella con una policy a più strade (`… OR …`): chi vede la
  riga da una strada può non vedere il padre dell'altra, e il guard che lo legge da invocante tace.
  Ogni guard su una tabella così si rilegge per ciascuna strada della policy, e si prova con il
  ruolo dell'applicazione: da proprietario la row level security non c'è.
* ⛔ **Una funzione trigger `SECURITY DEFINER` non si esegue da nessun ruolo tranne il
  proprietario.** L'`EXECUTE` di una funzione trigger serve solo a montarla, e chi la monta su una
  tabella sua la fa girare come proprietario. Lo toglie il loop dei grant, per specie, a ogni
  passata `ci_apply`: chi ne scrive una nuova non aggiunge niente a nessun elenco
  ([linee guida SQL §11.8](linee-guida-sql.md)).
* ⛔ **Un trigger che scrive una colonna lucchettata non la «difende».** Riassegnare
  `NEW.colonna := OLD.colonna` «per sicurezza» annulla anche le scritture che passano dalla porta del
  lucchetto (`zeroerp.allow_lock_columns_override`), e lo fa senza errore. A parità di condizione
  `RETURN NEW`, e a giudicare resta il lucchetto.
* ⛔ **Un guard `BEFORE` può vedere una riga che alla fine dell'istruzione non esisterà.** Una FK
  `ON UPDATE CASCADE` aggiorna il satellite prima del trigger che lo riallinea, e i suoi guard vedono
  metà dei valori nuovi. Un `INSERT … ON CONFLICT DO UPDATE` fa giudicare ai `BEFORE INSERT` la riga
  proposta, anche parziale, prima che il conflitto sia rilevato. Prima di una cascata o di un upsert
  si leggono i `BEFORE` della tabella: dove giudicano la coerenza, al posto della cascata si scrive
  un guard sul satellite più un riallineamento `AFTER`, e al posto dell'upsert `IF EXISTS → UPDATE`,
  altrimenti `INSERT`.
* ⚠️ **Un trigger che normalizza cambia il valore sotto chi lo rilegge.** Il valore salvato non è più
  quello scritto: chi lo ricompone e lo cerca non trova la riga, chi lo rilegge con `RETURNING` sì.
  Prima di montarlo si cercano i confronti con letterali, quelli con espressioni e variabili, e i
  lettori applicativi che partono da un valore digitato dall'operatore. Le collisioni create dalla
  normalizzazione si contano sull'intera chiave `UNIQUE`, non sulla sola colonna.
* ⛔ **Un `AFTER` di una tabella storicizzata non riscrive la propria tabella.** Lo storico è un
  `AFTER` (vedi [I trigger generati](#i-trigger-generati)): PostgreSQL tiene il suo evento in coda
  fino alla fine dell'istruzione, e intanto gli altri `AFTER` della tabella scattano prima di lui,
  in ordine di nome. Se uno di loro aggiorna di nuovo la stessa riga, quell'`UPDATE` chiude il suo
  giro e lo storico scrive la versione finale. Poi scatta l'evento rimasto, che scrive come
  **aperta** la versione di mezzo, e la storia della riga dice il falso senza errore. Un valore
  che dipende dalla riga si scrive in un `BEFORE` (`NEW.colonna := …`), e un effetto su **un'altra**
  tabella resta in un `AFTER`. Lo presidia sulla forma
  `storico/test-storico-dopo-la-scrittura-v1`, che legge il corpo della funzione del trigger
  (non le funzioni che chiama).
* ⛔ **Un `BEFORE` che confronta la riga di prima con quella nuova toglie le colonne fuori dal
  confronto.** In un `BEFORE UPDATE` la riga nuova porta le colonne **generate** ancora vuote, e
  la riga di prima col valore salvato: confrontate intere sembrano cambiare sempre, e un
  salvataggio identico viene rifiutato. Una generata è funzione delle altre colonne della riga,
  quindi lasciarla fuori non nasconde nessun cambio vero; lo stesso vale per le tecniche, che il
  database riscrive a ogni salvataggio. L'elenco ha una sede sola,
  `script.fn_colonne_fuori_confronto(TG_RELID)`: un guard non scrive `validita` a mano fra le
  colonne libere, e non cerca le generate da sé. Vale anche sulla tabella che oggi non ne ha: la
  prima generata aggiunta lo romperebbe. Lo presidia `script/test-colonne-fuori-confronto-v1`: una
  funzione montata `BEFORE` che toglie le sole `script.fn_colonne_tecniche()`, o che cerca le
  generate da sé, è rossa. Non vede chi confronta la riga intera senza togliere nemmeno le
  tecniche: lì la regola resta affidata a chi scrive.
* ⭐ **Un `AFTER` vede la riga finita.** Il `WHEN` e il corpo di un `AFTER` vedono la riga com'è
  salvata: dopo tutti i `BEFORE`, in qualunque ordine si chiamino, e con le colonne generate
  calcolate. Le azioni a cascata delle FK accodano i trigger `AFTER` delle righe figlie dopo quelli
  della riga padre: lo storico del padre scrive la sua versione prima di quello della figlia.

---

## Dove si mette un guard

* ⛔ **Una regola su una colonna vale per ogni strada che la scrive.** Prima di metterla dentro una
  funzione si cercano tutti gli scrittori della colonna, nel database e in `backend/`: se uno di
  loro fa un `UPDATE` diretto, la regola dentro la funzione è muta sul percorso vero e va su un
  trigger `BEFORE UPDATE OF <colonna>`.
* ⛔ **Un predicato scritto per un verbo dell'operatore non si applica tale e quale a una porta
  fisica.** Da un `BEFORE DELETE` passano anche le funzioni madri di sistema, che hanno un criterio
  loro. Prima di chiudere la porta si cercano, nel corpo vivo delle funzioni e nel backend, i
  `DELETE` e gli `UPDATE` su quella tabella. La scrittura legittima passa dalla porta del guard,
  scritta come dice il punto qui sotto.
* ⛔ **Una porta nel guard.** Una porta è la condizione con cui un guard lascia passare la scrittura
  che altrimenti rifiuta. Chiede **due cose insieme**: una GUC (`zeroerp.*`) che dice quale
  operazione su quale riga, e che a scrivere sia il proprietario della tabella (`script.fn_is_proprietario_tabella(TG_RELID)`). La sola GUC non chiude niente: le GUC
  personalizzate le imposta anche l'applicazione, con un `set_config`.
  * La GUC porta la **chiave della riga** (l'id, l'`auth_user_id`) e il guard la confronta con la riga
    che giudica: `current_setting('zeroerp.<porta>', true) = OLD.<chiave>::text AND
    script.fn_is_proprietario_tabella(TG_RELID)`. Il valore `on` apre tutte le righe della
    transazione, ed è ammesso solo dove la guida del dominio lo dichiara, col suo limite.
  * La accende un **verbo** `SECURITY DEFINER` con `set_config(…, true)`, dopo il suo guard di permesso
    e di perimetro, o una primitiva che solo i verbi eseguono; l'applicazione non la esegue.
  * Una porta di **manutenzione** (una correzione fuori dal flusso) non si scrive da capo: passa da
    `script.fn_porta_manutenzione_aperta`, che la apre alla sola sessione del migratore e lascia una
    riga in `dbops.porte_manutenzione_passaggi`.
  * I pgTAP, come app: con la GUC accesa e una scrittura diretta si ferma; dal verbo passa; il verbo
    sulla riga di un'altra azienda si ferma; l'utente senza il permesso riceve `E_PERMESSO_NEGATO`.
  * Una strada che resta con la sola GUC è un'eccezione: la dichiara la guida del suo dominio, col
    perché. Il modello e l'elenco delle eccezioni sono in
    [Permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) §7.4, «Le porte».
* ⛔ **Un guard che confronta con uno stato accumulato non rifiuta una riga: chiude una porta.**
  Prima di scriverlo ci si chiede quale percorso lecito diventa irraggiungibile una volta passata
  la soglia; prima di toglierlo, com'è lo stato dopo l'azione che il guard impedisce. Se quel
  percorso è vivo il guard è nel posto sbagliato; se quello stato non ha uscita il guard è la
  difesa. Un guard acceso «per simmetria» con la famiglia accanto è un rifiuto nuovo, e si giudica
  come tale.
* ⛔ **Un tetto che è una somma non sta in un trigger di riga quando le righe misurano unità
  diverse.** Il trigger non conosce l'unità di aggregazione né sa quando l'operazione è finita, e
  rifiuta il caso legittimo. Nel guard di riga resta ciò che è esatto riga per riga; il tetto
  aggregato va nella funzione madre, come **uguaglianza** e non come `≤`: la madre è l'unica a
  sapere di aver finito.

---

## Trigger differiti (`CONSTRAINT TRIGGER`)

Un `CONSTRAINT TRIGGER … DEFERRABLE INITIALLY DEFERRED` scatta al **commit** invece che a fine riga:
serve quando la regola si giudica solo a transazione completa (un padre e i suoi figli scritti in più
istruzioni). Tre cose da sapere:

* esiste in **due** cataloghi, `pg_trigger` e `pg_constraint`: una rinomina con `ALTER TRIGGER` o con
  `ALTER TABLE … RENAME CONSTRAINT` ne aggiorna uno solo e lascia un nome morto nell'altro. Si toglie
  (`DROP TRIGGER IF EXISTS`, porta via entrambe le voci) e si ricrea;
* i pgTAP girano con `SET CONSTRAINTS ALL IMMEDIATE`, come le fixture: lì un trigger differito scatta a
  fine istruzione, anche dentro i verbi;
* un evento differito in sospeso fa fallire un `ALTER TABLE` nella stessa transazione («pending trigger
  events»);
* ⛔ **un verbo non fa `SET CONSTRAINTS ALL IMMEDIATE`** per giudicare il proprio lavoro (la prova di
  una nascita in un blocco annullato): fa scattare anche i controlli che **chi chiama** ha già in
  coda nella stessa transazione, e il verbo fallisce per un vincolo che non è suo. Si nominano i
  vincoli: `SET CONSTRAINTS <nomi> IMMEDIATE`, con i nomi dei vincoli differibili delle tabelle che il
  verbo ha scritto, lette dai conteggi della transazione (`pg_stat_xact_all_tables`) prima e dopo.
  Il nome vale per lo schema, non per la tabella: un vincolo di chi chiama con lo stesso nome, nello
  stesso schema, scatta anche lui (scatta un controllo in più, non uno in meno).
  Precedente: `anagrafiche.fn_registra_iscrizione`.

⚠️ **Un effetto «alla nascita» che deve cedere a scritture successive non è un trigger.** Se il
documento nasce e subito dopo il verbo o il backend scrivono le sue righe collegate, un trigger
all'`INSERT` arriva prima e vince sulla scrittura che doveva vincere. La forma è «chi crea chiama il
building block» dopo le sue scritture; il trigger va bene sui **cambi** (`AFTER UPDATE … WHEN`).

---

## I trigger generati

I trigger di audit, `tx_id`, storico, ATTIVO, lucchetti di colonna, regola del periodo, codice in
maiuscolo e chiave che il padre non ha (PADRI_ESISTENTI, fase `a09`) li monta il
[framework di automazione](/guide/automazione-db), leggendo la struttura delle tabelle. I loro nomi
seguono i template del framework, non la regola delle fasi qui sopra
(`trg_<tabella>_audit_data_user_upd`, `trg_<tabella>_gen_tx_id_ins_upd`,
`trg_<tabella>_z90_storico_upd_dlt`, `…_a03_lock_columns_upd`, …). La fase la scelgono con la
stessa regola: il lucchetto di colonna è in `a03` perché non si tocca mai; il codice in maiuscolo
ha due montaggi della stessa funzione, la forma in `a01` (prima del lucchetto e di ogni guard, non
solleva) e il giudizio in `a15` (dopo i generatori `a10_gen_codice`, rifiuta il codice che in
maiuscolo non ci sta).

* ⛔ **Non si scrivono a mano**, nemmeno con la stessa funzione e lo stesso stile di nome: un trigger
  che sembra generato e non è registrato non lo ricrea nessuno, se sparisce.
  L'unica eccezione è il lucchetto di colonna su una tabella fuori dall'ambito delle automazioni,
  dove il runner non arriva: lì lo monta una migrazione e il registro lo dichiara comunque (vedi
  [Automazione DB §4.1](/guide/automazione-db)).
* ⛔ **Un changeSet non fa DDL né `preCondition` su di loro**: su un database ricostruito da zero
  nascono dopo, nella passata `ci_apply`. Regola e presidio in
  [linee-guida-sql §11.5](linee-guida-sql.md).
* ⚠️ **Un trigger nuovo che deriva o rifiuta passa anche dai seed già scritti.** Su un database da zero
  tutto il codice gira prima di tutti i dati: un backfill di `80_data` di ieri attraversa il trigger
  scritto oggi. Si cercano i changeSet di `80_data` che scrivono la stessa tabella o colonna.
* ⚠️ **Un guard nuovo passa anche dai test già scritti.** Un guard, un `CHECK` o una funzione che
  cambia comportamento rompono i pgTAP scritti sul contratto di prima. Prima di scriverli si cercano
  in `db/pgtap` **tutti** gli oggetti toccati (tabelle, funzioni, viste), in due passi: i file che
  nominano la colonna, poi fra quelli chi tocca la tabella. Una ricerca «tabella e colonna sulla
  stessa riga» non vede gli elenchi che vanno a capo, né il nome passato come letterale a un
  `format()`. I test che cadono si riscrivono nello stesso changeSet, con la ragione scritta sopra.
* ⚠️ **Aggiungere una FK verso un padre con `attivo` monta un guard che nessuno ha scritto**, e può
  togliere la parola a uno scritto a mano: che cosa cercare prima è in
  [Automazione DB §4.2](/guide/automazione-db).
* ⭐ **Una chiave che il padre non ha la dice già il trigger generato.** Ogni tabella con una FK di una
  colonna ha `trg_<tabella>_a09_padri_esistenti_ins_upd`, che la rifiuta con `E_PADRE_INESISTENTE` e
  il campo prima dei guard `a10`: un guard di valore non ricontrolla l'esistenza del padre, e un
  verbo non la ricopia ([Automazione DB §4.10](/guide/automazione-db)). Su una tabella i cui trigger
  scritti a mano portano un prefisso accorciato, la fase non basta: il nome si scrive intero.
* **Prima di togliere una famiglia di trigger per rigenerarla**, l'elenco si legge dai changelog
  (`CREATE TRIGGER … <funzione>(`), non da `pg_trigger` del database di sviluppo: su un database
  ricostruito da zero i trigger di `20_code` esistono già alla prima passata, anche quelli che lo
  sviluppo ha perso.

---

## Che cosa si usa dentro

* Gli errori si sollevano con le funzioni di progetto — `script.fn_log_and_raise_error` per un codice
  scritto come letterale, `script.fn_raise_primo_motivo_se_presente` per il primo motivo di una
  `fn_check_*` — mai con un `RAISE EXCEPTION` nudo: codici, contesto e frase per l'operatore sono in
  [Linee guida SQL, §5](linee-guida-sql.md).
* Le regole sullo stato di un documento passano dai building block esistenti (lucchetti, «solo in
  bozza», guard di riga): prima di scriverne uno si cerca negli schemi `script` e `dbops`.

---

## Checklist rapida (da usare nei PR)

* [ ] Il framework non lo genera già (audit, `tx_id`, storico, ATTIVO, lucchetti, periodo, codice in maiuscolo, chiave inesistente).
* [ ] Nome `trg_<schema_opzionale>_<tabella>_<fase>_<descrizione>_<eventi>`, sotto i 63 caratteri; la funzione `trgfn_…` senza fase né eventi.
* [ ] Fase scelta per zona: `a01` forma, `a03` non si tocca mai, `a05` non in questo stato o non da qui, `a10` guard di valore, `a20` derivazioni, `z…` effetti finali. Fra due rifiuti possibili, parla prima l'immutabilità.
* [ ] Il prefisso del nome è il nome intero della tabella: un prefisso accorciato scavalca la fase.
* [ ] `UPDATE OF colonna` solo se nessun altro trigger `BEFORE` scrive quella colonna; per reagire a un cambio di valore, `WHEN (OLD.x IS DISTINCT FROM NEW.x)`.
* [ ] Una colonna nuova giudicata da un guard esistente è anche nel suo elenco `OF`.
* [ ] Un guard `BEFORE ROW` non rilegge per id la riga che sta cambiando: i valori entrano come parametri.
* [ ] Un `BEFORE` che confronta `OLD` e `NEW` toglie `script.fn_colonne_fuori_confronto(TG_RELID)`: tecniche e generate.
* [ ] Il pgTAP prova `INSERT` e `UPDATE`, l'`UPDATE` in un'istruzione sola, e asserisce la frase quando conta chi parla per primo.
* [ ] Un `BEFORE` che legge una colonna risolta da un altro trigger ha una fase che lo fa girare dopo.
* [ ] Un `AFTER` su una tabella storicizzata non aggiorna la propria tabella: un valore della riga si scrive in un `BEFORE`.
* [ ] Cercati tutti gli scrittori della colonna o della tabella presidiata, nel database e nel backend: `UPDATE` diretti e funzioni madri di sistema.
* [ ] Cercati i seed di `80_data` che scrivono la stessa tabella.
* [ ] Cercati in `db/pgtap` i test scritti sul contratto di prima, e riscritti nello stesso changeSet.

---

{% include-markdown "signature-core.md" %}
