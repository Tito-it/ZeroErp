# Brief DB — I titoli IVA: la nota di credito restituisce il plafond, il registro coerente col documento

## ⏭️ Chi riparte — aggiornato al 2026-12-01

**Riparte: Tid**, con il via al giro (§5). Le decisioni D-T10-1 … -8 e -3-bis sono prese, tutte come proposte (§4,
2026-12-01). Prima del giro, o insieme, la richiesta al team BE/FE (§6).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ sessione DB | Analisi sul catalogo di dbdev, storia delle decisioni, guide verificate, proposte (2026-12-01) | §1-§3 | — |
| 2 | ✅ Tid | D-T10-1 … -8 e -3-bis, tutte come proposte; D-T10-4 strada (a) (2026-12-01) | §4 | — |
| 3 | Tid | Il via al giro; il range dei changeSet da `scripts/prossimo_changeset.py` | §5 | 2 |
| 4 | team BE/FE | Il censimento dei lettori e la chiamata della madre nuova dal passo `consuma_plafond_lotto` | §6 | 2 |
| 5 | sessione DB | Il giro: pgTAP rossi, changeSet, CSV, pgTAP adeguati, doc; prova sullo scratch | §5 | 3 |
| 6 | Tid | Apply, pgTAP, baseline, doc auto-generata; `/verifica-db`; commit | — | 5 |
| 7 | team BE/FE | La chiamata, i codici, il campo dell'ambito; collaudo | §6 | 6 |
| 8 | sessione DB | D-T10-3-bis al tema vendite; l'archiviazione in `work-done/` | §4, §8 | 7 |

**Decisioni aperte di Tid:** nessuna (D-T10-1 … -8 e -3-bis prese il 2026-12-01). Manca il via.
**Da committare:** questo brief, nato il 2026-12-01, e il rimando in
[brief-db-revisione-anagrafiche](brief-db-revisione-anagrafiche.md) §34.

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-01. **A chi:** Tid, team DB, team BE/FE (§6).
> **Origine:** T10 di [brief-db-revisione-anagrafiche](brief-db-revisione-anagrafiche.md) (S44, vaglio del §17), dove
> era stato tenuto il 2026-11-23 (§17.1). Analisi e decisioni sono state scritte lì il 2026-12-01 e spostate qui lo stesso
> giorno, così come erano (Tid: «apri il brief nuovo e sposta il §34»). Le ragioni stanno nel §7.
> **Brief vicini verificati** (2026-12-01): in `work-in-progress/` nessun brief ha per tema i titoli IVA o il plafond.
> [registro-residui-aperti](registro-residui-aperti.md) ha D-4 (`COOPERATIVA` senza righe di matrice): è l'ammissione per
> natura, non il registro, e resta lì. [brief-db-storico-scrivibile-dall-app](../work-done/2026/brief-db-storico-scrivibile-dall-app.md)
> tocca il registro solo per lo storno dell'annullo (T-1), già fatto: questo giro non cambia l'annullo.
> **Guide verificate:** §3.
> **Decisioni da cui parte:** P3, P4, D5 e D10-bis di
> [brief-db-be-iva-risolutore-e-regime-cliente](../work-done/2026/brief-db-be-iva-risolutore-e-regime-cliente.md)
> (2026-08-27); la decisione C di
> [brief-db-bom-flag-quantita-e-kit-in-fattura](../work-done/2026/brief-db-bom-flag-quantita-e-kit-in-fattura.md) §13
> (2026-10-04); Q3 e T4 di [brief-be-fe-titoli-iva-soggetto](../work-done/2026/brief-be-fe-titoli-iva-soggetto.md)
> (2026-08-29); N-1 di [brief-be-fe-iva-fase-3-consumatori-risolutore](../work-done/2026/brief-be-fe-iva-fase-3-consumatori-risolutore.md).

## 0. Il piano da percorrere

Si spunta una voce quando è fatta, nello stesso turno, con la data.

