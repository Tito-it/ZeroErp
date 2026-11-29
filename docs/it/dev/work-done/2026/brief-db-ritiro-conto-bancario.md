# Brief DB — Il conto bancario chiuso si ritira

## ✅ Chiuso il 2026-11-29

**Nessuno riparte.** Lato DB nella PR #289 (`20261128-07 … -10`, pgTAP `test-conto-bancario-ritirato-v1`), giro BE/FE
(R-BE-1 … R-BE-6) rivisto (`/verifica`) e committato su `dev/backend-tid` il 2026-11-29. Il censimento BE non rimanda
niente al DB (§6). Nasce da D-BV-0 **A** di
[brief-db-block-attivo-e-validita](brief-db-block-attivo-e-validita.md) (Tid, 2026-11-28): un conto
che un legame, anche chiuso, nomina non si spegne, ed è il modello; quello che mancava era il ritiro.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | ~~Le decisioni D-RC-1 … D-RC-4~~ ✅ 2026-11-29 | §3 | — |
| 2 | sessione DB | ~~L'analisi sul catalogo~~ ✅ 2026-11-29 | §2, §4 | — |
| 3 | sessione DB | ~~Il giro: pgTAP, changeSet, prova sullo scratch, guide~~ ✅ 2026-11-29 | §4 | — |
| 4 | Tid | ~~Apply di `20261128-07 … -10`, pgTAP, doc auto-generata~~ ✅ 2026-11-29; resta il commit | — | — |
| 5 | team BE/FE | ~~R-BE-1 … R-BE-6, revisione e commit~~ ✅ 2026-11-29 | §6 | — |
| 6 | sessione DB | ~~Archiviazione in `work-done/`, con l'esito del censimento BE (§6: nessuna richiesta torna al DB)~~ ✅ 2026-11-29 | — | — |

**Decisioni aperte di Tid:** nessuna obbligatoria. Facoltativa: un codice proprio del conto ritirato che nomini
l'IBAN, al posto di `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA` (§4, «Le scelte del giro»).
**Da committare:** l'archiviazione di questo brief.

