# Brief DB/BE/FE — I rifiuti che parlano di un'altra azienda: censimento e allineamento

## ⏭️ Chi riparte — aggiornato al 2026-12-27

**✅ CHIUSO il 2026-12-27 e archiviato.** Non riparte nessuno: l'ultima frase (§9.3) è applicata.
Il BE/FE di §7.3, §7.4 e §8.4 è scritto, provato, rivisto con `/verifica`, visto a video e committato (§9, §9.4, §9.5).
I giri di prima sono chiusi: il DB di §4.1 (`20261226-66 … -77`) e di §8 (`20261226-85 … -88`), il BE/FE di §5.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ | il censimento: ogni rifiuto giudicato contro la regola (2026-12-26) | §3.1 … §3.4 | — |
| 2 | ✅ | D-MC-1 … D-MC-3 decise, via dato (Tid, 2026-12-26) | §3.5 | — |
| 3a | ✅ | l'allineamento, coi pgTAP e le pagine: scritto e provato (2026-12-26) | §4.1 | — |
| 3b | ✅ | `/verifica-db` in una sessione nuova (2026-12-26) | §4.1 | — |
| 3c | ✅ | l'apply, i pgTAP sul runner, la doc rigenerata, il commit (Tid, 2026-12-26) | §4.1 | — |
| 3d | ✅ | il ritiro di `anagrafiche.fn_soggetto_ha_documento_fiscale`, `20261226-77`: applicato (Tid, 2026-12-26) | §4.1 | — |
| 4a | ✅ | policy, ripieghi, frasi a video, test, pagine API; il censimento dei messaggi scritti fuori dal DB (2026-12-26) | §5.1, §5.2 | — |
| 4b | ✅ | `/verifica` in una sessione nuova (2026-12-26) | §5.3 | — |
| 4c | ✅ | il commit (2026-12-26) | §5.1 | — |
| 4d | ✅ | a video la chiusura di un legame: la finestra non si raggiunge, il rimedio della frase è impossibile. D-MC-4 decisa (Tid, 2026-12-26) | §7 | — |
| 5a | ✅ | il `SUPER_ADMIN` chiude un legame coi prezzi di tutti gli emittenti, restando sul suo: scritto e provato (2026-12-26) | §8.1 | — |
| 5 | ✅ | i due vincoli che il DB non spiegava, la soluzione di `E_CODA_CHIAVE_ALTRUI`: scritti e provati (2026-12-26) | §8.2 | — |
| 5-bis | ✅ | `/verifica-db` in una sessione nuova (2026-12-26) | §8.5 | — |
| 5-ter | ✅ | l'apply, i pgTAP sul runner, la doc rigenerata, il commit (Tid, 2026-12-26) | §8 | — |
| 5b | ✅ | la finestra dice l'emittente di ogni prezzo; via la frase col rimedio impossibile (2026-12-26) | §9.1 | — |
| 5c | ✅ | a video la finestra, da `SUPER_ADMIN` e da operatore (Tid, 2026-12-26) | §9.5 | — |
| 5d | ✅ | il rimedio di `E_CAMBIO_NATURA_TITOLI_ALTRI_EMITTENTI`: provato, funziona scegliendo l'azienda del titolo (2026-12-26) | §9.2 | — |
| 5e | ✅ | la soluzione di `E_CAMBIO_NATURA_TITOLI_ALTRI_EMITTENTI` nel catalogo dei messaggi, scritta nel CSV: la sola `soluzione`, non la nota (2026-12-27) | §9.3 | — |
| 5f | ✅ | l'apply di `messaggi_errore.csv` (Tid, 2026-12-27) | §9.3 | — |
| 6 | ✅ | policy e ripieghi dei codici nuovi; via la voce `uq_billing_instance_utility` da `clienti_service.py` (2026-12-26) | §9.1 | — |
| 6b | ✅ | `/verifica` in una sessione nuova: nessuna correzione (2026-12-26) | §9.4 | — |
| 6c | ✅ | il commit (2026-12-26) | §9 | — |
| 7 | ✅ | archiviazione, chiesta da Tid (2026-12-27); l'esito della suite intera non è registrato qui | §9.3 | — |

**Decisioni aperte di Tid:** nessuna.
**Da committare:** niente.

**Lo sviluppo che nasce da qui (Tid, 2026-12-27):** dal rifiuto l'operatore potrà inviare la richiesta all'amministratore, e
ricevere la risposta. Sta in [analisi-gestione-operativa-attivita](../../work-in-progress/analisi-gestione-operativa-attivita.md) §10 e **non tiene
aperto questo brief**.

**Brief vicini verificati:** `brief-be-fe-db-verifica-sicurezza-2026-12` (§6.14: la regola nasce lì; D-VS-13 e D-VS-14 restano
lì, il resto sta qui perché quel brief si possa chiudere); `brief-be-pratiche-perimetro-emittente-lato-python` (il perimetro
delle pratiche in lettura, non i messaggi); `brief-db-revisione-script-censimento` (la revisione dello schema `script`).

**Guide verificate (2026-12-26):** erano indietro e sono **aggiornate** `architettura-permessi-e-autorizzazioni` §6.5,
`soggetti-e-ruoli-anagrafici`, `unita-di-misura`, `distinta-dei-kit` §4.3, `gestione-delle-istanze-utility`, `emittenti-fiscali` e le
note `_cambio-di-natura`, `_identificativo-fiscale`, `_soggetto-acceso`. **Coerenti**, perché descrivono la regola e non che cosa
se ne legge: `generazione-cliente`, `_soggetto-da-verificare`, `_pdp-in-servizio`, `_emittente-del-billing-account`,
`gestione-dei-pagamenti` (il PSP con canali in uso), `gestione-listini`, `_catena-delle-istanze`.

---

## 1. La regola (Tid, 2026-12-26)

Sta in `guide/architettura-permessi-e-autorizzazioni.md` §6.5, e non si ricopia qui. In breve: se la modifica renderebbe
sbagliato un dato di un'azienda che chi agisce non vede, si rifiuta con un messaggio generico, e la fa chi vede tutte le aziende
coinvolte o il `SUPER_ADMIN`, che leggono il motivo completo. Se all'altra azienda resta solo qualcosa da completare, passa in
silenzio.

## 2. Perché un brief

La regola generalizza D-VS-14. I rifiuti che la precedono sono nati uno alla volta, in domini diversi, e toccano DB, BE e FE.

## 3. Il censimento

⚠️ Fatto il 2026-12-26: l'esito è in §3.1 … §3.5. Qui sotto, il punto di partenza.

Punto di partenza: la ricerca, il 2026-12-26, di «altra azienda», «altro emittente» e simili nel catalogo dei messaggi e nelle
funzioni `SECURITY DEFINER`. **Non è un elenco completo.**

**Da giudicare per primi** (letto il testo o la guida):