* [x] Analisi, esito di ogni parte di S44, cosa esiste già, storia delle decisioni, guide verificate, proposte (2026-12-01, §1-§4)
* [x] D-T10-1 … -8 e -3-bis decise da Tid, tutte come proposte; D-T10-4 strada (a) (2026-12-01, §4)
* [x] Il brief aperto, spostato dalla revisione di `anagrafiche` (2026-12-01, §7)
* [ ] La richiesta al team BE/FE: il censimento dei lettori, prima del giro (§6)
* [ ] Il via di Tid e il range dei changeSet
* [ ] Il giro (§5): pgTAP rossi, changeSet, CSV dei codici, pgTAP adeguati, doc, guida; prova sullo scratch
* [ ] Apply, pgTAP, baseline, doc auto-generata (Tid); `/verifica-db`; commit
* [ ] Il giro BE/FE (§6) e il collaudo
* [ ] D-T10-3-bis portata al tema vendite; l'archiviazione (§8)


Via di Tid all'analisi il 2026-12-01. S44 sono sette segnalazioni in una riga (§7 di [brief-db-revisione-anagrafiche-storia](../work-done/2026/brief-db-revisione-anagrafiche-storia.md)). Il catalogo è quello di
dbdev del 2026-12-01: nessun changeSet sui titoli IVA dopo l'ultima rigenerazione della doc auto-generata.

## 1. Che cosa diventa ciascuna parte di S44

| # | Segnalazione | Esito sul catalogo | Dove va |
| --- | --- | --- | --- |
| a | Nessuno verifica che il titolo di un movimento di fattura sia del cliente e dell'emittente della fattura | **Difetto.** `fn_consuma_plafond_titolo_iva_righe` controlla che le righe siano della fattura e che la data cada nella validità, non che il titolo appartenga al soggetto del billing account e all'emittente della fattura. `zeroerp_app` ha `INSERT` sul registro: un movimento `FATTURA` scritto a mano non passa da nessun controllo di appartenenza | D-T10-4 |
| b | Un titolo spento si ferma solo al COMMIT | **Difetto di forma.** Il solo presidio è `trgfn_child_requires_active_parent`, differito. La madre fa tutto il calcolo, scrive i movimenti, e l'errore arriva al COMMIT del lotto, lontano dal titolo. Si costruisce solo sul primo consumo: un titolo con movimenti non si spegne (`trgfn_prevent_deactivate_if_children`) | D-T10-5 |
| c1 | Nessuna funzione scrive i movimenti `NOTA_CREDITO` | **Difetto, il più grave.** P4 (brief-db-be-iva-risolutore, 2026-08-27) ha deciso che la nota di credito restituisce plafond. La decisione C (brief-db-bom-flag-quantita-e-kit-in-fattura §13.2 punto 4, 2026-10-04) l'ha lasciata «fuori da questo giro». La madre esclude le righe con `riga_rettificata_id`. La riga di rettifica copia l'IVA della riga rettificata (N-1, brief-be-fe-iva-fase-3): una NC su una riga coperta da dichiarazione d'intento esce non imponibile, e il plafond consumato **non torna** | D-T10-1 … -3 |
| c2 | Niente impedisce di restituire più di quanto la fattura aveva consumato | **Difetto.** `chk_stiva_movimenti_segno` vuole solo `NOTA_CREDITO < 0`. L'accumulatore ferma il totale sotto zero, ma non il caso in cui una NC restituisce il consumo di un'altra fattura | D-T10-2 |
| d | Un titolo sfondato non lo segnala nessuno | ✔︎ **Non è un difetto: è una decisione.** «Il tetto non si controlla nell'accumulatore» (brief-db-be-iva-risolutore, punto 4: una forzatura registra fatturazioni fuori dal sistema, e impedirla impedirebbe di accorgersene). L'altra metà della decisione è la lista dei titoli sfondati del BE (`TitoliIvaSfondatiView`, brief-be-fe-titoli-iva-soggetto T4, 2026-08-29). La segnalazione era stantia | — (la pagina `manual/` dell'accumulatore lo dichiara) |
| e | `imponibile_utilizzato` si aggiorna direttamente e resta fino al movimento successivo | **Difetto.** `zeroerp_app` ha `UPDATE` su `soggetti_titoli_iva`, e nessun lucchetto, guard o voce di `dbops.automation_lock_columns` tocca la colonna. La colonna è memorizzata (P3) proprio perché è la somma del registro (D5): oggi una scrittura diretta la fa divergere, e la lista dei titoli sfondati legge quel numero sbagliato | D-T10-6 |
| f | La regola «un titolo per TUTTO non ha ambiti» sta in due sedi | **Doppione** (regola del 2). `trgfn_soggetti_titoli_iva_guard_coerenza` (BEFORE UPDATE) e `fn_check_titolo_iva_ambito`. La seconda la legge `trgfn_soggetti_titoli_iva_guard_ambito`, AFTER UPDATE dello stesso titolo. Sulla stessa scrittura la regola si controlla due volte, e risponde il BEFORE | D-T10-7 |
| g | Il rifiuto di `trgfn_soggetti_titoli_iva_guard_ambito` indica sempre `valido_al` | **Difetto.** Il guard passa `'valido_al'` come campo per ogni motivo. Per «TUTTO con ambiti» il campo è `ambito`; per la sovrapposizione è il campo che la scrittura ha cambiato. `fn_raise_primo_motivo_se_presente` usa il `campo` del motivo quando il chiamante non ne passa uno | D-T10-7 |

## 2. Che cosa c'è già (struttura, 2026-12-01)

* **Il registro** `soggetti_titoli_iva_movimenti`: tre tipi; `FATTURA ≠ 0` (col segno della riga, decisione C),
  `NOTA_CREDITO < 0`, `FORZATURA ≠ 0` con motivo. Un tipo di documento vuole `fattura_id`. La riga d'origine sta in
  `fattura_riga_id`. È a sole aggiunte (`E_TITOLO_IVA_MOVIMENTO_IMMUTABILE`). C'è un unico per (titolo, tipo, fattura,
  riga): la rete contro la ripetizione.