> **Brief vicini verificati:** [brief-db-revisione-anagrafiche](../../work-in-progress/brief-db-revisione-anagrafiche.md) (T8a, i conti
> bancari, chiuso il 2026-11-27: non tratta il ritiro, e la revisione ha già in coda T12, T3, T10, T11; Tid ha scelto
> un brief a parte, 2026-11-28); [brief-incassi-riconciliazione-rate-promemoria](../../work-in-progress/brief-incassi-riconciliazione-rate-promemoria.md)
> (legge i conti per gli incassi, non ne tocca il ciclo di vita; il ritiro che nomina è di `STORNATA`, un altro
> catalogo).
> **Guide verificate** (`scripts/guide_coinvolte.py` sugli oggetti, 2026-11-28, e sul diff del giro, 2026-11-29):
> [gestione-conti-bancari](../../../guide/gestione-conti-bancari.md) **indietro**, riscritta nel giro;
> [uso di obsoleto](../../../guide/uso-di-obsoleto.md) **coerente** (è la ricetta), §«Dove è applicato» aggiornato;
> [gestione-dei-pagamenti](../../../guide/gestione-dei-pagamenti.md) **indietro** (non diceva del canale sul conto
> ritirato), aggiornata; [soggetti-e-ruoli-anagrafici](../../../guide/soggetti-e-ruoli-anagrafici.md) **coerente** (per i
> conti rimanda alla guida dedicata); [gestione-degli-indirizzi](../../../guide/gestione-degli-indirizzi.md) **coerente**
> (nomina il guard generico per le vie soppresse, non cambia). Le altre del diff (commesse, processi pgAgent, messaggi
> d'errore, tracciamento, automazione, parametri, fatturazione, generazione cliente, contatti) hanno in comune solo
> funzioni trasversali (`fn_log_and_raise_error`, `fn_data_operativa`, `fn_bersaglio_di_riga`, `soggetti_ruoli`):
> **coerenti**, lo sviluppo non le tocca.

## 1. Il caso

Un conto che la banca ha chiuso è ancora nominato dai legami storici, dai pagamenti, dai mandati. Per il modello di
`attivo` non si spegne: spento vuol dire «non esiste più», e la storia lo nomina (guida «uso di obsoleto»). Ma
`anagrafiche.conti_bancari` non ha un ritiro (colonne lette sul catalogo il 2026-11-28: nessuna `obsoleto_dal`,
nessuna data di chiusura). Il risultato: il conto chiuso resta acceso e proponibile per un legame nuovo, e l'unico
gesto che l'operatore trova, lo spegnimento, è respinto (`E_ATTIVO_BLOCK_CHILDREN_EXIST`).

Il ritiro c'è già, generico, su dodici cataloghi: la colonna `obsoleto_dal`, il lookup che la rileva da solo
(`dbops.fn_get_lookup_codici`, `includi_obsoleti`), il guard sulle figlie
(`dbops.trgfn_child_requires_non_obsolete_parent`, `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA`). Con la colonna sul padre il
BLOCK dell'automazione ATTIVO risponde già `E_ATTIVO_BLOCK_SI_RITIRA`, col campo sulla data.

## 2. Da analizzare prima di proporre

**Letto sul catalogo dello scratch (2026-11-29, struttura):**

* `conti_bancari` ha **due sole figlie dirette**: `soggetti_conti_bancari` e `soggetti_ruoli_conti_bancari`, ognuna
  con un BLOCK dell'automazione ATTIVO (`trgfn_prevent_deactivate_if_children`). Tutte e due hanno già il loro periodo
  (`valido_dal`, `valido_al`) e i flag `predefinito`, `bloccato`, `verificato`;
* i **mandati SEPA** (`pagamenti.sepa_mandati.soggetto_ruolo_conto_id`) e i **canali d'incasso**
  (`pagamenti.enti_incasso.soggetto_ruolo_conto_bancario_id`) non puntano al conto, ma al **legame col ruolo**. Un
  conto ritirato che non prende legami nuovi non prende nemmeno mandati o canali su un legame nuovo. Resta aperto il
  caso del mandato o del canale nuovo **su un legame già esistente** (D-RC-2);
* il conto non ha oggi né `obsoleto_dal` né una data di chiusura (confermato).

**Ancora da analizzare (passo 2):**

* le figlie di `conti_bancari`: ✅ lette, vedi sopra;
* i lettori che **scelgono** un conto (`script.fn_get_conto_bancario_predefinito`, `vw_conti_bancari_per_ruolo`, il
  picker): un conto ritirato non si propone, e un predefinito ritirato non deve essere la risposta;
* un conto è un'**entità** (IBAN unico nel sistema), non una voce di catalogo: la ricetta vale, ma il lookup generico
  forse non è la sua porta;
* la riapertura: un conto ritirato per errore si riporta in uso togliendo la data, come gli altri cataloghi.

## 3. Le decisioni — prese da Tid il 2026-11-29

* **D-RC-1 — A**: la forma è `obsoleto_dal` sul conto, come i cataloghi. Non nasce una data di chiusura propria del
  conto: il significato è lo stesso, e la ricetta esistente (guard sulle figlie, BLOCK che risponde
  `E_ATTIVO_BLOCK_SI_RITIRA`) la riconosce già;
* **D-RC-2 — sì**: il ritiro ferma ogni **uso nuovo** del conto: un legame nuovo (col soggetto o col ruolo) e anche un
  mandato SEPA o un canale d'incasso nuovi su un legame già esistente del conto ritirato. La storia passa;
* **D-RC-3 — A**: i legami in corso restano come sono. Il ritiro non riscrive la storia e il guard scatta solo sulle
  righe nuove. Conseguenza da costruire nello stesso giro: chi **sceglie** un conto
  (`script.fn_get_conto_bancario_predefinito`, `vw_conti_bancari_per_ruolo`, il picker) non propone mai un conto
  ritirato, anche quando il legame in corso è `predefinito`;
* **D-RC-4 — stesso permesso**: il ritiro (scrivere o togliere `obsoleto_dal`) passa dal verbo e dal permesso con cui
  oggi si modifica il conto, senza un permesso dedicato. La riapertura è lo stesso gesto: si toglie la data.
  Letto sul catalogo (2026-11-29): il conto **non ha un verbo**, l'app lo scrive direttamente
  (`zeroerp_app`: `INSERT`, `UPDATE`, `DELETE` su `conti_bancari`). Il ritiro è quindi un `UPDATE` di `obsoleto_dal`
  con il privilegio di oggi: lato DB non nasce niente. Il conto passerà a un verbo quando un cantiere toccherà le sue
  scritture (guida dei permessi §7.4), non in questo giro.

## 4. Il giro — piano (via di Tid, 2026-11-29)

**Gli oggetti, letti sul catalogo dello scratch (2026-11-29):**

* il BLOCK sul conto (`dbops.trgfn_prevent_deactivate_if_children`) riconosce il ritiro dalla **sola presenza** della
  colonna sul padre: con `obsoleto_dal` risponde già `E_ATTIVO_BLOCK_SI_RITIRA`, col campo sulla data. Niente da
  scrivere;
* lo storico del conto è uno snapshot JSONB (`storico.conti_bancari.snapshot`): la colonna nuova ci entra da sola;
* `script.fn_get_conto_bancario_predefinito` legge **solo** `vw_conti_bancari_per_ruolo`: la vista è la sede unica
  di «candidata», e il filtro va lì;
* mandati e canali d'incasso hanno già un guard che legge il legame (`anagrafiche.trgfn_sepa_mandati_guard`,
  `pagamenti.trgfn_enti_incasso_guard_conto_incasso`), ma nessuno guarda il conto dietro il legame. Il guard
  generico `dbops.trgfn_child_requires_non_obsolete_parent` legge solo il padre diretto: per il salto
  «legame → conto» serve un guard, uno per le due tabelle (regola del 2).