| Rifiuto | Che cosa dice oggi |
| --- | --- |
| `E_SOGGETTO_ID_FISCALE_ALTRA_AZIENDA` | che il soggetto «non è solo della tua azienda» |
| `E_SOGGETTO_RUOLI_ACCESI` | quanti e quali ruoli accesi, anche di aziende che chi agisce non vede |
| `E_BOM_CHIUSURA_PREZZI_ALTRE_AZIENDE` | quanti prezzi ci sono in listini che non può vedere |
| `E_UOM_CHIUSURA_CON_LISTINI_ATTIVI` | idem, e da quale data |
| `E_CAMBIO_NATURA_CON_DOCUMENTI` | il tipo del primo documento del soggetto, anche se è di un'azienda che chi agisce non vede (`anagrafiche.fn_soggetto_primo_documento` cerca in tutte) |

Gli altri due di `fn_check_cambio_natura_soggetto`, titoli IVA e indirizzi, sono D-VS-14, nell'altro brief.

**Come si trovano gli altri.** La parola nel messaggio non basta: un rifiuto può contare righe di altre aziende senza dirlo.
Si parte dalle funzioni che leggono sopra la sicurezza di riga (`SECURITY DEFINER`, e le trigger function che chiamano) e
sollevano un errore o rendono motivi, sui dati **comuni** alle aziende. Per ognuna: può fermare per una riga che chi agisce non
vede? Che cosa ne arriva al client, fra frase, codice, `dettaglio` e `valori`? Esito: conforme, da rendere generico, oppure da
togliere perché all'altra azienda resta solo qualcosa da completare.

**Fuori dal censimento:** i rifiuti in cui è chi agisce a nominare l'altra azienda, per esempio un listino o un lotto di
un'azienda diversa da quella del documento (`E_DOC_LISTINO_EMITTENTE_DIVERSO`, `E_MAG_LOTTO_DI_ALTRO_EMITTENTE`). Lo stesso
codice rientra se il dato indicato è fuori dal perimetro di chi agisce.

### 3.1 Come si è cercato (2026-12-26)

Sul catalogo di dbdev, in sola lettura: le funzioni `SECURITY DEFINER` che leggono una tabella con la sicurezza di riga, quelle
con SQL dinamico, le funzioni e i trigger che le chiamano; poi `UNIQUE`, `EXCLUDE` e chiavi esterne. Giudicate leggendo il corpo.
I verbi che lavorano su un documento sono esclusi: agiscono su una riga dell'azienda di chi agisce, non su un dato comune.
**Nessun caso è stato provato** con due operatori: gli esiti vengono dalla lettura.

**Che cosa arriva al client** (letto in `script.fn_log_and_raise_error` e `error_translator.py`): da un errore sollevato la frase, la
**causa**, la **soluzione**, il campo e il bersaglio; il contesto resta in `dbops.error_log`. Da una check letta prima del gesto, la
`reason_key` e i dati per comporla. Quindi causa e soluzione vanno giudicate come la frase: quella della distinta dice «chiedere a
chi gestisce i listini delle altre aziende».

### 3.2 Da cambiare

| # | Rifiuto | Che cosa rivela | Che cosa diventa |
| --- | --- | --- | --- |
| 1 | `E_SOGGETTO_ID_FISCALE_ALTRA_AZIENDA` | che il soggetto è anche di altri | generico |
| 2 | `E_SOGGETTO_ID_FISCALE_DOCUMENTO_FISCALE` ⭐ | una fattura o una ricevuta di un'altra azienda | completo se il documento è visibile, altrimenti generico |
| 3 | `E_SOGGETTO_ID_FISCALE_GERARCHIA_CONTI` ⭐ | il legame fra conti di un'altra azienda | completo se il conto è visibile, altrimenti generico |
| 4 | `E_SOGGETTO_RUOLI_ACCESI` | quanti ruoli e quali, compreso il cliente o il reseller acceso di altri | conta e nomina i soli visibili; se ne restano solo altri, generico |
| 5 | `E_CAMBIO_NATURA_CON_DOCUMENTI` | il tipo del documento di altri | il primo documento visibile, altrimenti generico in coda |
| 6 | `E_CAMBIO_NATURA_RUOLI_NON_AMMESSI` ⭐ | il ruolo cliente presso altri | come la riga 4 |
| 7 | `E_BOM_CHIUSURA_PREZZI_ALTRE_AZIENDE` | quanti prezzi in listini di altri | generico, e **dopo** il motivo sui propri prezzi: oggi viene prima |
| 8 | `E_UOM_CHIUSURA_CON_LISTINI_ATTIVI` | quanti prezzi e il primo giorno, anche di altri | numero e giorno dei soli visibili; se ne restano solo altri, generico |
| 9 | `E_ISTANZA_EMITTENTI_DIVERSI` ⭐ | il **codice** del billing account di un'altra azienda | generico se quel conto non è visibile |
| 10 | `E_ISTANZA_PDP_CON_CLIENTE`, `E_ISTANZA_FITTIZIA_PIU_UTILITY` ⭐ | che la fornitura ha già un cliente o un servizio presso altri | generico se non è visibile |
| 11 | `E_PSP_ENTI_INCASSO_ATTIVI` ⭐ | che un'altra azienda incassa con quel PSP | generico se nessun canale acceso è visibile |
| 12 | `E_SOGGETTO_VERIFICA_FUORI_AZIENDA` ⭐ | «lo verifica l'azienda che lo serve» | resta il codice: cambiano solo frase, causa e soluzione |

⭐ = non era nel punto di partenza. Nessun rifiuto va **tolto**: in tutti i casi, senza il blocco il dato dell'altra azienda
diventerebbe sbagliato.

**Una lettura, non un rifiuto.** `vendite.fn_prezzi_legame_oltre_la_fine` rende una riga con `nel_perimetro = false` per ogni prezzo
di altri, e la finestra di chiusura del legame scrive «{n} prezzi in listini che non puoi vedere». Rendere generico il solo errore
lascerebbe il numero a video: la lettura per la finestra deve dare le sole righe visibili, e la check contare le altre per conto suo.

### 3.3 Conformi, e perché

| Rifiuto | Perché |
| --- | --- |
| famiglie di documento, centri di riscossione | li modifica solo il SUPER_ADMIN, che legge il motivo completo |
| registri di numerazione | un registro ha una sola azienda, e il backend li filtra |
| `E_CLIENTE_STESSA_CHIAVE`, padre e albero dei conti, `E_BA_EMITTENTE_CON_STORIA`, dati precontrattuali | confrontano righe della stessa azienda |
| `E_BOM_CHIUSURA_CON_PREZZI` | arriva solo quando prezzi di altri non ce ne sono |
| indirizzi obbligatori, titoli IVA e indirizzi del cambio di natura | già allineati (D-VS-13, D-VS-14) |