* **L'accumulatore** (`trgfn_soggetti_titoli_iva_movimenti_accumulatore`, AFTER su ogni movimento): ricalcola la somma
  e rifiuta un totale sotto zero (`E_TITOLO_IVA_UTILIZZATO_NEGATIVO`, il cui messaggio dice già «le note di credito lo
  restituiscono»).
* **La madre del consumo** `fn_consuma_plafond_titolo_iva_righe`: lucchetto sul titolo (`FOR UPDATE`), netto per gruppo,
  idempotenza dalla rilettura del registro. Righe ammesse: della fattura, non parti di una spezzatura
  (`riga_capofila_id`), **non rettifiche** (`riga_rettificata_id`). La chiama il BE dal passo `consuma_plafond_lotto`
  della pipeline (`plafond_fattura_service`), prima della numerazione.
* **La riga di nota di credito** (`fatture_righe.riga_rettificata_id`): è lo specchio di **una** riga di fattura, con la
  stessa IVA, lo stesso prezzo e `|qta|` non superiore (D-NC-9, invariante «riga gemella»). Il movimento `FATTURA` di
  una riga spezzata sta sulla **capofila**, che porta la quota coperta col trattamento del titolo. Le parti successive
  portano l'ordinaria. Quindi la gemella di una capofila è la sola rettifica che ha plafond da restituire.
* **L'annullo** (`fn_annulla_movimento_titolo_iva`, `script.fn_check_annullo_movimento_titolo_iva`): solo sulle
  `FORZATURA`. Un `FATTURA` «si corregge dal documento, con una nota di credito» (brief-db-titoli-iva-movimenti-annullo
  §3, motivo `NON_FORZATURA`): oggi è una strada che non esiste.
* **I BB da riusare**: `anagrafiche.fn_titolo_iva_vigente` (attivo e non scaduto), `fn_raise_primo_motivo_se_presente`,
  il lucchetto della madre.
* **pgTAP** sul tema: `test-consuma-plafond-titolo-iva-righe-v1`, `test-soggetti-titoli-iva`,
  `test-soggetti-titoli-iva-due-emittenti`, `test-soggetti-titoli-iva-tipo-soggetto-v1`, `test-stiva-movimenti-annullo-v1`,
  `vendite/test-reset-fattura-plafond-consumato-v1`, `vendite/test-cleanup-fattura-copertura-figlie-v1`.