**Le scelte del giro:**

* il rifiuto ha **un codice solo**, `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA`, già a catalogo («la voce a cui si collega è
  ritirata»), sulle quattro tabelle, col bersaglio sul conto. Per il BE «conto ritirato» è una risposta sola, da
  qualunque tabella arrivi. Un codice proprio che nomina l'IBAN (come `E_ARTICOLO_OBSOLETO` nomina l'articolo) è
  l'alternativa: non serve al modello, e decide Tid se lo vuole;
* il guard scatta **alla nascita della riga e al cambio del legame o del conto**, come il generico: una riga che
  esiste si modifica (date, stato, predefinito) anche su un conto ritirato (D-RC-3). La candidatura la toglie
  comunque la vista;
* il guard sul salto legge legame e conto da invocante, come i due guard fratelli: le due tabelle non hanno la row
  security. Se un giorno la prendono, la lettura passa a una `SECURITY DEFINER` (lo dice il commento).

**I passi:**

* [x] **CS-1** `00_schema/anagrafiche/20261128-07-alter-conti-bancari-add-obsoleto-dal`: `conti_bancari.obsoleto_dal
  date NULL`, col `COMMENT` (2026-11-29);
* [x] **CS-2** `20_code/anagrafiche/20261128-08-create-trigger-legami-conto-non-ritirato`: il guard generico montato
  sui due legami (`conto_bancario_id`) (2026-11-29);
* [x] **CS-3** `20_code/anagrafiche/20261128-09-create-trgfn-legame-ruolo-conto-guard-non-ritirato`:
  `anagrafiche.trgfn_legame_ruolo_conto_guard_non_ritirato`, montato su `pagamenti.sepa_mandati`
  (`soggetto_ruolo_conto_id`) e `pagamenti.enti_incasso` (`soggetto_ruolo_conto_bancario_id`) (2026-11-29);
* [x] **CS-4** `20_code/anagrafiche/20261128-10-update-vw-conti-bancari-per-ruolo-senza-ritirati`: la vista non
  propone un conto ritirato (`script.fn_e_obsoleto`), `COMMENT` al presente (2026-11-29);