### 3.4 L'operatore con più aziende non esiste, e un limite che resta

⚠️ **Vicolo cieco, corretto il 2026-12-26.** Qui stava scritto che un operatore assegnato a due aziende, con una sola scelta,
avrebbe letto «rivolgiti a un amministratore» per un dato suo. Era sbagliato: il modello dà a un operatore **un'azienda al
massimo** (`uq_user_emittenti_fiscali_auth_user`, `E_OPERATORE_SCOPE_MULTI_NON_AMMESSO`; guida `emittenti-fiscali`). Solo il
SUPER_ADMIN ne ha più d'una, e per lui la sede unica rende già il motivo completo. `script.fn_motivo_fuori_perimetro` non cambia.

**Un limite che resta.** Il codice generico esce solo quando c'entra un'altra azienda: chi lo sa, lo deduce. Toglierlo vorrebbe dire
usarlo anche per rifiuti che hanno un motivo proprio, cioè nascondere all'operatore cose che può correggere. Proposta: accettarlo.

### 3.5 Le decisioni di Tid (2026-12-26): confermate tutte e tre le proposte

* **D-MC-1. L'elenco di §3.2.** Proposta: tutti e dodici, più la lettura.
* **D-MC-2. L'operatore con più aziende e una sola scelta.** Confermata la proposta (a), ma il caso non esiste (§3.4): non c'è
  niente da costruire. Se un giorno un operatore potrà avere più aziende, si riapre.
* **D-MC-3. I rifiuti «è ancora usato».** `E_ATTIVO_BLOCK_*` ed `E_ARTICOLO_USATO_STRUTTURA_IMMUTABILE` guardano tutte le aziende ma
  non dicono quale, quanti o che cosa di preciso; `E_STATO_CLIENTE_FORNITURA_IN_USO` ed `E_TITOLO_IVA_AMMISSIONE_IN_USO` parlano di una
  voce di configurazione, non di un soggetto. Proposta: conformi, restano così.

**Presa dopo, sullo stesso tema:** D-MC-4, il `SUPER_ADMIN` e la chiusura di un legame (§7.1).

## 4. L'allineamento lato DB

### 4.1 Il giro del 2026-12-26: applicato

- [x] le decisioni di Tid (2026-12-26)
- [x] undici changeSet, due CSV, un pgTAP nuovo e sette adeguati, le pagine e le guide (2026-12-26)
- [x] prova col login `zeroerp_app`, su un clone dello scratch in un cluster temporaneo (2026-12-26)
- [x] `/verifica-db`, in una sessione nuova (2026-12-26): esito sotto
- [x] apply su dbdev, pgTAP verdi sul runner, doc rigenerata, commit (Tid, 2026-12-26)
- [x] il ritiro di `fn_soggetto_ha_documento_fiscale`, `20261226-77`: scritto e provato (2026-12-26)
- [x] apply del ritiro, pgTAP verdi, doc rigenerata, commit (Tid, 2026-12-26)
- [x] il BE/FE (§5, 2026-12-26)

| ChangeSet | Righe di §3.2 | Che cosa fa |
| --- | --- | --- |
| `anagrafiche/…-66`, `-67` | 5, 6 | la ricerca del primo documento passa in una funzione sotto la row security, e quella di sempre la chiama; il cambio di natura nomina il documento e il ruolo solo se visibili |
| `anagrafiche/…-68`, `-69` | 1, 2, 3 | la condizione «documento fiscale» rende anche l'azienda; i motivi su dati di altri vanno in coda, generici |
| `anagrafiche/…-70` | 4 | lo spegnimento conta e nomina i soli ruoli visibili |
| `vendite/…-71`, `script/…-72` | 7, la lettura | il lettore della finestra rende le sole righe nel perimetro; la check conta le altre per conto suo e le mette in coda |
| `catalogo/…-73` | 8 | numero e primo giorno dei soli prezzi visibili; i valori passano da quattro a tre |
| `anagrafiche/…-74` | 9, 10 | i tre guard dell'istanza |
| `anagrafiche/…-75` | 11 | il PSP |
| `script/…-76` | — | il `COMMENT` della sede unica nomina i lettori |

CSV: tre frasi con causa e soluzione (righe 7, 8, 12) e le note di tredici codici. Nessun id nuovo.

**Nessun rifiuto è stato tolto o allentato**: i casi che fermano sono gli stessi, cambia che cosa se ne legge. Nessuna firma
cambia, nessun `DROP`. Niente «Garanzie ritirate», con una sola eccezione da dire: `vendite.fn_prezzi_legame_oltre_la_fine` non
rende più righe con `nel_perimetro = false`. Lettori DB: la check (adeguata, `-72`), il guard e il verbo della distinta (leggono dopo
la check, che ha già fermato: non ne dipendono). Lettore BE/FE: la finestra, che perde il conteggio (§5).

**Prove**, come `zeroerp_app` (come proprietario i test che lo dichiarano):

* il pgTAP nuovo, `rls/test-rls-rifiuti-altra-azienda-v1`, 14 su 14 coi changeSet, 1 su 14 senza (prima della verifica); gli altri casi stanno nei test che
  avevano già la fixture, e la sua testata dice quali;
* 624 pgTAP vicini, prima e dopo: diventano verdi solo i sette del giro (sei adeguati e quello nuovo). Quattro restano rossi, con lo
  stesso esito senza i changeSet; un quinto cade solo nella corsa parallela, per un deadlock fra fixture, anche senza;
* la regressione ha trovato due rossi del giro, corretti: due motivi scritti lontano dalla loro condizione, invisibili al
  classificatore dei codici, e il conteggio di `test-rubinetto-primo-motivo-v1`, da 92 a 98;
* il rollback degli undici riporta funzioni, commenti e permessi identici.

**La verifica del 2026-12-26** ha corretto, prima dell'apply:

* nove `coalesce(script.fn_scope_ef_via(…), false)` tolti dalle `-69`, `-71`, `-74`, `-75`: la funzione non risponde mai `NULL`, e il
  suo contratto chiede di non avvolgerla;
* le pagine `manual/` di tredici oggetti attorno (tabelle, trigger e verbo della distinta) dicevano solo il codice di prima;
* il caso misto, che il §4.2 chiede, non aveva un test: ora lo provano il 17-bis di `test-chiudi-legame-con-prezzi-v1` (prezzi propri e
  di altri) e il 15 di `test-rls-rifiuti-altra-azienda-v1` (un ruolo visibile e il cliente di altri), che passa da 14 a 15 test.

Dopo le correzioni la prova è stata rifatta da proprietario sullo scratch, non più come `zeroerp_app`.