## 3. Le guide (`scripts/guide_coinvolte.py --oggetti`, 12 oggetti, 2026-12-01)

| Guida o nota | Esito |
| --- | --- |
| [iva-risolutore-di-riga](../../guide/iva-risolutore-di-riga.md) §4 | **Guida indietro**, in un modo preciso: dice «restituire plafond consumato da un altro documento è il mestiere della nota di credito», come se succedesse. Col giro diventa vera. Si aggiorna nello stesso giro: chi restituisce, il tetto per riga, il titolo scaduto |
| [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md) §«I titoli IVA ammessi dalla natura» | **Coerente**: parla dell'ammissione per natura, che il giro non tocca |
| [fatturazione](../../guide/fatturazione.md) | **Coerente**: nomina `fatture_righe` e rimanda al risolutore per il plafond |

**Orfani** (8): `fn_annulla_movimento_titolo_iva`, `fn_check_titolo_iva_ambito`, i tre guard del titolo,
l'accumulatore, `script.fn_check_annullo_movimento_titolo_iva`, `vendite.fn_accredita_riga_reso`. Sono dettagli interni
di concetti che la guida del risolutore descrive (il registro, l'annullo, l'ambito). La proposta è di **aggiungerli
all'header «Vedi anche»** di quella guida nello stesso giro, senza una guida nuova: decide Tid (D-T10-8).

## 4. Le decisioni — ✅ prese da Tid il 2026-12-01, tutte come proposte («accetto l'analisi come da tue proposte»)

D-T10-4 è la strada **(a)**: Q3 resta al BE, e lo si dichiara nelle pagine. D-T10-3-bis: la NC dal segno non restituisce, e
la segnalazione va al tema vendite. Lo sviluppo **non** parte: aspetta il via di Tid (2026-12-01).