* [x] **pgTAP** `db/pgtap/anagrafiche/test-conto-bancario-ritirato-v1.sql`, 17 test (2026-11-29);
* [x] prova sullo scratch, `scripts/prova_changeset.py` coi quattro changeSet (2026-11-29): il test nuovo **senza** 0
  ok / 2 not ok (interrotto: la colonna non c'è), **con** 17 ok / 0 not ok; catalogo identico dopo il `ROLLBACK`. Verdi
  senza e con, uguali: `test-conti-bancari-forma-e-legami-v1` (26), `test_fn_get_conto_bancario_predefinito` (6),
  `test_vw_conti_bancari_per_ruolo_gestore` (5), `test-conti-bancari-istanza-cascata` (10),
  `test-conto-incasso-un-solo-soggetto` (10), `pagamenti/test-enti-incasso-conto-incasso` (7),
  `pagamenti/test-enti-incasso-psp` (12), e i presidi `dbops/test-punti-canale-campo-v1` (18),
  `test-riferimenti-morti-v1` (12), `test-vw-bersagli-non-dichiarati` (4), `test-bersaglio-guard-attivo-v1` (21).
  `guardrail_forme_changeset.py` e `guardrail_comment_al_presente.py` puliti sui quattro file. ⚠️ La prova gira da
  proprietario: la RLS del canale d'incasso la vede solo la corsa di Tid;
* [x] ⚠️ corsa di Tid su dbdev (2026-11-29): **16/17**, rosso il test 2. Il difetto era nel test, non nel guard: il
  test confrontava `tgrelid::regclass::text`, che dipende dal `search_path`, e nel runner `anagrafiche` è nel path
  (esce `soggetti_conti_bancari`, non `anagrafiche.soggetti_conti_bancari`). Il 3 era verde solo perché `pagamenti`
  non è nel path. Corretti tutti e due: si confrontano gli OID. Riprova sullo scratch col `search_path` dell'app:
  17/17; `guardrail_pgtap_testo_catalogo.py` pulito;
* [x] guide e pagine `manual/` (2026-11-29): [gestione-conti-bancari](../../../guide/gestione-conti-bancari.md) (§«Il conto
  chiuso si ritira» nuova; la candidata; il codice dello spegnimento, ora `E_ATTIVO_BLOCK_SI_RITIRA`; tolto «un conto
  chiuso non si ritira»; buone pratiche e area tecnica), [uso di obsoleto](../../../guide/uso-di-obsoleto.md) (§«Dove è
  applicato»: tredici tabelle, sei relazioni, il guard a due passi), [gestione-dei-pagamenti](../../../guide/gestione-dei-pagamenti.md)
  (il canale e il mandato sul conto ritirato); `manual/` di `conti_bancari`, `soggetti_conti_bancari`,
  `soggetti_ruoli_conti_bancari`, `vw_conti_bancari_per_ruolo`, `fn_get_conto_bancario_predefinito`;
* [x] la richiesta al BE/FE (§5) (2026-11-29);
* [x] apply su dbdev, pgTAP verdi, doc auto-generata rigenerata (Tid, 2026-11-29);
* [ ] commit.

## 5. La richiesta al team BE/FE

Il percorso: il form del conto (lettura e scrittura di `obsoleto_dal`), i quattro punti che rifiutano un uso nuovo,
lo spegnimento, e chi propone o sceglie un conto. Elenco chiuso di ciò che il giro DB ha cambiato; accanto, la
richiesta di censimento, perché l'elenco dei file lo conosce solo il BE.

* **R-BE-1 — «Ritirato dal» nel form del conto.** La colonna `anagrafiche.conti_bancari.obsoleto_dal` (`date`,
  facoltativa) si legge e si scrive come le altre del conto, con la scrittura diretta di oggi (D-RC-4, nessun verbo
  nuovo). Vuota = in uso; cancellarla riporta il conto in uso. ⚠️ Il campo vuoto si manda come `NULL`, non come
  stringa vuota.
* **R-BE-2 — lo spegnimento cambia codice.** Su un conto con legami il rifiuto ora è `E_ATTIVO_BLOCK_SI_RITIRA` (prima
  `E_ATTIVO_BLOCK_CHILDREN_EXIST`), col `campo` = `obsoleto_dal`: il FE accende la data invece di un messaggio cieco.
  **Censisci i lettori del codice vecchio che contano su di esso per il conto** (mappe d'errore, test, messaggi).
* **R-BE-3 — il rifiuto dell'uso nuovo.** `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA` (`CONFLITTO_STATO`, già a catalogo) arriva
  ora da quattro tabelle: `soggetti_conti_bancari` e `soggetti_ruoli_conti_bancari` (`campo` = `conto_bancario_id`),
  `pagamenti.sepa_mandati` (`campo` = `soggetto_ruolo_conto_id`), `pagamenti.enti_incasso` (`campo` =
  `soggetto_ruolo_conto_bancario_id`). Nel contesto `parent_table` = `anagrafiche.conti_bancari` e `obsoleto_dal`.
  Senza bersaglio: il conto non è in `config.tipi_entita`.
* **R-BE-4 — chi propone un conto per un legame nuovo.** Un picker di conti (per un legame, un mandato, un canale) non
  propone i ritirati, o li mostra fra gli esclusi. Il «ritirato» lo calcola il DB: `script.fn_e_obsoleto(obsoleto_dal)`
  nella query, o `includi_obsoleti = false` se il picker passa da `dbops.fn_get_lookup_codici`; l'applicazione non
  confronta date. **Censisci i picker e le liste che offrono un conto per un uso nuovo.**
* **R-BE-5 — chi sceglie il conto.** `vw_conti_bancari_per_ruolo` e `script.fn_get_conto_bancario_predefinito` non
  danno più un conto ritirato, nemmeno dal legame predefinito in corso: la scelta passa al gradino successivo, o non
  trova niente. **Censisci i lettori della vista e della funzione che contano su «conto attivo = candidata»**, e le
  copie BE di quella regola (un filtro su `attivo` scritto a mano su legami o conti).
* **R-BE-6 — la doc del backend** che descrive il conto, lo spegnimento o la scelta del conto si allinea a
  [gestione-conti-bancari](../../../guide/gestione-conti-bancari.md) §«Il conto chiuso si ritira».

Il lato DB è già allineato a ciò che il BE emette oggi: niente di quanto sopra rompe una chiamata esistente. Cambiano
le risposte (R-BE-2, R-BE-5) e se ne aggiunge una (R-BE-3).

## 6. Il giro BE/FE — fatto il 2026-11-29 (`dev/backend-tid`)

**Guide verificate** sul diff (`scripts/guide_coinvolte.py --base HEAD`, 2026-11-29):
[gestione-conti-bancari](../../../guide/gestione-conti-bancari.md) **coerente** («il ritiro lo scrive chi modifica il conto,
con lo stesso permesso»: è l'oggetto `conto_bancario` della rotta nuova); [gestione-dei-pagamenti](../../../guide/gestione-dei-pagamenti.md)
**coerente** (il canale sul conto ritirato); [uso di obsoleto](../../../guide/uso-di-obsoleto.md) **coerente**. Le altre del
diff hanno in comune solo oggetti trasversali (fixture pgTAP, soggetti, perimetro emittente): **coerenti**, non toccate.
Indietro e corrette nello stesso giro: le pagine `docs/it/backend/` (R-BE-6, sotto).

**R-BE-1 — ⚠️ la premessa «come le altre del conto» non reggeva lato BE.** Nessuna colonna del conto si scriveva dopo la
nascita: il registro nasceva dal `get_or_create` del legame, e il form in modifica tiene fermi IBAN, BIC, filiale e
intestatario. Il ritiro è quindi la **prima** scrittura del registro: `PATCH /api/v1/anagrafiche/conti-bancari/<id>/`,
contratto `{obsoleto_dal}` e basta (`campi_per_presenza`, whitelist `CONTO_UPDATE_COLS`), stesso oggetto permessi dei
legami (D-RC-4 rispettata: nessun verbo, nessun permesso nuovo). Risponde il conto riletto con `ritirato` calcolato dal
DB. Le liste dei legami portano `conto_obsoleto_dal` e `conto_ritirato` (`script.fn_e_obsoleto`). Lato FE il ritiro è un
**gesto suo** e non un campo del form del legame: pulsante «Ritiro del conto» sulla card e `RitiroContoBancarioDialog`
(data, «Riporta in uso»), perché il conto è condiviso fra i soggetti e il Salva del form scrive il legame; due PATCH
dallo stesso Salva non sarebbero atomiche. La card dice «Ritirato dal …» o «Si ritira dal …».

**R-BE-2 — nessun lettore.** Né il BE né il FE spengono un conto (nessuna rotta scrive `conti_bancari.attivo`), e
nessuna mappa d'errore, test o messaggio legge `E_ATTIVO_BLOCK_CHILDREN_EXIST` per il conto. Il cambio di codice non ha
chi adeguare.

**R-BE-3 — i punti che traducono, uno per uno, ciascuno col suo test sul DB vero:** legame del soggetto e legame del
ruolo (`ContiBancariService`, due traduttori), canale d'incasso (`enti_incasso_service.crea_ente_incasso`): il codice
arriva col suo campo. I mandati SEPA non hanno un percorso di scrittura nel BE: non c'è un punto da tradurre.

**R-BE-4 — i picker censiti:** il lookup IBAN (`search_conti_bancari`) non propone più i ritirati; il picker dei conti
d'incasso (`PagamentiRepository.list_conti_incasso`) passa dalla vista (R-BE-5). Nessun picker dei mandati SEPA. Il
drawer del canale, su un canale già configurato col conto ritirato, lo dice col messaggio `conto_fuori_elenco` (ora
nomina anche il ritiro) e non lo azzera.

**R-BE-5 — una copia della regola trovata e ritirata.** `list_conti_incasso` riscriveva a mano «candidata» (validità e
blocco) senza conto spento né ritiro. Ora legge `vw_conti_bancari_per_ruolo` (fonte `RUOLO`, uso `INCASSO`); EXPLAIN sul
DB vero: ruolo, uso e fonte scendono dentro la vista, il ramo `SOGGETTO` sparisce. Della vista e di
`script.fn_get_conto_bancario_predefinito` il BE non ha altri lettori. Le altre letture con `cb.attivo` (liste dei legami,
dettaglio del canale) **mostrano** un conto e non lo scelgono: non dipendono da «candidata».

**R-BE-6 — doc backend:** `api_conti_bancari_soggetto.md` (§7 nuova «Ritiro del conto», lookup, lista, errori),
`api_conti_bancari_ruolo.md`, `api_pagamenti.md` (conti agganciabili, errore del canale). Corrette nello stesso giro
due righe indietro: `E_CONTO_BANCARIO` (ritirato il 2026-11-27) al posto di `E_ATTIVO_PADRE_NON_ATTIVO`.

**Test** (lanciati quelli toccati, 2026-11-29): service 45, API e rotte 20, DB vero conti 10 (ritiro, riapertura, ritiro
programmato, legame di soggetto e di ruolo), DB vero canali 4 (agganciabile prima, fuori dopo il ritiro, rifiuto del
canale, ritiro programmato), più i presidi trasversali (copertura doc API, PATCH vuota, OpenAPI, perimetro): 178 + 10
verdi; vitest anagrafiche, locale e pagamenti 73 verdi; `npm run guards` e ruff puliti.

**Revisione (`/verifica`, 2026-11-29)** — corretti nel giro, ciascuno col test che torna rosso col codice di prima:
la rilettura del conto dopo la PATCH era un `assert` (un 500 se il conto sparisce nel mezzo; ora 404
`E_ANAG_CONTO_NOT_FOUND`); `RitiroContoBancarioDialog` non passava `loading` ad `AppDialog` (ESC chiudeva il dialog a
salvataggio in volo); `ContoBancarioForm` non accendeva niente sul rifiuto del conto ritirato, che arriva sul campo
`conto_bancario_id` quando l'operatore digita a mano l'IBAN di un conto ritirato (il lookup non lo propone, il
`get_or_create` lo trova): ora si accende l'IBAN. Aggiunto il test sul DB vero dell'altro punto che traduce il canale
(`aggiorna_ente_incasso`): lo spostamento su un conto ritirato è rifiutato col suo campo, il canale che sta già su un
conto ritirato si modifica. **Guide verificate** (`guide_coinvolte.py` sul perimetro): gestione-conti-bancari,
gestione-dei-pagamenti, uso di obsoleto **coerenti**.