**Il ritiro (ok di Tid, 2026-12-26)**: con la `-69` la check legge `fn_soggetto_documenti_fiscali_emittenti`, e
`fn_soggetto_ha_documento_fiscale` non aveva più chiamanti nel DB. La ritira `90_end/20261226-77`: in `20_code` il `DROP` fermerebbe
la `20261214-47` su un database da zero. Escono la voce dal loop dei grant e dal provisioning, la sua pagina `manual/` (che cosa
conta come documento fiscale passa in quella della funzione nuova) e il nome nella nota di `E_SOGGETTO_ID_FISCALE_DOCUMENTO_FISCALE`.

**Non provati**: la costruzione da zero, i test Django, la finestra a video. La ricevuta dello shop
come documento fiscale non ha fixture (lo era già). Il SUPER_ADMIN con un'azienda di lavoro è provato su documenti e ruoli accesi,
non su PSP, istanza, distinta e conversioni.

### 4.2 La sede unica (2026-12-26, primo caso)

**Costruito il 2026-12-26** col primo caso (D-VS-14, `20261226-43`): `script.fn_motivo_fuori_perimetro` riceve il motivo completo e
lo rende intero al SUPER_ADMIN e ai processi, generico agli altri; il codice è `E_MODIFICA_RISERVATA_AMMINISTRATORE`, la chiave
`common.azione_reason.riservata_amministratore`. Un rifiuto da allineare le passa il suo motivo. Il motivo vero oggi non resta nel
log (terzo punto qui sotto): se serve, si decide al passo 2.

Era la proposta:

* **Un codice solo e neutro** per tutti i rifiuti di questo tipo. Il codice arriva al client: un nome come
  `…_ALTRI_EMITTENTI` dice già ciò che la frase tace.
* **Una sede sola** che decide fra motivo completo e motivo generico, dato chi agisce e le aziende coinvolte.
* Il motivo vero resta nel log dell'errore, non nella risposta.
* D-VS-14 è il primo caso: se si costruisce prima, il codice e la sede nascono lì, già pensati per gli altri.

pgTAP, per ogni rifiuto cambiato: operatore di una sola azienda (generico), operatore con tutte le aziende coinvolte (completo),
`SUPER_ADMIN` (completo), motivo misto (completo solo sulla parte visibile).

## 5. Richiesta al BE/FE

**Cambia per primo il DB.** Fino al giro BE/FE niente si rompe a video: la frase esce dal database, tranne dove la compone il
frontend (il codice generico chiede la chiave di `brief-be-fe-db-verifica-sicurezza-2026-12` §6.15).

* La policy e il ripiego del codice neutro, chiave `common.azione_reason.riservata_amministratore` (§6.15 dell'altro brief). Le
  policy si rigenerano: sono cambiate le note di tredici codici.
* Un test da adeguare: `apps/anagrafiche/tests/db/test_soggetti_id_fiscale_immutabile_db.py`, il 5
  (`test_finestra_chiusa_altra_azienda`): il motivo ora è `E_MODIFICA_RISERVATA_AMMINISTRATORE`, con la sua chiave.
* ✅ La risposta d'errore non porta al client il contesto scritto nel log: letto nel codice il 2026-12-26 (§3.1). Porta causa e
  soluzione.
* La finestra di chiusura del legame (`ChiusuraLegamePrezziDialog.vue` 25, 72-73, 130, e lo spec 106): dal DB non arrivano più
  righe con `nel_perimetro = false`. Via `nascosti` e la chiave `catalogo.chiusura_prezzi.fuori_perimetro`; il commento di
  `catalogo_bom_repository.py` 174-177.
* Le frasi già trovate in `it.json`: `catalogo.distinta.azione_reason.prezzi_altre_aziende`, i tre motivi di
  `correzione_id_fiscale_reason`, `verifica_reason.senza_conto_azienda`; e i ripieghi degli stessi codici. Quella della verifica è
  l'unica che un operatore continua a leggere: «Il soggetto non ha un conto con la tua azienda: da qui non si verifica.»
* Da giudicare nel censimento BE: `_MSG_INCASSO` di `conti_bancari_service.py` («è già il conto di incasso di un altro soggetto»), e
  che cosa esce dall'esclusione `ex_clienti_no_overlap_stesso_pdp` (punto di prelievo occupato dal cliente di un'altra azienda), che
  nessuna mappa del backend nomina.
* Il censimento dei messaggi scritti fuori dal DB, nei service e nelle frasi del frontend, che nominano altre aziende.

### 5.1 Fatto il 2026-12-26

* Le policy rigenerate: cambiano solo i commenti di tredici codici, nessuna classe. La policy, il ripiego e la chiave del codice
  neutro c'erano già.