| # | Domanda | Proposta |
| --- | --- | --- |
| D-T10-1 | **Chi scrive i movimenti `NOTA_CREDITO`.** P4 è decisa: la NC restituisce. Manca la sede | **(a)** una madre nuova `anagrafiche.fn_restituisci_plafond_nota_credito(p_fattura_id, p_data_movimento, p_tx_id)`. Per ogni riga di rettifica della NC, se la riga rettificata ha un movimento `FATTURA` su un titolo con tetto, scrive un `NOTA_CREDITO` sullo **stesso titolo** con `fattura_id` = la NC, `fattura_riga_id` = la riga di rettifica, l'importo come D-T10-2. Stesso lucchetto della madre del consumo, idempotente sull'unico del registro. La chiama il BE dallo stesso passo `consuma_plafond_lotto`, per le NC del lotto. ~~(b) estendere `fn_consuma_plafond_titolo_iva_righe`~~: risponde a un'altra domanda (capienza e netto di una fattura), mentre la restituzione non ha capienza: ha un tetto per riga |
| D-T10-2 | **Il tetto della restituzione** | **Per riga rettificata**: le `NOTA_CREDITO` che rettificano una riga, sommate, non superano il suo movimento `FATTURA`. L'importo è `max(imponibile della rettifica, −(consumo della riga − già restituito))`: oltre il consumo non si restituisce, e la parte che avanza non ha plafond da rendere. La regola sta in un **guard BEFORE INSERT del registro**, non solo nella madre, perché l'app ha `INSERT` sulla tabella (D-T10-4). Codice nuovo `E_TITOLO_IVA_RESTITUZIONE_OLTRE_CONSUMO` |
| D-T10-3 | **Quale titolo, quale data**, quando la NC arriva dopo la scadenza del titolo | Il titolo è quello del movimento `FATTURA` della riga rettificata, **anche scaduto**: il plafond è di quella dichiarazione, e la NC corregge un'operazione fatta sotto di essa. La data è quella della NC. Il controllo di validità della madre del consumo **non** si applica alla restituzione. Un titolo spento con movimenti non esiste (D-T10-5) |
| D-T10-3-bis | **La NC «dal segno»** (`fn_lotto_natura_dal_segno`): le sue righe negative **senza** `riga_rettificata_id` passano dal risolutore. Sotto un titolo con tetto la madre del consumo le copre per zero (nessun positivo da nettare), e vanno all'ordinaria | ⚠️ Questo è il bordo del giro. Restituire senza una riga rettificata vorrebbe dire scegliere da quale fattura si toglie, ed è proprio ciò che la decisione C ha escluso. La proposta è **di non restituire** (la regola resta la decisione C) e di **segnalare** al tema vendite che una NC dal segno, per un cliente con dichiarazione d'intento, esce all'aliquota ordinaria su operazioni che erano non imponibili. Se la storia di quella regola dice altro, la decide Tid lì, non qui |
| D-T10-4 | **L'appartenenza del titolo al documento** (S44 a) e la porta del registro | **(a)** un guard BEFORE INSERT su `soggetti_titoli_iva_movimenti` per i tipi di documento, con questi controlli: il titolo è del soggetto del billing account della fattura e dell'emittente della fattura; `FATTURA` su una fattura di natura ≠ `NOTA_CREDITO` e su una riga non di rettifica; `NOTA_CREDITO` su una NC e su una riga di rettifica (più il tetto di D-T10-2). Una `FORZATURA` non nomina documenti e non passa di lì. ~~(b) togliere `INSERT` a `zeroerp_app` e scrivere solo dalle madri `SECURITY DEFINER` più un verbo della forzatura~~: chiude anche Q3 al DB, ma è un verbo nuovo e una richiesta al BE in più. **Da dichiarare:** con (a) un movimento `FATTURA` coerente scritto a mano, senza la madre, resta possibile (Q3 la tiene il BE). La madre è la sola che spezza la riga |
| D-T10-5 | **Il titolo spento nella madre** (S44 b) | La madre del consumo rifiuta **subito**, dopo il lucchetto, un titolo con `attivo = false`, con un codice suo: `E_TITOLO_IVA_CONSUMO_TITOLO_SPENTO`. `E_TITOLO_IVA_CONSUMO_FUORI_VALIDITA` dice «la data non cade nella finestra», e il rimedio è diverso. Il presidio differito resta: è l'automazione, e copre le forzature |
| D-T10-6 | **`imponibile_utilizzato` scritto a mano** (S44 e) | Un guard BEFORE UPDATE su `soggetti_titoli_iva`: la colonna, se cambia, deve valere la somma del registro. Così passa l'accumulatore, che scrive proprio quella somma, e si ferma qualunque altra scrittura. La regola è il significato della colonna (D5), non «chi scrive». ~~Il lucchetto di colonna~~: fermerebbe anche l'accumulatore. Codice `E_TITOLO_IVA_UTILIZZATO_NON_MODIFICABILE`, col rimedio «si scrive una forzatura» |
| D-T10-7 | **La regola dell'ambito in una sede, e il suo campo** (S44 f, g) | La regola «TUTTO non ha ambiti» esce da `trgfn_soggetti_titoli_iva_guard_coerenza` e resta in `fn_check_titolo_iva_ambito`, che già la porta come primo motivo. Ogni motivo di quella check porta il suo `campo` nel `dettaglio` (`ambito` per il primo; per la sovrapposizione `ambito`, perché è la riga d'ambito il punto che si corregge). I due guard non passano più un campo fisso. ⚠️ Il codice e la frase restano quelli di oggi, cambia solo il campo acceso: da annunciare al BE |
| D-T10-8 | **Gli orfani** | Nell'header «Vedi anche» di [iva-risolutore-di-riga](../../guide/iva-risolutore-di-riga.md), non una guida nuova |

## 5. Il giro, se le proposte passano

1. **pgTAP rossi**, ognuno costruisce il caso:
   * una NC che rettifica una capofila coperta non restituisce niente (D-T10-1);
   * una `NOTA_CREDITO` scritta a mano che supera il consumo della riga passa (D-T10-2);
   * un `FATTURA` su un titolo di un altro soggetto, o verso un altro emittente, passa (D-T10-4);
   * la madre su un titolo spento arriva fino al COMMIT (D-T10-5);
   * un `UPDATE` diretto di `imponibile_utilizzato` passa (D-T10-6);
   * il campo del rifiuto dell'ambito è `valido_al` (D-T10-7).
