# Brief DB — La catena delle istanze su un PDP: quando un anello esce o entra

## ⏭️ Chi riparte — aggiornato al 2026-12-01

**Riparte: nessuno. ✅ Chiuso e archiviato il 2026-12-01**: lavoro DB nella PR #318, lavoro BE in `ec32618dc` (§8.1), suite intera fatta da Tid alla chiusura. Nessun residuo. `20261129-47` e `-48` (V-1, V-2) applicati il 2026-12-01, pgTAP verdi, doc auto-generata rigenerata. Il giro (§11: `20261129-31 … -38`, due codici, due pgTAP nuovi, quattro adeguati) è applicato il 2026-12-01, pgTAP verdi, doc auto-generata rigenerata. Tutte le decisioni D-1 … D-10 sono prese il 2026-12-01, come proposte (§6). D-4 è chiusa dal giro T3 della revisione di
`anagrafiche`. Il brief è stato riletto sul catalogo di dbdev il 2026-12-01 (§9) e poi analizzato in modo critico lo
stesso giorno (§10): il difetto regge, ma la forma di §3.2 e il pgTAP di §7 hanno un errore che fa fallire il changeSet, un caso
impossibile e due buchi di perimetro, e tre punti chiedono una decisione di Tid.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ sessione DB | Rilettura sul catalogo dopo T3: cosa regge, cosa è superato, cosa va corretto (2026-12-01) | §9 | — |
| 2 | Tid | ✅ D-1, D-2 (a), D-3, D-5, D-6, D-7 come proposte (2026-12-01) | §6 | — |
| 3 | ✅ sessione DB | Analisi critica: correzioni di forma e tre domande nuove (2026-12-01) | §10 | — |
| 4 | Tid | ✅ D-8, D-9, D-10 come proposte e via al giro (2026-12-01) | §6, §10.3 | — |
| 5 | ✅ sessione DB | Il giro, scritto e provato sullo scratch (2026-12-01): `20261129-31 … -38`, segnaposto `-39 … -45` tolti | §11 | — |
| 6 | ✅ Tid | Apply, pgTAP verdi, doc auto-generata rigenerata (2026-12-01) | §11 | — |
| 7 | ✅ sessione DB | `/verifica-db` (2026-12-01): doc e pgTAP corretti, nessun difetto nei changeSet applicati; una decisione | §11.6 | — |
| 7-bis | ✅ sessione DB | V-1 (via di Tid, 2026-12-01): `20261129-47` scritto e provato; la prova di concorrenza su cluster usa-e-getta | §11.6, §11.7 | — |
| 7-quater | ✅ sessione DB | V-2 (via di Tid, 2026-12-01): `20261129-48` scritto, provato sullo scratch e, per l'ordine, su cluster usa-e-getta | §11.8 | — |
| 7-ter | ✅ Tid | Apply di `-47` e `-48`, pgTAP verdi, doc auto-generata rigenerata (2026-12-01); i pgTAP `anagrafiche/test-catena-istanze-v1` (35) e `anagrafiche/test-cliente-chiusura-inclusiva-e-nascita-v1` (13) col runner | §11.6, §11.8 | 7-quater |
| 8 | ✅ Tid | Commit, push e PR (#318, mergiata) | — | — |
| 9 | ✅ sessione BE | Le richieste di §8 (2026-12-01): policy e ripiego dei due codici, censimento, una fixture Django adeguata a D-10 | §8.1 | — |
| 10 | ✅ Tid | Commit BE (`dev/backend-tid`) di §8.1: `ec32618dc` (2026-12-01) | — | — |
| 11 | ✅ Tid | Suite intera alla chiusura, poi archiviazione in `work-done/` (2026-12-01) | — | — |

**Decisioni aperte di Tid:** nessuna. V-1 (§11.6) e V-2 (§11.7) decise il 2026-12-01 ed eseguite (`-47`, `-48`). La ragione di D-8 è corretta in §11.3 (il nuovo allaccio di luce e gas non passa da lì); la decisione non cambia. **Da committare:** l'archiviazione (2026-12-01).

**Brief vicini verificati (2026-12-01):** [brief-db-revisione-anagrafiche](../../work-in-progress/brief-db-revisione-anagrafiche.md) (T3 chiuso,
non tocca la catena; S17 e S35 sono qui; §7 del suo vaglio segna da riscrivere il `manual/` di
`trgfn_clienti_set_parent_istanza`, che questo giro ritira); [brief-db-storico-scrivibile-dall-app](brief-db-storico-scrivibile-dall-app.md)
(`istanze_utilities` non ha il trigger dello storico: nessun intreccio). Nessun altro brief aperto scrive la catena.

**Guide verificate (2026-12-01, `scripts/guide_coinvolte.py`):** l'esito di ciascuna è in §10.4.

> **Chi scrive:** team DB (`dev/db-tid`), 2026-10-05. **A chi:** Tid (analisi, decisioni aperte
> di §6, poi apply e pgTAP).
> **Origine:** censimento `UPDATE OF` di
> [brief-db-esclusioni-implicite.md](brief-db-esclusioni-implicite.md) §6.2, verificato il
> 2026-10-05. Tid (stesso giorno): «l'osservazione va risolta, anche il difetto del cliente».
> Voce **D18** di [migliorie-generali-da-test-valutazione.md](../../work-in-progress/migliorie-generali-da-test-valutazione.md).
> ⚠️ **Eredità del 2026-10-14/15:** `trgfn_clienti_set_parent_istanza` è stato riscritto da
> `20261014-17` per la catena delle istanze **fittizie** (C-9 di
> [brief-db-cliente-manuale-uno-per-soggetto-e-utility](brief-db-cliente-manuale-uno-per-soggetto-e-utility.md)):
> il corpo di partenza è quello della doc auto-generata, e i difetti di §2 valgono anche per quel ramo.
> **Stato:** ✅ **chiuso e archiviato** il 2026-12-01. Giro applicato lo stesso giorno (§11): pgTAP verdi, doc rigenerata; `/verifica-db` fatta lo stesso giorno (§11.6); V-1 eseguita col `-47` (§11.6), concorrenza provata (§11.7); V-2 eseguita col `-48` (§11.8); `-47` e `-48` applicati lo stesso giorno, pgTAP verdi, doc rigenerata; commit DB nella PR #318, ricadute BE in `ec32618dc` (§8.1). Decisioni D-1 … D-10 prese il 2026-12-01; riletta sul catalogo e analizzata lo stesso giorno (§9, §10).

## 1. In parole semplici

Su un punto di fornitura (PDP) si succedono nel tempo più clienti: chi entra in un appartamento
subentra a chi c'era prima. Il DB tiene questa successione come una **catena**: l'istanza di
ogni cliente punta a quella del cliente precedente sullo stesso PDP
(`istanze_utilities.parent_istanza_id`). La catena serve al subentro: per esempio il catasto
dell'immobile si copia dall'istanza precedente
(`trg_istanze_utilities_z50_clone_catasto_from_parent_ins` e `…_upd`; nome corretto il 2026-12-01).

Oggi la catena la calcola un trigger sul cliente, e ha due difetti:

1. **Annullare un cliente non lo toglie dalla catena.** Il trigger non scatta (§2.1).
2. **Anche quando scatta, ricalcola un anello solo:** quello del cliente toccato. Chi lo segue
   sullo stesso PDP continua a puntare all'anello vecchio (§2.2).

C'è poi un terzo difetto, fin qui mai notato: il calcolo **vede solo i clienti dell'azienda di
chi lavora** (§2.3).

## 2. Il difetto

### 2.1 Il trigger non scatta all'annullamento

`trg_clienti_z10_set_parent_istanza_ins_upd` è `BEFORE INSERT OR UPDATE OF pdp_id,
data_attivazione`. Quando si annulla un cliente, nel `SET` c'è `stato_cliente_id`. Poi
`trgfn_clienti_set_periodo`, che è `BEFORE` e per nome viene prima, azzera `data_attivazione`.
Con un `UPDATE OF`, le colonne cambiate da un altro trigger `BEFORE` non contano (linee-guida-trigger
§«Scelta tra `UPDATE` vs `UPDATE OF colonna`»): il trigger non scatta.

> ⚠️ **Rilettura del 2026-12-01 (§9):** il trigger ha anche `WHEN (new.data_attivazione IS NOT NULL)`, e dal giro T3
> (D-T3-8, `E_CLIENTE_NASCE_ANNULLATO`) un cliente non nasce più annullato. Il ragionamento qui sotto resta vero.

`trgfn_clienti_set_parent_istanza` ha **due rami scritti apposta** per il cliente annullato
(`data_attivazione IS NULL` e stato `AN` → `parent_istanza_id = NULL`). Su un UPDATE non ci arriva
mai. Li raggiunge solo un INSERT, e lo stesso vale per il pgTAP
`anagrafiche/test-istanza-cliente-chain`, che prova l'`AN` solo in INSERT.

> ⚠️ **Corretto dalla revisione di `anagrafiche` (giro 0a, 2026-11-22; riportato qui il 2026-11-23).** I due rami
> sono irraggiungibili **anche in INSERT**: la `WHEN` di un trigger `BEFORE` si valuta subito prima della sua
> funzione, quindi dopo `trgfn_clienti_set_periodo`, che al cliente annullato toglie le date. Ricavato dalla
> semantica dei trigger, non provato con un caso: il pgTAP di questo brief deve costruirlo. Fonte:
> [brief-db-revisione-anagrafiche](../../work-in-progress/brief-db-revisione-anagrafiche.md) §12.2.

Lo stesso buco c'è su `pdp_id`. Sul cliente è una **copia** della colonna dell'istanza, che
`trgfn_clienti_sync_pdp` (`BEFORE`) riscrive a ogni INSERT/UPDATE: chi aggiorna un cliente non la
mette mai nel `SET`. ~~Ne soffre anche `trg_clienti_a20_sync_stato_pdp_aft_ins_upd`
(`AFTER … UPDATE OF stato_cliente_id, pdp_id`), vedi §5.~~ ⚠️ Ritirato dal giro T3 (2026-11-30, D-T3-4): §5.

### 2.2 Un anello si ricalcola da solo, la catena no

La funzione scrive **un** `parent_istanza_id`: quello dell'istanza del cliente in `NEW`. Però la
posizione di un cliente nella catena decide anche il padre **del suo successore**. Ogni evento che
sposta un anello lascia sbagliato il vicino:

| Evento sul cliente B, in catena A → B → C | Il padre di C dovrebbe essere | Oggi resta |
| --- | --- | --- |
| B annullato | A | B |
| B inserito dopo C, con `data_attivazione` fra A e C | B | A |
| `data_attivazione` di B spostata oltre C | B | B, e B ora punta a C: due anelli si puntano a vicenda |
| ~~B riattivato da `AN`~~ ⚠️ impossibile per contratto: `AN` non ha transizioni in uscita (§10.1) | ~~B~~ | ~~A~~ |
| B passa a un altro PDP (l'istanza cambia `pdp_id`) | A | B, cioè un'istanza di un altro PDP |
| B cancellato (GUC di manutenzione; l'istanza di B resta) | A | B, un'istanza che non ha più un cliente |

Sono casi del **modello**: gli stati, le date e il PDP sono colonne che si possono scrivere. Che
oggi si presentino o no non cambia la regola.

### 2.3 Il calcolo legge sotto RLS

`trgfn_clienti_set_parent_istanza` è INVOKER e cerca il predecessore in `anagrafiche.clienti`, che
ha la policy `rls_clienti_ef_whitelist` (`fn_scope_ef_whitelist_via_efba`). Un operatore vede solo
i clienti delle sue aziende. Su un PDP però il subentro **attraversa le aziende**: chi subentra può
comprare da un altro emittente. Il predecessore che il trigger non vede non esiste per il calcolo, e
l'istanza viene agganciata all'anello sbagliato, oppure a nessuno.

La catena è un **dato derivato da tutte le righe del PDP**. Va calcolata guardando tutte le righe,
non quelle che chi lavora può leggere.

## 3. La forma proposta

### 3.1 Un ricalcolo della catena intera, per PDP

`anagrafiche.fn_ricalcola_catena_istanze_pdp(p_pdp_id bigint) RETURNS void`:

* **Una sola regola, in una query sola.** Fra i clienti del PDP sono anelli validi quelli con
  `data_attivazione IS NOT NULL` e stato diverso da `AN`. Ordinati per
  `(data_attivazione, id)`, ogni anello ha come padre l'istanza del precedente (`lag()`). Le
  istanze dei clienti non validi del PDP prendono `NULL`.
* **Scrive solo dove cambia** (`IS DISTINCT FROM`): un ricalcolo che non sposta niente non tocca
  righe e non sveglia il clone del catasto.
* **`SECURITY DEFINER`** del proprietario, con `search_path` blindato. Il perimetro è stretto: un
  `pdp_id` in ingresso, una colonna scritta, nessun dato restituito. Non dà a chi chiama niente
  che non potesse già causare aggiornando il proprio cliente. EXECUTE revocato a `PUBLIC` e a
  `zeroerp_app`: la chiama solo il trigger.
* **Serializzata per PDP** con un advisory lock transazionale a due argomenti (namespace +
  `p_pdp_id`), così due transazioni sullo stesso PDP non calcolano due catene diverse sulla
  stessa fotografia.

La regola «anello valido» compare oggi anche in `script.fn_subentro_cliente`, che cerca il
cliente aperto da chiudere. È una domanda diversa: lì serve anche `data_chiusura` e si cerca
**strettamente prima** della nuova data. Non è una copia da ritirare. Va però detto nel commento
delle due funzioni, perché se un giorno cambia il significato di «anello valido» si devono
toccare tutte e due.

### 3.2 Il trigger: `AFTER`, senza `OF`, sui due PDP

> ⚠️ **Corretto da §10.1 (2026-12-01).** Un trigger solo `AFTER INSERT OR UPDATE OR DELETE` con questa `WHEN` non si può
> creare: diventano tre trigger sulla stessa funzione. Manca anche il trigger su `istanze_utilities` per l'istanza che
> entra o esce dalle fittizie (§10.2).

Al posto di `trg_clienti_z10_set_parent_istanza_ins_upd` (`BEFORE`, che dava per scritto lo stato
della riga mentre gli altri `BEFORE` lo stavano ancora cambiando):

* `trg_clienti_z10_ricalcola_catena_istanze_aft_ins_upd_dlt`, **`AFTER INSERT OR UPDATE OR
  DELETE … FOR EACH ROW`**;
* sull'UPDATE, `WHEN (OLD.pdp_id IS DISTINCT FROM NEW.pdp_id OR OLD.data_attivazione IS DISTINCT
  FROM NEW.data_attivazione OR OLD.stato_cliente_id IS DISTINCT FROM NEW.stato_cliente_id)`. In un
  `AFTER` il `NEW` è quello finale, compreso ciò che hanno scritto `set_periodo` e `sync_pdp`;
* ricalcola `NEW.pdp_id` e, se diverso, `OLD.pdp_id`: il PDP che l'anello lascia ha un buco da
  chiudere.

Sulla DELETE la FK `fk_istanze_utilities_parent_istanza` non c'entra: sta su `istanze_utilities`,
e cancellare un cliente non cancella la sua istanza. Il ricalcolo parte dai clienti del PDP:
l'istanza rimasta senza cliente esce dal suo perimetro e tiene il padre che aveva. Va deciso se
staccarla (`NULL`) leggendo anche le istanze del PDP senza cliente (D-5).

`trgfn_clienti_set_parent_istanza` si ritira: DROP del trigger e della funzione, e cancellazione
del suo `manual/`, se c'è.

### 3.3 La copia `pdp_id`: istanza → cliente

Se `istanze_utilities.pdp_id` cambia, oggi `clienti.pdp_id` resta vecchio fino al prossimo UPDATE
del cliente, e la catena con lui. Due strade (decisione D-2 in §6):

* **(a)** `istanze_utilities.pdp_id` non si cambia più quando l'istanza ha un cliente: un guard con
  il suo codice errore. Il cambio di PDP diventa un'istanza nuova, come un subentro;
* **(b)** un trigger `AFTER UPDATE` su `istanze_utilities` (senza `OF`, `WHEN (OLD.pdp_id IS DISTINCT
  FROM NEW.pdp_id)`) riallinea `clienti.pdp_id`, e da lì la catena si ricalcola da sola.

Raccomandazione: **(a)**. Un PDP è un luogo fisico, e un'istanza che cambia luogo è un'altra
istanza. (b) tiene viva una copia e fa del cambio di PDP un evento a catena su due tabelle.

## 4. Ricadute da controllare

* **Clone del catasto.** Con il ricalcolo, un'istanza senza catasto che riceve un padre nuovo
  clona il catasto da lì: è proprio il subentro. Un'istanza che il catasto l'ha già (clonato dal
  padre vecchio) lo tiene, per via dell'idempotenza di `fn_clone_catasto_from_parent_by_istanza`.
  Sullo stesso PDP l'immobile è lo stesso, quindi è corretto. Va scritto nel commento del trigger.
  Il clone gira sotto RLS dentro un ricalcolo DEFINER, quindi come proprietario: va verificato
  che `catasto_unita_immobiliari` non abbia guard che leggono l'utente.
* **Le viste** `vw_istanze_utilities_dettaglio` e `vw_istanze_dati_precontrattuali_dettaglio`
  espongono `parent_istanza_id`: il contratto non cambia, cambia solo che il valore è giusto.
* **I pgTAP che leggono la catena** (censiti il 2026-10-05): `anagrafiche/test-istanza-cliente-chain`,
  `anagrafiche/test-simula-subentro`, `anagrafiche/test-billing-account-guard-parent`. Le loro
  asserzioni devono restare verdi senza ritocchi: la regola dell'anello valido non cambia, cambia
  chi la applica e quando.
* **Il registro trigger**: un trigger nuovo scritto a mano su una tabella con automazioni va
  messo nel censo dei CHANGELOG (memoria «trigger a mano»).

## 5. Fuori perimetro, ma vicino

`trgfn_clienti_sync_stato_pdp` (`AFTER INSERT OR UPDATE OF stato_cliente_id, pdp_id`) porta il PDP
ad `ATT` o `DISP` quando il cliente è `AT` o `CH`, e non fa niente su `AN`. Un cliente annullato
lascia il PDP `ATT`. Ha anche lo stesso `OF pdp_id` di §2.1. Non è una questione di catena ma di
stato del PDP, quindi propongo di non metterla qui: Tid decide se aprirle un brief (D-4).

> ⚠️ **Superato (revisione di `anagrafiche`, giro 0a, 2026-11-22).** `trgfn_clienti_sync_stato_pdp` non segue più
> `AT`/`CH`: ricalcola lo stato dall'**occupazione per periodo** (`anagrafiche.fn_check_pdp_occupato`), anche sul
> PDP lasciato. Lo stato non si aggiorna col calendario: si ricalcola solo quando si scrive un cliente. Da rileggere
> sul corpo prima di decidere D-4. Fonte: [brief-db-revisione-anagrafiche](../../work-in-progress/brief-db-revisione-anagrafiche.md) §4.1 e
> §12.2.

> ⚠️ **Dal giro T3 della revisione di `anagrafiche` (2026-11-30, §33.1 di
> [brief-db-revisione-anagrafiche](../../work-in-progress/brief-db-revisione-anagrafiche.md)).** Due segnalazioni sono di questo brief:
> S17, il `pdp_id` dell'istanza che cambia dopo la nascita del cliente, è D-2 qui sotto, letta di nuovo sul catalogo
> e ancora vera; S35, **`parent_istanza_id` può puntare alla riga stessa**: nessun `CHECK` lo impedisce, e la FK
> `fk_istanze_utilities_parent_istanza` lo ammette. Va nel ricalcolo di §3.1 (un anello non è mai padre di sé stesso)
> e in un `CHECK (parent_istanza_id <> id)`. T3 non tocca la catena.

> ⚠️ **Chiuso dal giro T3 (2026-11-30, applicato e committato in `c252dffb4`).** `trgfn_clienti_sync_stato_pdp` e il
> suo trigger sono ritirati, e `ATT`/`DISP` sono usciti dagli stati del PDP (D-T3-4): l'occupazione non si memorizza, si
> legge dal periodo del cliente (`fn_check_pdp_occupato`, `fn_cliente_del_pdp`). Il PDP annullato che resta `ATT` non
> esiste più. D-4 è chiusa.

## 6. Decisioni aperte (Tid)

| # | Domanda | Proposta |
| --- | --- | --- |
| ✅ D-1 | Ricalcolo DEFINER su tutto il PDP (§3.1) al posto del calcolo INVOKER del singolo anello | sì. ✅ **Decisa da Tid il 2026-12-01** |
| ✅ D-2 | La copia `pdp_id` istanza → cliente (§3.3) | (a) guard: un'istanza con un cliente non cambia PDP. ✅ **Decisa da Tid il 2026-12-01: (a)** |
| ✅ D-3 | Le catene sbagliate già presenti nei dati di dev | nessuna bonifica: sono dati di test. ✅ **Decisa da Tid il 2026-12-01** |
| ~~D-4~~ | ~~Lo stato del PDP sull'annullamento (§5)~~ | ✅ chiusa dal giro T3 (2026-11-30): lo stato di occupazione non esiste più |
| ✅ D-5 | L'istanza rimasta senza cliente dopo una DELETE (§3.2) | il ricalcolo legge anche le istanze del PDP senza cliente e le stacca. ✅ **Decisa da Tid il 2026-12-01** |
| ✅ D-6 | La catena delle istanze **fittizie** (senza PDP, per chiave soggetto, utility, emittente: C-9, `fn_clienti_stessa_chiave`), che il §3.1 non copre (§9) | lo stesso ricalcolo, con due perimetri: per PDP e per chiave del cliente manuale. Una sola regola «anello valido», due modi di trovare i vicini. ✅ **Decisa da Tid il 2026-12-01: come proposta** |
| ✅ D-7 | Dove si chiude il permesso del ricalcolo (§9, correzione di §3.1) | il ricalcolo è chiamato solo dalla funzione di trigger, che diventa anche lei `SECURITY DEFINER`; oppure EXECUTE resta a `zeroerp_app` e la funzione si dichiara innocua (un `pdp_id`, nessun dato restituito). Proposta: la seconda, più semplice e già argomentata in §3.1. ✅ **Decisa da Tid il 2026-12-01: la seconda**, EXECUTE resta a `zeroerp_app` |
| ✅ D-8 | Il guard di D-2 (a) e il passaggio `NULL → X`: un'istanza vera nata senza PDP, che ha già un cliente, riceve il suo PDP (§10.3) | il passaggio è ammesso solo da `NULL` a un PDP, e porta con sé il riallineamento di `clienti.pdp_id` e il ricalcolo; `X → Y` e `X → NULL` restano vietati dal guard. ✅ **Decisa da Tid il 2026-12-01: come proposta** |
| ✅ D-9 | Il pre-contrattuale (`PR`) con una data di attivazione è un anello della catena? (§10.3) | no: è anello solo chi «è o è stato una fornitura», la stessa lista di C-2 di `fn_clienti_stessa_chiave`, per tutti e due i perimetri. Il `PR` entra nella catena quando si attiva. ✅ **Decisa da Tid il 2026-12-01: come proposta** |
| ✅ D-10 | Un'istanza fittizia può avere billing account di più utility, cioè stare in più catene con un solo `parent_istanza_id` (§10.3) | un'istanza fittizia ha una sola utility, con un guard al COMMIT; se il modello la vuole a più utility, la catena delle fittizie non può stare sull'istanza e il D-6 va ripensato. ✅ **Decisa da Tid il 2026-12-01: una sola utility**, col guard |

## 7. Consegna prevista (dopo le decisioni)

> ⚠️ **Superata dalla consegna vera, §11 (2026-12-01).** La tabella e il pgTAP qui sotto sono il piano di partenza.

> ⚠️ **Da rileggere con §10 (2026-12-01):** il trigger di `clienti` diventa tre (§10.1), si aggiunge il trigger su
> `istanze_utilities` (§10.2), il caso 3 del pgTAP esce (§10.1), e il giro aggiorna guide, nota di dominio e `manual/`
> (§10.4).

| ChangeSet | Cosa |
| --- | --- |
| `20_code/anagrafiche/2026MMDD-NN-create-fn-ricalcola-catena-istanze-pdp` | la funzione DEFINER, REVOKE e COMMENT |
| `20_code/anagrafiche/2026MMDD-NN-create-trigger-clienti-ricalcola-catena-istanze` | il trigger `AFTER`, DROP di `z10_set_parent_istanza` |
| `20_code/anagrafiche/2026MMDD-NN-drop-trgfn-clienti-set-parent-istanza` | il ritiro della funzione vecchia |
| (D-2 a) `20_code/anagrafiche/…-guard-istanze-pdp-immutabile-con-cliente` + CSV `codici_errore`/`messaggi_errore` | il guard e il suo codice |

pgTAP nuovo, `anagrafiche/test-catena-istanze-pdp-v1`, che i soggetti **se li costruisce**:

1. struttura: il trigger è `AFTER`, senza colonne (`tgattr` vuoto), e la funzione è DEFINER;
2. A → B → C su un PDP; B passa da `AT` ad `AN` cambiando **solo** `stato_cliente_id` → B senza
   padre, C punta ad A;
3. ~~B riattivato → C torna a B;~~ ⚠️ esce: `AN` è terminale (§10.1);
4. un cliente inserito fra A e C → C punta a lui;
5. `data_attivazione` di B spostata oltre C → A → C → B, senza cicli;
6. **due emittenti**: A dell'emittente X, B dell'emittente Y; l'operatore di Y (veste e utente
   impostati) crea B → B punta ad A, che lui non vede;
7. un UPDATE che non cambia né stato né date né PDP non riscrive nessuna istanza (letto dal
   `ctid`);
8. (D-2 a) cambiare `pdp_id` a un'istanza con un cliente → il codice nuovo.

Poi il censimento dei pgTAP di §4 e i due presidi per una funzione plpgsql nuova
(`dbops/test-riferimenti-morti-v1`, `script/test-catalogo-messaggi-errore-completo`).

## 8. Ricadute su BE/FE

> ⚠️ **Riscritto il 2026-12-01 col giro (§11).** Prima diceva «nessuna attesa» e un codice solo.

La catena resta un dato che calcola il DB, e il BE la legge dalle viste, che non cambiano contratto. Il giro porta però
due rifiuti nuovi e un cambio di valore, che il team BE/FE censisce **all'arrivo del giro** (`/arrivi-db`), prima di
cominciare:

1. **Due codici errore nuovi**, entrambi `CONFLITTO_STATO`: `E_ISTANZA_PDP_CON_CLIENTE` (campo `pdp_id`) e
   `E_ISTANZA_FITTIZIA_PIU_UTILITY` (nessun campo). Vanno in `error_policies_generated.py` con policy e fallback, come
   tutti.
2. **Censisci i punti del backend che cambiano `istanze_utilities.pdp_id` su un'istanza esistente.** Da oggi, se
   l'istanza ha un cliente, il cambio è rifiutato; passa solo il primo PDP di un'istanza che non ne aveva, e solo se è
   della utility del cliente (`E_PDP_UTILITY_MISMATCH`). La sessione DB non ha cercato in `backend/`: nessun elenco
   chiuso di file.
3. **Censisci i punti che agganciano un billing account a un'istanza esistente** (il percorso «da pratiche» di
   `ClientiService.crea_cliente`, `p_istanza_utility_id` di `fn_crea_cliente` e `fn_crea_billing_account`, e ogni altro):
   su un'istanza fittizia un servizio diverso da quello che ha è rifiutato. La creazione manuale apre sempre
   un'istanza nuova, e non cambia. I test Django che costruiscono un secondo servizio su un'istanza fittizia si
   riscrivono su un'istanza vera, come i quattro pgTAP di §11.2.
4. **I lettori di `parent_istanza_id`** (dalle viste `vw_istanze_utilities_dettaglio`,
   `vw_istanze_dati_precontrattuali_dettaglio`): cambia il valore in due casi, e il lettore che contava sul vecchio lo
   dichiara. Un cliente pre-contrattuale con la data di attivazione non è più un anello (D-9); un'istanza vera senza
   PDP non ha più precedente.
5. **`40P01` sulle scritture della catena si ripete** (V-2, §11.8): due transazioni che, in istruzioni diverse, prendono i
   perimetri di due catene in ordine opposto possono andare in deadlock, e PostgreSQL ne annulla una. Le scritture che
   passano dai ricalcoli (clienti, `istanze_utilities.pdp_id`/`fittizia`, il collegamento BA → azienda) vanno ripetute
   su `40P01`, se il BE non lo fa già in generale.

### 8.1 Esiti BE (sessione `dev/backend-tid`, 2026-12-01)

1. **Codici**: `error_policies_generated.py` rigenerato (solo le due voci nuove, entrambe `CONFLITTO_STATO`; nessuna
   classe esistente spostata, `--check` pulito); le due frasi di ripiego, senza `%s`, in `error_messages_fallback.py`.
2. **Chi cambia `istanze_utilities.pdp_id` su un'istanza esistente**: nessuno nel backend. Nessun `UPDATE` sulla tabella
   e nessuna funzione DB chiamata dal BE la scrive.
3. **Chi aggancia un billing account a un'istanza esistente**: un punto solo, `ClientiService.crea_cliente` con
   l'istanza indicata e il BA no (il percorso «da pratiche», `p_istanza_utility_id` di `fn_crea_cliente`). Il rifiuto
   arriva intatto: i due traduttori del percorso (`create_with_constraint_mapping`, `utility_gestita_tradotta`)
   intercettano solo `IntegrityError`, e il guard solleva un P0001 col codice, che il middleware traduce in 409.
   Il collegamento BA → azienda lo scrive solo `EmittentiFiscaliRepository.imposta_predefinita`, sulla riga della
   predefinita (`billing_account_id` NULL), dove il trigger di `-38` non fa nulla.
   **Test Django**: un solo file costruiva un secondo servizio su un'istanza fittizia,
   `anagrafiche/tests/db/test_lookup_forniture_per_ba_db.py` (4 rossi dopo il giro). Fixture adeguata come i pgTAP di
   §11.2: l'istanza del builder diventa vera, col suo civico; 4/4 verdi. Altri sei moduli DB su BA e istanze, verdi
   senza modifiche.
   **Presidio del trasporto** (nuovo, `anagrafiche/tests/db/test_istanza_fittizia_una_utility_db.py`, verde):
   `crea_cliente` sull'istanza fittizia di un cliente manuale, con un'altra utility senza PDP e senza BA, risponde
   `E_ISTANZA_FITTIZIA_PIU_UTILITY`, 409, col codice dell'istanza nel messaggio. Prova il percorso, non la regola (che ha
   i suoi pgTAP): se uno dei due traduttori allarga la cattura, il codice diventa un errore generico e solo questo test
   lo vede. Nessuna interfaccia chiama oggi questo ramo: `ClienteDrawer` crea il cliente sempre in modo manuale, su
   un'istanza nuova.
4. **Lettori di `parent_istanza_id`**: nessuno in BE né in FE; le due viste delle istanze non le legge l'applicazione.
5. **`40P01`**: il BE lo fa già in generale. Da API diventa `E_DATABASE_RETRYABLE` (409, `Retry-After`, `ui_action`
   `show_retry_dialog`: il FE propone di riprovare); nella coda lavori l'eccezione non dichiarata vale come
   transitoria e si ritenta con backoff. Nessuna modifica.

## 9. Rilettura sul catalogo dopo il giro T3 (2026-12-01)

Catalogo di dbdev del 2026-12-01, dopo il giro T3 della revisione di `anagrafiche` (`c252dffb4`, PR #315).

**Regge:**

* `trg_clienti_z10_set_parent_istanza_ins_upd` è ancora `BEFORE INSERT OR UPDATE OF pdp_id, data_attivazione`, con
  `WHEN (new.data_attivazione IS NOT NULL)`. `trgfn_clienti_set_periodo` azzera ancora le date dell'annullato, e viene
  prima per nome. §2.1 è vero, e i due rami dell'annullato sono morti due volte: lo dice il `WHEN`, e dal giro T3
  l'annullato non nasce (D-T3-8);
* la funzione è ancora INVOKER, scrive un anello solo e cerca il predecessore in `clienti` sotto RLS (§2.2, §2.3);
* `trgfn_clienti_sync_pdp` copia ancora `pdp_id` dall'istanza solo quando si scrive il cliente, e
  `istanze_utilities.pdp_id` non è bloccato (S17, D-2). Il giro T3 ha aggiunto un guard sul cambio di `pdp_id`
  dell'istanza, ma solo verso un PDP fuori servizio (D-T3-3-bis): D-2 resta aperta;
* la DELETE del cliente c'è ancora, dietro `zeroerp.maintenance_ruoli_delete` (la riga «B cancellato» di §2.2);
* S35: nessun `CHECK (parent_istanza_id <> id)`, e la FK lo ammette;
* i tre pgTAP di §4 esistono.

**Superato:** il §5 e D-4 (sopra), e il nome del trigger del clone del catasto (corretto in §1).

**Da correggere nella forma di §3.1, prima di costruire:**

* **Il permesso.** «EXECUTE revocato a `PUBLIC` e a `zeroerp_app`: la chiama solo il trigger» non funziona: una funzione
  di trigger INVOKER chiama il ricalcolo con l'utente della sessione, e senza EXECUTE l'app si ferma alla prima scrittura
  di un cliente. Si decide con D-7.
* **«Anello valido» ha ora una forma nel modello.** Dal giro T3 il legame PDP-cliente è il **periodo** del cliente (D-T3-1).
  `periodo` è NULL esattamente quando il cliente è annullato o senza attivazione (`trgfn_clienti_set_periodo`), e la
  chiusura è inclusiva (D-T3-9). Il ricalcolo legge `periodo IS NOT NULL` e ordina per `lower(periodo)`, invece di
  ripetere `data_attivazione IS NOT NULL AND stato <> 'AN'`: è la stessa regola, letta dalla sede che il modello ha scelto.
  ⚠️ `fn_cliente_del_pdp` (INVOKER) e `fn_check_pdp_occupato` (DEFINER) rispondono a «chi c'è quel giorno», non a «chi
  viene prima»: non sono il BB della catena. La scelta DEFINER di `fn_check_pdp_occupato` (il PDP è fisico e attraversa
  le aziende) è però lo stesso argomento di D-1, e lo conferma.
* **Le istanze fittizie** (C-9). La funzione di oggi ha un secondo ramo: senza PDP, sull'istanza fittizia, il
  predecessore si cerca per chiave del cliente manuale (`fn_clienti_stessa_chiave`). Il §3.1 ricalcola solo per PDP,
  quindi ritirando la funzione quel ramo si perderebbe. Si decide con D-6.

Il brief resta aperto. Il giro di §7 prende le tre correzioni, e il pgTAP di §7 prende i casi delle fittizie e di S35.

## 10. Analisi critica (2026-12-01)

Letta sulla doc auto-generata (funzioni, vincoli e trigger di `clienti`, `istanze_utilities`, `pdp`,
`billing_account`), sul seed di `config.stati_cliente` e `config.transizioni_stati_cliente` e sulle guide di
`scripts/guide_coinvolte.py`. Tutto ciò che segue è struttura (contratto), non conteggi.

### 10.1 Errori di forma: si correggono senza decisioni

1. **Il trigger di §3.2 non si può creare.** PostgreSQL rifiuta una `WHEN` che legge `OLD` in un trigger che scatta
   anche su `INSERT`, e una che legge `NEW` se scatta anche su `DELETE`. Diventano tre trigger sulla stessa funzione:
   `trg_clienti_z10_ricalcola_catena_istanze_aft_ins`, `…_aft_upd` (con la `WHEN` di §3.2) e `…_aft_dlt`. La funzione
   sceglie i perimetri da `TG_OP`. Il caso 1 del pgTAP li verifica tutti e tre.
2. **`AN` è terminale.** In `config.transizioni_stati_cliente` lo stato 14 (`AN`) non ha transizioni in uscita: il guard
   `trgfn_clienti_guard_stato_date` risponde `E_CLIENTE_STATO_TRANSIZIONE_INVALIDA`. La riga «B riattivato da `AN`» di
   §2.2 e il caso 3 del pgTAP escono. La guida `gestione-delle-istanze-utility` lo dice già («un cliente chiuso non si
   riapre»).
3. **L'advisory lock.** `pg_advisory_xact_lock(int4, int4)` non accetta un `bigint` senza cast, e il cast va in overflow
   oltre 2³¹. Si usa la forma a un argomento `bigint`, con un hash del namespace e della chiave
   (`hashtextextended`). La chiave delle fittizie (soggetto + utility + emittente) ha un namespace suo. La funzione resta
   `VOLATILE`: in READ COMMITTED la query dopo il lucchetto prende una fotografia nuova e vede il cliente appena
   committato dall'altra transazione. Va scritto nel commento.
4. **D-5 sulle fittizie.** «Il ricalcolo legge le istanze del PDP senza cliente» non trova un'istanza fittizia, che di PDP
   non ne ha. Sulla `DELETE` di un cliente fittizio, l'istanza `OLD.istanza_utility_id` si stacca direttamente.
5. **S35.** Il `CHECK (parent_istanza_id <> id)` fallisce all'apply se su dbdev c'è già un'istanza padre di sé stessa
   (non c'era: §11.4).
6. **§4, i pgTAP esistenti.** `anagrafiche/test-istanza-cliente-chain` prova l'`AN` in INSERT, che dal giro T3 (D-T3-8) è
   vietato: si rilegge prima di dire che resta verde «senza ritocchi».

### 10.2 Buchi di perimetro

1. **L'istanza che entra o esce dalle fittizie.** `istanze_utilities.fittizia` si può cambiare
   (`trg_istanze_utilities_z90_guard_clienti_chiave` presidia proprio quel passaggio). Quando cambia, la catena della
   chiave che l'istanza lascia, o in cui entra, va ricalcolata, e il trigger di `clienti` non scatta. Serve
   `trg_istanze_utilities_z60_ricalcola_catena_aft_upd`, `AFTER UPDATE` con `WHEN (OLD.fittizia IS DISTINCT FROM
   NEW.fittizia OR OLD.pdp_id IS DISTINCT FROM NEW.pdp_id)`, che ricalcola i perimetri vecchi e nuovi dei suoi clienti.
   Il ramo `pdp_id` serve solo se D-8 ammette `NULL → X`.
2. **Il lato cliente è chiuso, e va scritto.** `trg_clienti_a10_lock_columns_upd` blocca `billing_account_id`,
   `istanza_utility_id`, `soggetto_ruolo_id` e `utility_id`: la chiave delle fittizie e l'istanza di un cliente non
   cambiano. È il motivo per cui la `WHEN` di `…_aft_upd` può limitarsi a PDP, data di attivazione e stato.
3. **D-7, la postura.** Il ricalcolo è una DEFINER senza guard che l'app può eseguire. Prima di scriverla si controlla
   che i presidi di postura sulle DEFINER eseguibili dall'app non la segnalino; se la segnalano, l'eccezione si
   dichiara nel changeSet, col motivo di §3.1.
4. **§4, il clone del catasto sotto DEFINER.** «Va verificato che `catasto_unita_immobiliari` non abbia guard che
   leggono l'utente» resta da fare, prima di scrivere. L'audit invece è a posto: `script.trgfn_audit_data_user_generic`
   legge `script.fn_nome_utente_di_sessione`, quindi anche sotto DEFINER scrive l'operatore.

### 10.3 Tre domande per Tid (D-8, D-9, D-10)

**D-8 — Un'istanza vera senza PDP che riceve il suo PDP.** ⚠️ *La ragione del «nuovo allaccio» qui sotto è smentita dal contratto: §11.3 (2026-12-01). La decisione resta.* Il modello ammette un'istanza vera senza PDP (la funzione di
oggi ha un ramo apposta, e `chk_iu_pdp_not_fittizia` vieta il PDP solo alle fittizie). Il caso è quello del nuovo
allaccio: il contratto c'è, il codice del punto lo assegna il distributore dopo. D-2 (a) vieta il cambio di `pdp_id`
quando l'istanza ha un cliente, ma non dice se vale anche da `NULL`. Se lo vieta, quell'istanza non riceverà mai il suo
PDP; se lo ammette, la copia `clienti.pdp_id` resta vecchia, cioè il difetto che (a) doveva chiudere.
Proposta: si ammette solo `NULL → X`, con il riallineamento della copia sul cliente e il ricalcolo (il trigger di
§10.2.1); `X → Y` e `X → NULL` restano vietati dal guard di D-2 (a).

**D-9 — Il pre-contrattuale è un anello?** Oggi convivono tre risposte:

* il ramo PDP della funzione di oggi: anello chiunque non sia `AN`, quindi anche un `PR` con una data di attivazione;
* §9: `periodo IS NOT NULL`. `trgfn_clienti_set_periodo` azzera le date solo con `codice_interno = 'AN'`, quindi anche
  qui il `PR` con data è dentro;
* la catena delle fittizie, attraverso `fn_clienti_stessa_chiave`: anello solo chi «è o è stato una fornitura» (`AT`,
  `RS`, `SF`, `SC`, `CH`, `CM`, `CW`, `CF`). `PR` e `AG` sono fuori, per la decisione C-2 del 2026-10-13
  (`_chiave-unica-cliente`: il pre-contrattuale «si sta preparando e si prepara anche accanto a un attivo»).

D-6 chiede «una sola regola anello valido», e oggi le regole sono due. Proposta: vale la regola di C-2 per tutti e due i
perimetri. Un `PR` non è ancora una fornitura, quindi non è un anello; quando passa ad `AT` lo stato cambia, il ricalcolo
scatta e il cliente entra nella catena. È il completamento di una decisione già presa (C-2), non una revoca. La regola
si scrive una volta sola: o si legge da `fn_clienti_stessa_chiave` estesa al PDP, o si estrae in un predicato comune.

**D-10 — Un'istanza fittizia con più utility.** Un'istanza non ha utility: la dichiarano i suoi billing account, e
`uq_billing_instance_utility (istanza_utility_id, utility_id)` ne ammette più d'uno, uno per utility. Sulle fittizie la
chiave della catena contiene l'utility: un'istanza con un BA luce e un BA gas sta in **due** catene, ma ha **un solo**
`parent_istanza_id`. Due ricalcoli lo scriverebbero a turno, e vince l'ultimo. Il difetto c'è già oggi nel ramo C-9;
il ricalcolo per chiave lo renderebbe sistematico. Proposta: un'istanza fittizia ha una sola utility, con un guard al
COMMIT accanto a `E_ISTANZA_EMITTENTI_DIVERSI` (la creazione manuale apre comunque un'istanza nuova per ogni fornitura).
Se invece il modello vuole fittizie a più utility, la catena delle fittizie non può stare su `istanze_utilities`, e D-6
va ripensata prima del giro.

### 10.4 Guide e documenti: esiti

| Documento | Esito | Nel giro |
| --- | --- | --- |
| `guide/generazione-cliente.md` | guida indietro: descrive `trgfn_clienti_set_parent_istanza` come `BEFORE … UPDATE OF` (tabella dei trigger, schema della cascata, «Passo 1») | si aggiorna |
| `guide/gestione-delle-istanze-utility.md` | coerente (la catena dei subentri, il cliente chiuso che non si riapre); dopo D-9 e D-10 si rilegge il paragrafo sulla catena delle fittizie | si rilegge |
| `guide/catasto-delle-istanze.md` | coerente: il clone parte dal padre, chiunque lo scriva | si rilegge il nome del trigger |
| `dbzero/anagrafiche/_chiave-unica-cliente.md` | guida indietro quando la funzione si ritira: la nomina fra i tre lettori del predicato C-4 | si aggiorna; con D-9 diventa il punto in cui si scrive la regola dell'anello |
| COMMENT di `fn_clienti_stessa_chiave` | idem, nomina il lettore ritirato | changeSet di COMMENT |
| `manual/` di `trgfn_clienti_set_parent_istanza`, `clienti`, `istanze_utilities`, `trgfn_iu_clone_catasto_from_parent`, `script/manual/fn_subentro_cliente` | nominano la funzione ritirata | il primo si cancella, gli altri si aggiornano |

Le altre guide restituite dallo script (`architettura-permessi-e-autorizzazioni`, `configurazione-liste`,
`gestione-degli-indirizzi`, `gestione-dei-contatti`, `iva-risolutore-di-riga`, `pgtap-come-si-scrive-un-test`,
`soggetti-e-ruoli-anagrafici`, `uso-di-obsoleto`) nominano `clienti` o `istanze_utilities` per altro: non descrivono
la catena, coerenti.

> ⚠️ **Corretto da `/verifica-db` (2026-12-01).** Lo script, rilanciato sugli oggetti del giro, trova anche le due sedi
> del collegamento BA → azienda, su cui `-38` monta un trigger: `_emittente-del-billing-account` era **indietro** (la
> tabella «Come cambia l'azienda di un billing account» non diceva che i clienti manuali cambiano catena: riga
> aggiornata); `guide/emittenti-fiscali` è **coerente** (rimanda alla nota e a `generazione-cliente` per gli effetti).
> Tre nomi del giro non li citava nessuna guida: `fn_guard_istanza_fittizia_una_utility` e
> `trgfn_efba_ricalcola_catena_istanze` entrano nel «Vedi anche» di `gestione-delle-istanze-utility` (con
> `fn_ricalcola_catena_istanze_chiave`), `trgfn_istanze_utilities_ricalcola_catena` nell'elenco del subentro di
> `generazione-cliente`. `dbops.rls_perimetro_debito` (il `-46`, dell'altro brief) è un registro interno.

## 11. Il giro (2026-12-01)

Scritto e provato sullo scratch il 2026-12-01, col via di Tid e il range `20261129-31 … -45` (usati `-31 … -38`, i
segnaposto avanzati tolti). **Applicato da Tid il 2026-12-01**: pgTAP verdi, doc auto-generata rigenerata.

### 11.1 Che cosa nasce, che cosa si ritira

| ChangeSet | Che cosa |
| --- | --- |
| `00_schema/anagrafiche/20261129-31` | `chk_istanze_utilities_parent_non_se_stessa` (S35) |
| `20_code/anagrafiche/20261129-32` | `fn_stati_cliente_fornitura()`, l'elenco degli stati di fornitura (D-9, regola del 2); `fn_clienti_stessa_chiave` lo legge |
| `20_code/anagrafiche/20261129-33` | `fn_ricalcola_catena_istanze_pdp`, `fn_ricalcola_catena_istanze_chiave`, `fn_ricalcola_catena_dell_istanza` (DEFINER, lucchetto per perimetro, D-1, D-5, D-6, D-7); COMMENT di `script.fn_subentro_cliente` |
| `20_code/anagrafiche/20261129-34` | tre trigger AFTER su `clienti` (`_ins`, `_upd` con la `WHEN`, `_dlt`); via `trgfn_clienti_set_parent_istanza` e il suo trigger |
| `20_code/anagrafiche/20261129-35` | `fn_guard_istanza_pdp_con_cliente` + trigger a05 su `istanze_utilities` (D-2 a, D-8): `E_ISTANZA_PDP_CON_CLIENTE` |
| `20_code/anagrafiche/20261129-36` | trigger z60 su `istanze_utilities` (cambio di `fittizia` o di `pdp_id`): riallinea `clienti.pdp_id` (D-8) e ricalcola le catene (§10.2.1) |
| `20_code/anagrafiche/20261129-37` | `fn_guard_istanza_fittizia_una_utility` + trigger sul BA (alla nascita) e sull'istanza (quando diventa fittizia), D-10: `E_ISTANZA_FITTIZIA_PIU_UTILITY` |
| `20_code/anagrafiche/20261129-38` | trigger z60 su `emittenti_fiscali_billing_account`: il BA che nasce collegato o cambia azienda sposta i clienti fittizi di catena (§11.3) |
| `80_data/sql/config/codici_errore.csv`, `messaggi_errore.csv` | i due codici (messaggi id 1581, 1582) |

Doc: `generazione-cliente`, `gestione-delle-istanze-utility`, `catasto-delle-istanze`, la nota `_chiave-unica-cliente`,
sei pagine `manual/` riallineate; la scheda `manual/trgfn_clienti_set_parent_istanza.md` cancellata (la pagina
auto-generata sparisce alla rigenerazione).

### 11.2 Le prove

`scripts/prova_changeset.py`, sullo scratch, da owner, col mirror dei due codici simulato in uno YAML dello scratchpad.

* ⚠️ **Rosso al runner di Tid (2026-12-01), corretto lo stesso giorno.** I casi 19-20 cancellavano un cliente con la GUC
  `zeroerp.maintenance_ruoli_delete`: da app la porta resta chiusa (`script.fn_porta_manutenzione_aperta` la apre alla
  sola sessione del migratore), `E_DELETE_NOT_ALLOWED`, e il file si interrompeva. La prova da owner non poteva vederlo.
  La cancellazione è passata a un file suo, **`anagrafiche/test-catena-istanze-cancellazione-v1`** (4 test,
  `pgtap-runner: owner` col motivo), che prova anche il ramo delle fittizie (la chiave letta dal cliente tolto). Il file
  principale resta come app, 28 test. Col runner su dbdev: **28/28** come app (compresi 16-17, la RLS) e **4/4** da owner.
* **`anagrafiche/test-catena-istanze-v1`** (nuovo; nella prima stesura 30 test, i numeri qui sotto sono quelli di allora): 29 ok. Il **16** è rosso per costruzione: è la
  precondizione «l'operatore dell'altra azienda non vede C», e da owner la RLS non c'è. Il 16 e il 17 (il predecessore di
  un'altra azienda) li prova solo il runner come app, dopo l'apply. Prova di mutazione: tolti `-35 … -38`, diventano
  rossi esattamente i casi che reggono (18, 23, 24, 27, 29, 30).
* **Quattro pgTAP adeguati a D-10**, perché costruivano un secondo servizio su un'istanza fittizia (la riga che il
  modello ora rifiuta, linee-guida-sql §11.14: si corregge la fixture): `anagrafiche/test-istanza-nasce-col-ba-v1`,
  `anagrafiche/test-un-ba-un-cliente-v1`, `anagrafiche/test-fn-crea-cliente-v1` (caso 7 su un'istanza vera `t_ba0`),
  `vendite/test-vw-dash-competenza-gruppi-cliente-v1`. L'istanza del caso diventa vera, col suo civico. Tutti verdi.
* **Senza differenze** (stessi ok prima e dopo: gli altri 46 dei 50 file provati): i tre della catena di §4, i test di `anagrafiche`, `rls`,
  `script`, `vendite` che scrivono istanze, clienti o il collegamento all'azienda, quelli che pescano una seconda
  utility, e i presidi `dbops/test-riferimenti-morti-v1`, `script/test-catalogo-messaggi-errore-completo`,
  `dbops/test-definer-senza-public-v1` (dopo il `REVOKE … FROM PUBLIC` sulle due funzioni di trigger DEFINER),
  `script/test-parallel-safe-non-solleva-v1`, `dbops/test-comment-al-presente-v1`. Quattro file hanno rossi **già
  presenti senza l'estratto**, identici dopo: test di perimetro girati da owner (`test-billing-account-guard-cf-confrontabile-v1`,
  `test-rls-billing-account-returning-secondo-emittente`, `test-esecutivi-ba-coppia-v1`, `config/test-porta-override-permessi-v1`).
* Cancelli statici verdi: `guardrail_comment_al_presente`, `guardrail_forme_changeset`, `guardrail_sql_letterali`,
  `guardrail_run_on_change`, `guardrail_ddl_su_trigger_automazione`, `guardrail_pgtap_preambolo`,
  `guardrail_pgtap_testo_catalogo`.
* La suite intera non è girata: la lancia Tid alla chiusura (AGENTS.md). Il builder dei pgTAP che crea billing account
  (`fn_pgtap_crea_cliente_ba`) fa un'istanza nuova con un servizio solo: D-10 non lo tocca.

### 11.3 Che cosa ha corretto il giro

* **La ragione di D-8.** `trgfn_clienti_sync_utility_from_ba` pretende il PDP per le utility che lo chiedono
  (`E_PDP_OBBLIGATORIO`) e lo vuole della utility del cliente (`E_PDP_UTILITY_MISMATCH`). Il nuovo allaccio di luce e gas
  **non** passa da un'istanza senza PDP con un cliente, come diceva §10.3: il cliente nasce già col PDP. Il primo PDP su
  un'istanza con clienti resta possibile solo per le utility che non lo chiedono. La decisione non cambia (il guard
  ammette `NULL → X`, la copia si riallinea, il PDP di un'altra utility è rifiutato dal guard che c'era già).
* **Su un PDP un'istanza ha al più un cliente**, per la stessa regola (utility del cliente = utility del PDP, un BA per
  istanza e utility). Il ricalcolo raggruppa comunque per istanza: un'istanza non è mai padre di se stessa.
* **Un quarto evento sposta la catena delle fittizie**: il collegamento del billing account all'azienda. La chiave
  contiene l'azienda dell'installazione, e il cambio è ammesso finché il BA non ha documenti
  (`fn_guard_ba_cambio_emittente`; il pgTAP della chiave unica lo esercita, «movimento 2»). È `-38`. Il collegamento non
  si toglie e non si sposta su un altro conto: niente DELETE, niente cambio di `billing_account_id`.
* **Un'istanza senza perimetro resta senza precedente**: vera senza PDP, o senza clienti. La funzione ritirata la
  lasciava com'era. Unico scrittore di `parent_istanza_id` nel database era la funzione ritirata; nel backend nessuno
  (letto il 2026-12-01).
* **`%TYPE[]` non è ammesso nel `RETURNS`**: `fn_stati_cliente_fornitura` restituisce `varchar[]`, con la ragione
  accanto (linee-guida-sql §5g).
* **§10.2.4, il clone del catasto sotto DEFINER**: chiuso. `catasto_unita_immobiliari` ha solo i trigger generati
  (audit, `tx_id`, storico) e nessuna RLS che legga l'utente; l'audit scrive l'operatore della sessione.

### 11.4 Fatti datati (2026-12-01)

* Su scratch e dbdev nessuna istanza è padre di se stessa, e nessuna istanza fittizia ha billing account di due
  utility: `-31` e `-37` entrano senza bonifica.

### 11.5 Garanzie ritirate

Nessuna proprietà su cui un lettore contasse viene tolta. Cambiano due valori di `parent_istanza_id` (il PR con data non
è più un anello; l'istanza vera senza PDP non ha precedente): lettori lato DB censiti, il clone del catasto
(`script.fn_clone_catasto_from_parent_by_istanza`, `fn_get_catasto_source_by_istanza`) e le due viste delle istanze. Il
clone su un padre `NULL` non fa niente, e non toglie un'unità già clonata. Il lato applicativo è il punto 4 di §8.

### 11.6 `/verifica-db` (2026-12-01)

Rilette sul catalogo di dbdev (tutti e nove i changeSet del perimetro, `-31 … -38` e il `-46` dell'altro brief, applicati
alle 11:22 e non pushati) e sulla doc auto-generata. Nessun numero doppio; nessun changelog pushato modificato.

**Corretto, senza toccare changeSet:**

* [x] `guide/generazione-cliente`, «Passo 1»: la catena era descritta al contrario («per precedente quella che la segue
  nel tempo»); ora «quella attivata subito prima».
* [x] Il pgTAP `anagrafiche/test-catena-istanze-v1` non costruiva l'istanza che **diventa** fittizia: né il trigger
  z55 del guard di D-10 (il caso 28 prova solo la nascita del billing account) né l'ingresso nella catena della chiave
  (il ramo di §10.2.1 provato era solo l'uscita, caso 27). Tre casi nuovi, plan 31: 29 (precondizione: l'istanza vera
  senza PDP non ha precedente), 30 (entra nelle fittizie e punta al cliente precedente della chiave), 31 (un'istanza
  vera con due utility non diventa fittizia, `E_ISTANZA_FITTIZIA_PIU_UTILITY`). Prova sullo scratch, da owner: 30 ok,
  1 not ok, il 16 (la RLS, rosso per costruzione come prima); 29, 30 e 31 verdi.
* [x] Quattro pgTAP nominavano nei commenti la funzione ritirata (`test-cliente-manuale-chiave-unica-v1`,
  `test-catasto-unita-della-sua-istanza-v1`, `test-istanza-cliente-chain`, `test-simula-subentro`): commenti
  riallineati, asserzioni intatte.
* [x] Guide e note: §10.4, nota della verifica.

**V-1 — ✅ decisa da Tid il 2026-12-01 («estrai pure, giro breve»), eseguita: `20261129-47`, sotto.** *La terza copia degli stati di fornitura.* `anagrafiche.trgfn_clienti_guard_stato_date`
scrive `v_a IN ('AT', 'RS', 'SF', 'SC', 'CH', 'CM', 'CW', 'CF')` per «lo stato pretende la data di attivazione»: è
l'elenco di `fn_stati_cliente_fornitura` («è o è stato una fornitura»), e nel modello le due cose coincidono, perché
un cliente che è stato fornitura è stato attivato. Con la regola del 2 l'elenco si legge da lì (un `CREATE OR REPLACE`
di `trgfn_clienti_guard_stato_date` in un changeSet nuovo, dal corpo del catalogo). Il sottoinsieme dei chiusi
(`'CH', 'CM', 'CW', 'CF'`, due volte nello stesso corpo) è un'altra domanda, e resta. Proposta: estrarre in un giro
breve; se Tid vede le due domande come diverse, lo si scrive nel `COMMENT` delle due funzioni.

* [x] **ChangeSet** `20_code/anagrafiche/20261129-47-update-guard-stato-date-stati-fornitura`: il corpo dal catalogo
  (uguale alla doc auto-generata, ultima revisione `20261129-24`), una riga cambiata (`v_a = ANY
  (anagrafiche.fn_stati_cliente_fornitura())`); il `COMMENT` di `fn_stati_cliente_fornitura` nomina il terzo lettore.
  Nessuna proprietà fuori dal corpo da ripetere.
* [x] **pgTAP**: la regola non aveva un caso (prova di mutazione con la condizione svuotata: tutto verde). Nuovo caso 13
  di `anagrafiche/test-cliente-chiusura-inclusiva-e-nascita-v1`: ogni stato del catalogo, fatto nascere senza date,
  chiede l'attivazione esattamente in `AT, CF, CH, CM, CW, RS, SC, SF` (l'elenco atteso è scritto nel test).
* [x] **Prova** (`prova_changeset.py`, scratch, 2026-12-01): con il `-47`, uguali prima e dopo e verdi
  `test-cliente-manuale-chiave-unica-v1` (29), `test-cliente-chiusura-inclusiva-e-nascita-v1` (13),
  `test-catena-istanze-v1` (30 + il 16, rosso da owner per costruzione), `dbops/test-riferimenti-morti-v1`,
  `dbops/test-comment-al-presente-v1`, `script/test-catalogo-messaggi-errore-completo`. Col mutante il 13 è rosso.
* [x] **Doc**: `manual/trgfn_clienti_guard_stato_date` (la sede dell'elenco, il test, la nota di migrazione) e la nota
  `_chiave-unica-cliente`. Guide verificate (`guide_coinvolte.py`): `generazione-cliente` e
  `gestione-delle-istanze-utility` coerenti (dicono già che ogni stato pretende la sua data).
* [x] **Tid** (2026-12-01): apply del `-47`, il pgTAP del caso 13 verde, doc auto-generata rigenerata.

**Fuori dai changeSet, segnalato e non corretto (applicati):** l'intestazione del `-38` rimanda a «§10.5» di questo
brief, che non c'è: il collegamento all'azienda è in §11.3. È un commento YAML, fuori dal checksum; resta com'è.

### 11.7 I lucchetti sotto concorrenza (2026-12-01)

Chiesta da Tid dopo `/verifica-db`. Lo scratch non si presta: due transazioni vere devono **committare**, e lì una
fixture committata non si toglie più (il billing account non si cancella). La prova è su un **cluster PostgreSQL 19
usa-e-getta** nello scratchpad: clone di `zeroerp_ruoli` (`pg_dump` da owner, restore coi suoi ruoli e le sue
impostazioni di database), fixture committata (un PDP P col cliente A; le istanze di B e C su P; due PDP X e Y con
un'istanza vuota ciascuno), ogni scenario su una copia fresca, due sessioni `psql` come `zeroerp_owner`. Cluster
fermato e cancellato a fine prova.

* **Scenario 1 — due clienti nuovi sullo stesso PDP, in transazioni sovrapposte.** T1 inserisce B e resta aperta 3
  secondi; T2 inserisce C un secondo dopo. T2 **aspetta** (`pg_stat_activity`: `Lock/advisory`) finché T1 committa, poi
  ricalcola e vede B: catena finale `A ← B ← C`, giusta. Il punto di §10.1.3 regge: la query dopo il lucchetto ha una
  fotografia nuova e vede il cliente committato dall'altra.
* **Controfattuale** — stesso scenario, `fn_ricalcola_catena_istanze_pdp` senza il lucchetto: T2 non aspetta, e la
  catena finale è `A ← B`, `A ← C`, **sbagliata** (C salta B). Il lucchetto serve, e basta.
* **Scenario 2 — due perimetri presi in ordine opposto.** T1 ricalcola X (come dopo aver annullato un cliente su X) e poi
  sposta l'istanza vuota I1 da X a Y (il trigger z60 prende X, poi Y); T2 sposta I2 da Y a X (prende Y, poi X).
  **Deadlock**: PostgreSQL lo rileva, annulla T1 con `40P01` e lascia passare T2; nessuno stato a metà. Lo stesso
  scambio fatto con due istruzioni semplici in corsa, 40 giri: **nessun** deadlock (la finestra fra i due lucchetti di
  una istruzione è stretta), ma il modello lo ammette.

**V-2 — ✅ decisa da Tid il 2026-12-01 («ordina i lucchetti, changeSet nuovo»), eseguita in §11.8.** Dove **una sola istruzione** prende due perimetri, l'ordine si può fissare: nel trigger
z60 di `istanze_utilities` (il PDP lasciato e quello nuovo), in quello del collegamento all'azienda (la chiave lasciata
e quella nuova, `-38`). Prendere prima i due lucchetti in ordine di chiave chiude la corsa fra due istruzioni; non chiude
lo scenario 2, dove il primo lucchetto viene da un'istruzione precedente della stessa transazione, e lì il `40P01` resta
la risposta (ripetibile). Proposta: ordinare i lucchetti nei due trigger, in un changeSet nuovo, e dire nella richiesta
al BE (§8) che `40P01` su queste scritture si ripete. In alternativa, lasciare com'è e dirlo solo al BE.

Non provato: la stessa corsa sulle catene delle fittizie (chiave), che ha la stessa forma; il runner come app (la prova
gira da owner, e la RLS non cambia l'ordine dei lucchetti).

### 11.8 V-2: i lucchetti in ordine (2026-12-01)

Col via di Tid («ordina i lucchetti, changeSet nuovo»).

* [x] **ChangeSet** `20_code/anagrafiche/20261129-48-update-lucchetti-catena-istanze-in-ordine`:
  * la chiave del lucchetto in una sede sola, `fn_chiave_lucchetto_catena_pdp` e `fn_chiave_lucchetto_catena_chiave`
    (IMMUTABLE, stesse stringhe di prima: stessi valori). La leggono i due ricalcoli e i trigger che prendono i
    lucchetti prima: due formule divergenti renderebbero l'ordine inutile senza rompere niente (regola del 2);
  * `fn_prendi_lucchetti_catena(bigint[])`: i lucchetti distinti, senza i NULL, in ordine crescente;
  * lo z60 di `istanze_utilities` e lo z60 del collegamento BA → azienda prendono **tutti** i lucchetti
    dell'istruzione prima di cominciare (PDP lasciato e nuovo, chiave dei clienti se l'istanza era o è fittizia; chiave
    lasciata e nuova). I lucchetti di transazione sono rientranti: i ricalcoli dentro li riprendono e passano;
  * il trigger di `clienti` (`-34`) non cambia: per contratto un'istruzione sul cliente tocca un perimetro solo (la
    copia del PDP va solo da NULL al primo PDP; un'istanza fittizia ha un cliente solo).
  Corpi e firme da `-33`, `-36`, `-38`, uguali al catalogo di dbdev e alla doc auto-generata.
* [x] **pgTAP** `anagrafiche/test-catena-istanze-v1`, casi 32-35 (plan 35): i lucchetti presi dallo spostamento di
  un'istanza e dal ricalcolo hanno la chiave della sede comune (letti da `pg_locks`); il prenditore salta NULL e
  doppioni. ⚠️ **L'ordine fra due sessioni un pgTAP non lo vede**: 32-35 presidiano la chiave comune, che è la
  condizione perché l'ordine serva.
* [x] **Prova sullo scratch** (`prova_changeset.py`): con il `-48` `test-catena-istanze-v1` 34 ok + il 16 (da owner,
  per costruzione); uguali prima e dopo e verdi `test-catena-istanze-cancellazione-v1`, `test-cliente-manuale-chiave-unica-v1`,
  `test-istanza-cliente-chain`, `test-simula-subentro`, `dbops/test-riferimenti-morti-v1`,
  `dbops/test-comment-al-presente-v1`, `dbops/test-definer-senza-public-v1`, `script/test-parallel-safe-non-solleva-v1`.
* [x] **Prova dell'ordine**, sul cluster usa-e-getta di §11.7 (rifatto, poi cancellato): due copie della fixture,
  «vecchio» (il giro com'è) e «nuovo» (col `-48`), con la stessa finestra allargata apposta nello z60 (`pg_sleep(0.5)`
  fra il passo 3 e il passo 4). Due istanze vuote si scambiano il PDP (I1 da X a Y, I2 da Y a X, 0,1 s di scarto), 10
  corse per parte, posizioni rimesse prima di ognuna: **vecchio 10 deadlock su 10, nessuno scambio completo; nuovo 0
  deadlock, 10 scambi completi.** Il collegamento BA → azienda usa lo stesso prenditore e non è stato corso.
* Resta, per costruzione, lo scenario 2 di §11.7 (il primo lucchetto preso da un'istruzione precedente della stessa
  transazione): `40P01`, ripetibile. Va al BE, §8 punto 5.
* Guide (`guide_coinvolte.py`): `generazione-cliente`, `gestione-delle-istanze-utility`, `_chiave-unica-cliente`,
  `_emittente-del-billing-account` descrivono la catena, non i lucchetti: coerenti. Le tre funzioni nuove sono
  meccanica interna, nessuna guida da scrivere.
* [x] **Tid** (2026-12-01): apply di `-47` e `-48`, pgTAP verdi (`test-catena-istanze-v1` 35/35 col runner), doc
  auto-generata rigenerata.