* La finestra di chiusura del legame elenca le righe che riceve: via `nascosti`, la chiave `fuori_perimetro` e il caso nello spec.
* ⚠️ **Superato da §7.** Riscritte `prezzi_altre_aziende` (ora la legge solo il `SUPER_ADMIN` con un'azienda di lavoro: gli si dice di togliere la scelta) e
  `verifica_reason.senza_conto_azienda`, in italiano e in inglese, coi ripieghi dei due codici.
* I tre motivi di `correzione_id_fiscale_reason` **restano**: `documento_fiscale` e `gerarchia_conti` arrivano solo su dati
  visibili, `altra_azienda` solo a un processo. Le frasi sono quelle del catalogo.
* Il ripiego di `E_CODA_CHIAVE_ALTRUI` nominava un'altra azienda, e su un codice `TECNICO` è la frase che si legge: ora è neutro.
  ⚠️ La `soluzione` del catalogo esce lo stesso e nomina l'azienda: al DB, §6 punto 3.
* Il test 5 di `test_soggetti_id_fiscale_immutabile_db.py` aspetta il codice neutro.
* Le pagine `api_catalogo`, `api_soggetti`, `api_psp`, `api_conti_bancari_ruolo`.

### 5.2 Il censimento dei messaggi scritti fuori dal DB (2026-12-26)

Cercati: le frasi di service, ripieghi e `it.json` che nominano altre aziende o altri soggetti; gli indici `UNIQUE` ed `EXCLUDE`
delle tabelle con la sicurezza di riga, contro le mappe dei service. I primi tre casi sono provati sul DB vero con due operatori di
aziende diverse, in transazione annullata.

| Caso | Che cosa legge l'operatore | Esito |
| --- | --- | --- |
| `uq_billing_instance_utility`: un cliente nuovo su un'istanza che ha già il conto di quella utility presso un'altra azienda | «L'istanza ha già il billing account di questa utility: indicarlo» | ⚠️ **rivela** il conto di altri, e chiede un gesto impossibile. Con un'altra utility la stessa chiamata risponde già col codice neutro. Al DB, §6 |
| `ex_clienti_no_overlap_stesso_pdp`: punto di prelievo occupato dal cliente di un'altra azienda | `E_DATABASE`, 500, frase tecnica | non rivela niente, ma un caso ammesso dal modello è un guasto anonimo, anche quando il cliente è proprio. Al DB, §6 |
| `ex_src_bancari_conto_incasso_un_solo_soggetto`, legame del ruolo | «di un altro soggetto» | non dice di chi (come D-MC-3), ma era falsa fra due ruoli dello stesso soggetto: riscritta |
| `ex_scb_conto_incasso_un_solo_soggetto`, legame del soggetto | «di un altro soggetto» | conforme: la tabella è comune e senza sicurezza di riga |
| codici unici su tutte le aziende (listini, offerte, contratti, reseller) | «esiste già un codice così» | conforme, come D-MC-3: né di chi, né quanti; si sceglie un altro codice |
| domande d'iscrizione, titoli IVA di altri emittenti | nominano un'altra azienda | conforme: li legge solo chi vede la riga, o il `SUPER_ADMIN` |

### 5.3 La verifica del 2026-12-26

Nessun difetto di comportamento. Il test 12 di `test_conti_bancari_forma_e_legami_db.py` diventa rosso con la frase di prima.

* **Completate le pagine API** che non nominavano il codice neutro, e nemmeno quello di partenza: `api_clienti` (la nascita di un
  cliente su un'istanza che c'è già) e `api_catalogo` (la chiusura di una mappatura o di una conversione).
  `E_SOGGETTO_RUOLI_ACCESI` ed `E_ISTANZA_PDP_CON_CLIENTE` non stanno in nessuna pagina: oggi nessuna rotta spegne un soggetto o
  cambia il punto di prelievo di un'istanza.
* **Al DB** la `soluzione` di `E_CODA_CHIAVE_ALTRUI` (§6 punto 3).
* **Guide**: coerenti `architettura-permessi-e-autorizzazioni` §6.5, `distinta-dei-kit` §4.3, `gestione-conti-bancari` (che dice già
  «due ruoli diversi, anche dello stesso soggetto»), `gestione-dei-pagamenti`, `soggetti-e-ruoli-anagrafici`.

## 6. Richiesta al DB: due vincoli che il DB non spiega, e una frase

⚠️ Fatta il 2026-12-26: l'esito è in §8.2.

Oggi parla il vincolo, e la frase la compone il backend o nessuno. Il backend non può comporla bene: non vede la riga che lo ferma, e
chi legge il motivo completo lo decide `script.fn_motivo_fuori_perimetro`. Serve un guard davanti al vincolo, che resta come rete per le
scritture concorrenti (la forma di `trgfn_conti_legami_guard_predefinito`).

1. **Il conto già presente sull'istanza** (`uq_billing_instance_utility`). Se il conto è visibile: un codice suo, 409, che dice di
   indicare quel conto. Altrimenti il motivo passa dalla sede unica.
2. **Il punto di prelievo occupato** (`ex_clienti_no_overlap_stesso_pdp`). Se il cliente che lo occupa è visibile: un codice suo, 409,
   col campo. Altrimenti la sede unica. ⚠️ `anagrafiche.fn_check_pdp_occupato` dice già a tutti sì o no: il DB verifichi se
   è coerente con la riga 10 di §3.2, che tratta come riservato lo stesso fatto.

3. **La soluzione di `E_CODA_CHIAVE_ALTRUI`** (non bloccante). Il codice è `TECNICO`: al client il messaggio lo dà il ripiego e la
   causa non esce, ma la `soluzione` sì, ed è «Includere l'azienda nella chiave del lavoro.» (provato nel traduttore il 2026-12-26).
   È un'istruzione per chi sviluppa, e lascia capire che c'entra un'altra azienda. Serve una soluzione per chi legge, per esempio
   «Segnalare l'errore al supporto.»; l'istruzione tecnica sta già nella nota del codice.

**Cambia per primo il DB.** Coi guard il codice arriva da sé. Poi il BE rigenera le policy, scrive i ripieghi, toglie la voce
`uq_billing_instance_utility` da `clienti_service.py` e adegua il suo test in `test_clienti_service.py` e la riga di `api_clienti.md`.

## 7. Il `SUPER_ADMIN` chiude un legame coi prezzi di tutti gli emittenti

**Il difetto (classe B, trovato a video da Tid il 2026-12-26).** Con un emittente scelto, un legame che ha prezzi bundle anche nel
listino di un altro si ferma con `E_BOM_CHIUSURA_PREZZI_ALTRE_AZIENDE`, che dice di togliere la scelta. Ma senza scelta la lista
degli articoli e la distinta non si aprono: `catalogo.articoli` e `catalogo.articolo_componenti` hanno il cancello di perimetro
(`perimetro_emittente = t`, `multi_emittente = f`), ed è voluto. Dall'interfaccia quel legame non lo chiude nessuno.

Il verbo invece lo farebbe: chiamato da `SUPER_ADMIN` senza scelta, in transazione annullata, chiede la conferma e poi chiude il legame
e i suoi prezzi (2026-12-26, `ART 100` in `ART-COMP-001`, 13 prezzi in 5 versioni).

### 7.1 D-MC-4 (Tid, 2026-12-26)

Il `SUPER_ADMIN` chiude il legame **restando sul suo emittente**: la finestra gli elenca i prezzi di tutti gli emittenti, ognuno col
suo, e lui conferma. Il cancello delle liste resta com'è. Per l'operatore non cambia niente: legge
`E_MODIFICA_RISERVATA_AMMINISTRATORE`, e le righe degli altri non gli arrivano.

È un'eccezione alla regola «con un'azienda scelta si lavora solo su quella» (guida permessi §7.1, ramo 2). Vale **solo per questo
verbo**: il perimetro (`script.fn_get_emittenti_scope_pk_ids`) non si tocca.

Scartate: aprire articoli e distinta con «Tutti gli emittenti» (riapre ciò che era stato chiuso apposta); cambiare solo la frase (il
legame resterebbe senza un modo per chiuderlo).

### 7.2 Richiesta al DB

⚠️ Fatta il 2026-12-26: l'esito è in §8.1.

1. **La lettura** (`vendite.fn_prezzi_legame_oltre_la_fine`): al `SUPER_ADMIN` rende le righe di tutti i listini, qualunque sia la
   scelta. In più l'emittente di ogni listino, da mostrare: id e ragione sociale, dalla sede che il DB usa già per il nome. Il codice del listino
   non basta a distinguerli. `nel_perimetro`, oggi sempre vero, torni a dire se la riga è dell'emittente scelto, oppure si ritiri: lo
   decide il DB.
2. **Il conteggio** (`vendite.fn_prezzi_legame_fuori_perimetro_conta`): zero per il `SUPER_ADMIN`. Lettura e conteggio restano
   complementari, quindi la condizione «vede tutti i listini» va scritta in un posto solo.
3. **La check e il verbo** seguono da sé. Da provare coi pgTAP, con un `SUPER_ADMIN` che ha scelto un emittente:
   * `E_BOM_CHIUSURA_CON_PREZZI` conta i prezzi di tutti gli emittenti, e la conferma con quel numero li chiude;
   * i prezzi di una bozza altrui che cominciano dopo la fine si tolgono;
   * un prezzo altrui con esito `BLOCCA` dà `E_BOM_CHIUSURA_PRIMA_DEI_PREZZI` con la prima fine ammessa;
   * nessun trigger o policy delle righe di listino ferma la scrittura sull'altro emittente;
   * l'operatore legge ancora il codice generico, e non riceve righe altrui.
4. **`E_BOM_CHIUSURA_PREZZI_ALTRE_AZIENDE`**: dopo il punto 2 resta ai soli processi. Il DB dica se si ritira o se resta; se resta, la
   soluzione non dica di togliere la scelta.
5. **Le guide**: `architettura-permessi-e-autorizzazioni` §6.5 («Chi la fa») e §7.1, `distinta-dei-kit` §4.3. Dicono l'eccezione e perché c'è.

### 7.3 Poi il BE/FE

* `ChiusuraLegamePrezziDialog`: l'emittente su ogni riga, e nello spec il caso con due emittenti.
* Via `prezzi_altre_aziende` (it, en) e il ripiego del codice, se il DB lo ritira; altrimenti la frase nuova. Policy rigenerate.
* `api_catalogo.md` §4.5.1 e §4.5.2, e il commento di `fn_get_chiusura_componente` nel repository.
* A video (Tid): con un emittente scelto, `ART 100` in `ART-COMP-001`. La finestra si apre ed elenca anche i prezzi degli altri emittenti.

### 7.4 Lo stesso consiglio altrove

`E_CAMBIO_NATURA_TITOLI_ALTRI_EMITTENTI` dice anch'esso di togliere la scelta, e anche `anagrafiche.soggetti` ha il cancello. Qui
forse basta un rimedio diverso: scegliere l'emittente che ha il titolo, chiuderlo, tornare indietro. **Non provato**: il BE/FE lo prova, e
se funziona scrive qui la frase da chiedere al DB (e corregge `titoli_iva_altri_emittenti`); se non funziona, è un caso da portare a Tid.

## 8. Il secondo giro DB (2026-12-26): applicato

- [x] quattro changeSet, due CSV, quattro pgTAP adeguati, le pagine e le guide (2026-12-26)
- [x] prova come `zeroerp_app` su un clone dello scratch in un cluster temporaneo (2026-12-26)
- [x] `/verifica-db`, in una sessione nuova (2026-12-26): esito in §8.5
- [x] apply su dbdev, pgTAP verdi sul runner, doc rigenerata, commit (Tid, 2026-12-26)
- [x] il BE/FE (§8.4, 2026-12-26; §9)

| ChangeSet | Che cosa fa |
| --- | --- |
| `vendite/…-85` | la lettura dei prezzi del legame: al `SUPER_ADMIN` tutti i listini, con l'azienda di ognuno; il conteggio per differenza |
| `anagrafiche/…-86` | il guard del conto già presente sull'istanza, `E_ISTANZA_CONTO_GIA_PRESENTE` |
| `anagrafiche/…-87` | il guard del punto di prelievo occupato, `E_PDP_OCCUPATO` |
| `script/…-88` | i `COMMENT` della check, del verbo e del guard della distinta, e della sede unica |

CSV: due codici nuovi (messaggi 1779 e 1780), la causa e la soluzione di `E_BOM_CHIUSURA_PREZZI_ALTRE_AZIENDE`, la soluzione di
`E_CODA_CHIAVE_ALTRUI`.

### 8.1 La distinta (§7.2)

* **La condizione sta in un posto solo**, la lettura: il conteggio è «tutti i prezzi meno quelli letti». Check, guard e verbo non
  cambiano, perché leggono da lì.
* **`nel_perimetro` torna a dire il vero** e non si ritira (`linee-guida-sql` §5f: una `RETURNS TABLE` non perde colonne): è falso
  sulle righe che il `SUPER_ADMIN` legge oltre la sua azienda. Le colonne nuove sono in coda: `emittente_soggetto_ruolo_id` e
  `emittente_ragione_sociale`. Le righe della sua azienda escono per prime.
* **`E_BOM_CHIUSURA_PREZZI_ALTRE_AZIENDE` resta**, per una sessione senza veste. La soluzione non parla più della scelta
  dell'azienda.
* Nessun trigger e nessuna policy ferma la scrittura sui prezzi dell'altra azienda: provato, chiusura e cancellazione in bozza.

### 8.2 I due vincoli e la frase (§6)

* **Il conto già presente**: campo `istanza_utility_id`; la frase porta il codice dell'istanza e quello del conto da indicare. Parla
  **dopo** il controllo del soggetto: su un'istanza di un altro soggetto quel conto non è da indicare.
* **Il punto occupato**: scatta quando il cliente nasce, cambia punto o cambia periodo. Il campo è `istanza_utility_id`; se cambia solo
  il periodo, `data_attivazione` o `data_chiusura`. La frase porta il punto e il conto del cliente. ⚠️ Anche un secondo cliente sullo
  stesso conto, se i periodi si toccano (corretto dalla verifica, §8.5): `uq_clienti_billing_account` resta dove non c'è un punto.
* **`anagrafiche.fn_check_pdp_occupato` è coerente** con la riga 10 di §3.2: nel database non la chiama nessuno e il backend la nomina
  solo in un commento. Il suo `COMMENT` ora dice che anche il solo sì è riservato.
* **I due vincoli restano**, per due scritture contemporanee: in quel caso esce ancora l'errore del vincolo.
* **`E_CODA_CHIAVE_ALTRUI`**: «Segnalare l'errore al supporto.»

### 8.3 Le prove

* I tre pgTAP adeguati, come `zeroerp_app`: `catalogo/test-chiudi-legame-con-prezzi-v1` 33 su 33 (11 casi nuovi),
  `anagrafiche/test-cliente-chiusura-inclusiva-e-nascita-v1` 16 su 16, `rls/test-rls-rifiuti-altra-azienda-v1` 26 su 26. Senza i
  changeSet i casi nuovi sono rossi. Da proprietario restano rossi il caso 10 del primo e i casi 2 e 3 del terzo, per costruzione.
* 971 pgTAP vicini, prima e dopo, come applicazione; i 166 con un rosso o un'interruzione rilanciati anche da proprietario. L'unica
  differenza oltre ai tre qui sopra è il conteggio di `script/test-rubinetto-primo-motivo-v1`, portato da 98 a 100. Otto file
  restano rossi in tutti e due i ruoli, uguali senza i changeSet.
* Il ritorno dei quattro changeSet riporta com'erano le funzioni toccate, coi commenti e i permessi.
* I due CSV: riscritti per intero sul clone, cambiano solo i codici di questo giro.

**Non provati**: la costruzione da zero, il caricamento dei CSV con Liquibase, i test Django, la finestra a video, due scritture
contemporanee sullo stesso conto o sullo stesso punto (in pgTAP non si può: si asserisce che i vincoli restano).

**Guide**: aggiornate `architettura-permessi-e-autorizzazioni` §6.5 e §7.1 (l'eccezione e il perché), `distinta-dei-kit` §4.3,
`generazione-cliente`, `gestione-delle-istanze-utility` e la nota `_pdp-in-servizio`. Coerenti `_cambio-di-natura`, `_identificativo-fiscale`, `emittenti-fiscali`, `soggetti-e-ruoli-anagrafici`,
`catasto-delle-istanze`, `uso-di-obsoleto`, `_emittente-del-billing-account`, `_chiave-unica-cliente`: non parlano di questi rifiuti.

### 8.4 Al BE/FE, dopo l'apply

Oltre a §7.3 e §7.4:

* **La finestra** legge `emittente_ragione_sociale` di ogni riga. Il repository fa `SELECT *`: le colonne arrivano da sé.
* **`prezzi_altre_aziende`** (it, en) non la legge più nessun utente: arriva solo a una sessione senza veste. Via la chiave, o la frase
  del catalogo; il ripiego del codice segue la soluzione nuova.
* **I codici nuovi**, 409: policy rigenerate, ripieghi, e il campo che si accende nel form del cliente (`istanza_utility_id`,
  `data_attivazione`, `data_chiusura`).
* **`clienti_service.py`**: via la voce `uq_billing_instance_utility`, col suo test in `test_clienti_service.py` e la riga di
  `api_clienti.md`. **Fino ad allora niente si rompe**: il guard parla prima del vincolo, e la voce non scatta.
* **I lettori di `ex_clienti_no_overlap_stesso_pdp` e di `uq_billing_instance_utility`** che contano sull'errore del vincolo (dal guard
  arriva `P0001` col codice, non più `23P01` o `23505`), cercati per nome dalla sessione DB il 2026-12-26: del primo nessuno, solo un commento
  di `pratiche_repository.py`; del secondo la voce di `clienti_service.py` e il suo test, qui sopra. Da confermare all'arrivo.
* **`uq_clienti_billing_account`** in `clienti_service.py` resta: scatta ancora dove non c'è un punto di prelievo. Con un punto e i
  periodi che si toccano ora arriva `E_PDP_OCCUPATO`; prima arrivava il vincolo di esclusione, cioè `E_DATABASE`.

### 8.5 La verifica del 2026-12-26

Corretto prima dell'apply:

* **Il secondo cliente sullo stesso conto** (classe B, `-87`). Il guard lo lasciava passare perché ne parlasse
  `uq_clienti_billing_account`. Con un punto di prelievo e i periodi che si toccano parla invece il vincolo di esclusione, che nasce
  prima dell'unico in ogni database e che il backend non traduce. Ora il guard esclude la sola riga che si scrive, per id (il terzo parametro
  è `p_cliente_id`), e risponde `E_PDP_OCCUPATO`.