2. **ChangeSet** in `20_code`:
   * la madre della restituzione;
   * il guard del registro;
   * il guard della colonna;
   * la madre del consumo con il controllo del titolo spento;
   * `guard_coerenza` senza la regola dell'ambito;
   * `fn_check_titolo_iva_ambito` col campo per motivo;
   * i due guard senza campo fisso.

   In `80_data`: i tre codici nuovi in `codici_errore.csv` e `messaggi_errore.csv`.
3. **pgTAP adeguati**: quelli del §2 che asseriscono il campo `valido_al` o scrivono movimenti a mano su titoli non
   coerenti.
4. **Documentazione**: COMMENT del registro e della colonna; pagine `manual/` della madre nuova, dell'accumulatore
   (D-T10 d dichiarata) e dei due guard; guida del risolutore §4 e il suo «Vedi anche».

## 6. La richiesta al team BE/FE (da aprire con le decisioni, prima del giro)

* **Censisci i lettori** di `soggetti_titoli_iva_movimenti` e di `imponibile_utilizzato` che contano su «una NC non
  muove il plafond». La lista dei titoli sfondati e il registro nel drawer cambieranno numeri dopo una NC.
* Nel passo `consuma_plafond_lotto`: per ogni NC del lotto, la chiamata della madre della restituzione (D-T10-1).
  Va prima della numerazione, come il consumo.
* Il campo acceso dal rifiuto dell'ambito cambia (D-T10-7): da `valido_al` ad `ambito`.
* Policy e fallback dei tre codici nuovi.
* Q3 resta al BE (D-T10-4 a): il `POST` di un movimento `FATTURA` resta rifiutato dall'API.

## 7. Perché un brief suo (domanda di Tid, 2026-12-01; ✅ deciso: brief suo)

> Scritta nella revisione di `anagrafiche` prima dello spostamento: «qui» è quel brief.

Il 2026-11-23 (§17.1 della revisione) Tid ha deciso che T10 sta **qui**, come giro di questa revisione e non col cantiere delle note di
credito. Spostarlo **revocava** quella decisione, e la sceglieva Tid. La regola del 2026-10-21 (AGENTS.md, «un tema, un
brief») apre un brief solo quando porta qualcosa che i file non portano. Brief vicini verificati il 2026-12-01: in
`work-in-progress/` nessun brief ha per tema i titoli IVA o il plafond. Il registro dei residui ha D-4 (`COOPERATIVA`),
che è un altro punto.

**Per un brief suo:**

* T10 non è più una revisione della documentazione. Completa P4, una decisione di modello dell'agosto 2026, e scrive una
  funzione madre nuova che il BE chiama dalla pipeline di fatturazione. È uno sviluppo con un suo ciclo: richiesta al
  BE, collaudo e i suoi residui (D-T10-3-bis verso vendite);
* questo brief ha 2800 righe e gli restano T11, i metadati e l'archiviazione. Con T10 dentro, la chiusura aspetta il giro
  BE/FE di T10;
* le decisioni D-T10-1 … -8 e il §34 si spostano così come sono: qui resta un rimando, come per T6 e T9.

**Per restare qui:** la decisione di §17.1 c'è già, l'analisi è scritta e il giro DB è uno solo.

**Proposta:** un brief suo, con il §34 spostato e un rimando nella revisione. T11 va avanti lì senza aspettarlo.
✅ **Decisa da Tid il 2026-12-01**: è questo brief. Revoca il «qui» del §17.1 della revisione (2026-11-23) per il solo T10.

## 8. Alla chiusura

Il brief va in `work-done/` quando il giro DB e il giro BE/FE sono committati e collaudati. D-T10-3-bis deve essere
arrivata al tema vendite, in un brief o come voce del registro dei residui. Le guide del §3 devono essere allineate.