* **Due rami senza un test**: il caso misto del punto occupato, da un'altra azienda e dalla propria (27 e 28 di
  `test-rls-rifiuti-altra-azienda-v1`), e il campo `data_chiusura` (17 di `test-cliente-chiusura-inclusiva-e-nascita-v1`; il 18 è lo
  stesso conto). Disfacendo la regola del caso misto o quella del campo, i loro test cadono.
* **I `COMMENT`** di `catalogo.fn_chiudi_legame_distinta` e di `catalogo.trgfn_articoli_componenti_guard_chiusura` davano i motivi
  nell'ordine di prima: nella `-88`.
* **Le pagine** `fn_motivo_fuori_perimetro`, `fn_crea_cliente`, `istanze_utilities` e `fn_chiudi_legame_distinta`.

Prove rifatte sullo scratch da proprietario, coi due messaggi nuovi simulati: i quattro pgTAP toccati e sei vicini. I rossi sono quelli
per costruzione (10; 2 e 3; il 16 di `test-catena-istanze-v1`). Andata e ritorno dei quattro changeSet: identico. I numeri di §8.3 sono
di prima di queste correzioni; dopo l'apply i pgTAP sono verdi sul runner (Tid, 2026-12-26).

## 9. Il terzo giro BE/FE (2026-12-26): scritto e provato, da committare

- [x] §8.4, §7.3 e §7.4: codice, test, pagine API (2026-12-26)
- [x] `/verifica`, in una sessione nuova (2026-12-26, §9.4)
- [x] il commit (2026-12-26)
- [x] a video la finestra (Tid, 2026-12-26; §9.5)

### 9.1 Che cosa è cambiato

* **Le policy rigenerate**: entrano `E_ISTANZA_CONTO_GIA_PRESENTE` ed `E_PDP_OCCUPATO`, tutti e due `CONFLITTO_STATO` (409).
  Nessuna classe cambia. I due ripieghi sono scritti; quello di `E_BOM_CHIUSURA_PREZZI_ALTRE_AZIENDE` segue la frase nuova del
  catalogo («da qui il legame non si chiude»).
* **La finestra di chiusura del legame** scrive l'azienda del listino in testa a ogni riga (`emittente_ragione_sociale`), per
  tutti: il codice del listino non basta a distinguere due aziende. Il numero dichiarato conta tutte le righe, come il verbo.
  Nello spec il caso 5, con due aziende e lo stesso codice di listino.
* **`prezzi_altre_aziende` resta**, con la frase del catalogo (it, en). Non si può togliere: la check la emette ancora come
  `reason_key` per una sessione senza veste, e `scripts/check_i18n_keys.py` vuole una frase per ogni chiave emessa dal DB.
* **`clienti_service.py`**: via la voce `uq_billing_instance_utility`, col suo test in `test_clienti_service.py`. Al suo posto un
  test sul DB vero, il 2 di `tests/db/test_istanza_fittizia_una_utility_db.py`: la nascita di un cliente su un'istanza che ha già
  il conto di quella utility dà `E_ISTANZA_CONTO_GIA_PRESENTE`, 409, campo `istanza_utility_id`, coi due codici nella frase. Il
  guard solleva `P0001` e passa intatto dai due traduttori del percorso.
* **I lettori dei due vincoli, confermati all'arrivo**: di `ex_clienti_no_overlap_stesso_pdp` nessuno conta sull'errore (un
  commento in `pratiche_repository.py`); di `uq_billing_instance_utility` la sola voce tolta. Gli altri che lo nominano
  (`billing_account_repository.py`, `_cliente_coppia_documento.py`) contano sulla struttura, che resta.
* **Il campo che si accende nel form del cliente**: niente da fare. `ClienteDrawer` non ha un campo per l'istanza né per le due
  date: in creazione l'istanza nasce col cliente, in modifica le date sono in sola lettura. I due codici arrivano come messaggio.
  Il primo lo può ricevere chi chiama l'API con `istanza_utility_id` (il ramo «da pratiche»). Quali gesti del backend muovono le
  date di un cliente su un punto di prelievo non è stato censito in questo giro.
* **Le pagine**: `api_catalogo` §4.5.1 e §4.5.2, `api_clienti` (i due codici nuovi al posto di `E_ANAG_DUPLICATO` del vincolo),
  `api_soggetti` (il rimedio di §9.2); i commenti del repository e del service della distinta.

File: `error_policies_generated.py`, `error_messages_fallback.py`, `clienti_service.py`, `catalogo_bom_repository.py`,
`catalogo_service.py`, tre moduli di test Python, `ChiusuraLegamePrezziDialog.vue` e lo spec, `it.json`, `en.json`, le tre pagine API.

**Prove**: i tre moduli Python toccati con `ZEROERP_TEST_DB_E2E=1` (60 test verdi, nessuno saltato), `test_error_policies_classi`
(17), lo spec della finestra (5), `genera_error_policies --check`, `check_i18n_keys.py`, ruff ed eslint sui file toccati.
**Non provati**: la finestra a video; `E_PDP_OCCUPATO` lungo un percorso del backend (lo provano i pgTAP di §8.3; il backend non
ha una fixture con un punto di prelievo occupato).

**Guide**: coerenti `architettura-permessi-e-autorizzazioni` §6.5 e §7.1 e `distinta-dei-kit` §4.3 (dicono già «ognuno col suo
nome accanto»), `generazione-cliente`, `gestione-delle-istanze-utility`, `_cambio-di-natura` (motivo 11: lo toglie chi vede il titolo).

### 9.2 Il rimedio di `E_CAMBIO_NATURA_TITOLI_ALTRI_EMITTENTI` (§7.4): funziona

Provato il 2026-12-26 come `zeroerp_app`, in transazione annullata, con la fixture di `rls/test-rls-cambio-natura-altra-azienda-v1`
(due aziende, il cliente di B con una dichiarazione d'intento presentata a B, la natura che vieta i titoli), 9 controlli su 9:

1. `SUPER_ADMIN` con A scelta: il motivo è `E_CAMBIO_NATURA_TITOLI_ALTRI_EMITTENTI`, e il titolo non si vede;
2. sceglie B: il soggetto e il titolo si vedono, e il titolo si chiude;
3. torna su A: nessun motivo, e il cambio di natura passa.

Senza scelta il titolo a livello di riga si legge, ma la lista dei soggetti non si apre (il cancello): il consiglio di oggi resta
impossibile dall'interfaccia. Lo script di prova non è nel repo: i passi sono questi tre, sulla fixture nominata.

Corretti qui: `titoli_iva_altri_emittenti` (it, en), che è la frase che il `SUPER_ADMIN` legge nella tendina delle nature, e la
riga di `api_soggetti`. Il ripiego del codice non dà un rimedio, e resta.

### 9.3 Richiesta al DB: la soluzione del codice

**Scritta e applicata il 2026-12-27** (Tid), con la frase provata qui sotto. La pagina `manual/fn_check_cambio_natura_soggetto` non
nomina il rimedio e resta com'è; il collaudo dei titoli IVA, §7-bis, non avverte più della frase vecchia. La richiesta era:

In `messaggi_errore.csv` la `soluzione` di `E_CAMBIO_NATURA_TITOLI_ALTRI_EMITTENTI` dice ancora «Togliere la scelta dell'azienda
di lavoro per vedere i titoli, chiuderli, poi cambiare il tipo soggetto.», ed esce al client quando il guard solleva. La frase
provata: «Scegliere l'azienda di lavoro a cui i titoli sono stati presentati, chiuderli, poi tornare all'azienda di prima e
cambiare il tipo soggetto.» Da adeguare con lei la pagina `manual/fn_check_cambio_natura_soggetto`, se nomina il rimedio.

⚠️ **Si cambia la sola `soluzione`, non la nota del codice** in `codici_errore.csv`. Le policy generate del backend
(`error_policies_generated.py`) ricopiano classe e nota: una nota diversa le fa divergere dal catalogo, la CI lo segnala e
serve un rigenero dal lato BE. La nota di oggi non nomina il rimedio (letta il 2026-12-26): non c'è motivo di toccarla.

**Dopo la frase il lavoro non torna al BE/FE, e archivia la sessione DB.** La `soluzione` vive solo in `messaggi_errore.csv`:
le policy non la leggono, il ripiego del codice non dà un rimedio, la frase a video è già quella nuova, e nessun test del
backend, del frontend o pgTAP confronta quel testo (cercato il 2026-12-26). Se la nota dovesse cambiare lo stesso, il rigenero
delle policy diventa una richiesta al BE/FE e l'archiviazione aspetta quello.

### 9.4 `/verifica` (2026-12-26): nessuna correzione al codice

Riletto il diff di §9.1 coi suoi vicini: il lettore `vendite.fn_prezzi_legame_oltre_la_fine` (colonne, ordine, l'azienda sempre
presente per il JOIN), la check che emette `prezzi_altre_aziende`, la mappa dei vincoli di `crea_cliente`, i consumatori della
finestra, i lettori dei due vincoli e del rimedio vecchio («togliere la scelta»: non resta in nessuna pagina, guida o frase).
Rilanciate le prove di §9.1: stessi esiti (60 + 17 test Python, 5 dello spec, policy allineate, i18n, ruff, eslint).

**Guide verificate**, oltre a quelle di §9.1: `soggetti-e-ruoli-anagrafici`, `gestione-degli-indirizzi`, `_pdp-in-servizio`,
`_titolo-iva-per-natura`, `_dati-societari`, `_indirizzi-obbligatori`, `_tipo-indirizzo-ammesso`: coerenti, nessuna nomina il
rimedio di `E_CAMBIO_NATURA_TITOLI_ALTRI_EMITTENTI`.

Restano non provati gli stessi due punti di §9.1, più uno: il backend non ha un test sul DB vero col `SUPER_ADMIN` e i prezzi di
due aziende (righe e numero dichiarato uguali a quelli del verbo); lo coprono i pgTAP di §8 e, per la finestra, il caso 5 dello spec.

### 9.5 A video (Tid, 2026-12-26)

* **La finestra col `SUPER_ADMIN`** e un'azienda di lavoro scelta: fatta.
* **L'operatore** sullo stesso gesto: fatta.
* **La frase del cambio di natura** (§9.2): non vista a video. Non blocca l'archiviazione: la regola è provata sul database.
  Il copione è il §7-bis di [collaudo-in-app-titoli-iva-restituzione-plafond.md](../../work-in-progress/collaudo-in-app-titoli-iva-restituzione-plafond.md),
  e si esegue con quel collaudo.

**Per archiviare** non manca niente: la frase di §9.3 è applicata (Tid, 2026-12-27).
