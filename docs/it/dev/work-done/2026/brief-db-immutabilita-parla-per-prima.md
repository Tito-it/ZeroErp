# Brief DB — L'immutabilità parla per prima: i guard d'immutabilità in `a05`

## ⏭️ Chi riparte — aggiornato al 2026-12-08

**Riparte: nessuno. Il brief è chiuso e archiviato il 2026-12-08** (Tid). I debiti dichiarati (§12) sono nel
[registro dei residui aperti](../../work-in-progress/registro-residui-aperti.md), alla voce «Residui di
`work-done/2026/brief-db-immutabilita-parla-per-prima.md`».

* **Il giro 4 (D-IM-4)** è chiuso: il §7.4 scritto al §11 (le 17 funzioni lette sul catalogo, la forma di ciascuna,
  le decisioni al §11.7, il piano al §11.8). Giro 4a (`20261207-12` … `-31`, V3 e V5 compresi) e giro 4b (`-32` …
  `-50`) applicati su dbdev e sullo scratch, pgTAP verdi sul runner, `db-ci-apply` fatto, doc rigenerata, committati
  il 2026-12-08.
* **La chiusura** (Tid, 2026-12-08): la nota della riga `documenti,template_documenti,standard` di
  `automation_lock_columns.csv` corretta dal CSV e applicata; la **suite intera** dei test lanciata su uno scratch
  **rifatto da zero**, verde. ⚠️ La CI di GitHub non ha costruito il giro da zero: al 2026-12-08 CI-Validate si
  fermava al pre-commit (`check-i18n-keys`, le 13 intestazioni dell'area clienti, lavoro FE di un altro brief). La
  costruzione da zero l'ha fatta lo scratch.
* **Il passo BE/FE** del §10.17.5 e la richiesta del §11.6 sono committati il 2026-12-08 (`1d49198ea`),
  `genera_error_policies` compreso. I due rossi del §10.17.6 sono chiusi.
* **I giri 1, 2, 3, 3-bis, Q-IM-3B-1 e Q-IM-DC-1 (b)** sono nell'archivio (sotto).

Il 2026-12-08 il lavoro chiuso dei primi giri è passato nell'archivio
[brief-db-immutabilita-parla-per-prima-storia](brief-db-immutabilita-parla-per-prima-storia.md),
con la numerazione originale: §2-§6, il §7 senza il §7.4, §8, §9, il §10 senza il §10.17.5 e il §10.17.6. C'è anche
la tabella di questa testata com'era quel giorno, con le righe chiuse e la cronologia. **I rimandi a quei paragrafi,
qui e fuori (changeSet, pgTAP, doc auto-generata, codice), vanno all'archivio.** Le decisioni che valgono
(D-IM-1-bis, D-IM-2-bis, D-IM-3 … D-IM-11, Q-G4-1 … Q-G4-13) sono scritte nella norma,
[linee-guida-trigger](../../../linee-guida-trigger.md), §«La fase: l'ordine di esecuzione», e in `automazione-db` §4.1.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 4-vicies | team BE/FE | ✅ 2026-12-08, committato (`1d49198ea`): la chiave `riga_ferma` (e quella del gruppo saltato del dialog); l'utility salta `RIGA_SPEDITA` e `RIGA_FERMA`, il lock vivo è il 409 del gesto; il codice nuovo di `COLONNA_FERMA`; i censimenti; test, dialog, pagine | §10.17.5 | il lato DB di Q-IM-DC-1 (b), ✅ 2026-12-07 |
| 4-vicies-bis | sessione DB | ✅ 2026-12-08 Il §7.4 del giro 4 scritto: le 17 funzioni, la forma, Q-G4-1 … Q-G4-8 | §11 | — |
| 4-vicies-bis-bis | sessione DB | ✅ 2026-12-08 L'analisi critica del §11: C1 … C7, Q-G4-9 … Q-G4-13, Q-G4-1, Q-G4-6 e Q-G4-8 riviste | §11.9 | — |
| 4-vicies-ter | Tid | ✅ 2026-12-08 Q-G4-1 … Q-G4-13 come proposte; il via e il range del giro 4a | §11.10 | — |
| 4-vicies-quater | sessione DB | ✅ 2026-12-08 Giro 4a scritto e provato sullo scratch: `20261207-12` … `-27`, il seed, i pgTAP, guide e pagine | §11.10 | — |
| 4-vicies-quinquies | Tid | ✅ 2026-12-08 `/verifica-db` del giro 4a (§11.10, «La verifica»); apply di `-12` … `-27`, runner verde, doc auto-generata | §11.8, §11.10 | 4-vicies-quater |
| 4-vicies-quinquies-bis | sessione DB | ✅ 2026-12-08 V3 (le pagine `manual/` delle funzioni nuove) e V5 (`-28` … `-31`, la regola del tempo della promo), provati sullo scratch | §11.10 | 4-vicies-quinquies |
| 4-vicies-quinquies-ter | Tid | ✅ 2026-12-08 Apply di `-28` … `-31`, runner verde, doc auto-generata, commit del giro 4a | §11.8, §11.10 | 4-vicies-quinquies-bis |
| 4-vicies-sexies | sessione DB | ✅ 2026-12-08 Giro 4b scritto e provato sullo scratch: `20261207-32` … `-48`, il seed, i pgTAP, guide e pagine | §11.11 | — |
| 4-vicies-septies | Tid | ✅ 2026-12-08 `/verifica-db` (prima dell'apply, col `-49`); apply di `-32` … `-49` su dbdev e scratch; doc auto-generata | §11.11 | 4-vicies-sexies |
| 4-vicies-septies-bis | Tid | ✅ 2026-12-08 Apply del `-50` su dbdev e scratch (i quattro `COMMENT` vivi che nominavano la funzione ritirata dal `-37`), doc auto-generata, commit del giro 4b | §11.11 | 4-vicies-septies |
| 4-vicies-octies | team BE/FE | ✅ 2026-12-08, committato (`1d49198ea`): la richiesta del §11.6, consolidata dopo il giro 4b; `genera_error_policies` e i 4 ripieghi | §11.6 | 4-vicies-septies |
| 4-vicies-nonies | Tid | ✅ 2026-12-08 `db-ci-apply` su dbdev; runner verde sui pgTAP del giro 4b; la nota del registro su `template_documenti.standard` applicata; la suite intera su uno scratch rifatto da zero | §11.11 | — |
| 7 | sessione DB | ✅ 2026-12-08 Archiviazione in `work-done/2026/`, coi debiti del §12 nel registro dei residui | — | 4-vicies-nonies |

**Decisioni aperte di Tid:** nessuna.
**Da committare:** la nota del CSV, l'archiviazione (questo file, l'archivio, il registro, PROJECT_CONTEXT e i
rimandi ricalcolati), 2026-12-08.

> **Chi scrive:** sessione DB (`dev/db-tid`), dal 2026-12-04. **A chi:** Tid e team DB; il §10.17.5 al team BE/FE.

## 1. Il problema, sul modello

Le linee guida dei trigger dicono: fra due guard che possono rifiutare la stessa riga parla quello col nome minore,
e **prima l'immutabilità**, poi la validità del valore nuovo; la precedenza si governa con la fase, `a05` prima di
`a10`. Se una cosa non si può cambiare, dire che il valore nuovo era sbagliato manda l'operatore a correggere la cosa
sbagliata.

I guard d'immutabilità invece stanno quasi tutti in `a10`, accanto ai guard di valore, e l'ordine fra loro lo decide
l'alfabeto della descrizione. Il lucchetto generato da LOCK_COLUMNS (`script.trgfn_lock_columns`) nasce in `a10`
dal template della regola. Due conseguenze:

* un `UPDATE` che cambia una colonna bloccata **e** sbaglia un altro valore può ricevere la frase del valore invece
  di quella del lucchetto;
* dal 2026-12-03 la chiave verso un padre che non esiste la dice la fase `a09` (automazione PADRI_ESISTENTI): un
  `UPDATE` che cambia una **FK immutabile** verso un id inesistente riceve `E_PADRE_INESISTENTE`, non il rifiuto
  d'immutabilità. La `a09` non ha creato il difetto di fase: lo ha reso visibile.

## 7. Seconda analisi critica (solo il §7.4; il resto nell'archivio)

### 7.4 D-IM-4 non è un taglio meccanico

> ⚠️ **Scritto al §11 (2026-12-08)**, funzione per funzione. Il rovescio della promo non c'è (§11.1: la catena dei
> trigger fa da precondizione); quello dei documenti interni sì, ed è Q-G4-3.

Le funzioni miste usano i rami d'immutabilità anche come **precondizioni** di quelli di valore. Due esempi:

* `vendite.trgfn_promo_articoli_guard_data_driven`: su una promo scaduta, se le colonne protette non cambiano fa
  `RETURN NEW` e **salta** i controlli `E_PROMO_RETROATTIVA`. Divisa, la metà `a10` deve sapere da sola che la promo
  è scaduta: la condizione di stato finisce scritta in due funzioni;
* `magazzino.trgfn_documento_interno_guard_transizione`: `POSTED_SOLO_DA_OPERAZIONE` si controlla solo **dopo** che
  la transizione è ammessa. Divisa, l'ordine si rovescia, e una transizione non ammessa verso `POSTED` fuori dal verbo
  riceve la frase della strada, non quella della transizione. Può essere giusto, ma è una scelta, non un effetto.

Il giro scrive per ognuna delle 8, **prima del codice**: quali `RETURN` anticipati diventano condizioni duplicate, e
se la duplicazione è una regola del 2 da estrarre (una funzione di stato condivisa). Dove la divisione costa più di
quel che vale, l'alternativa scartata da D-IM-4 (eccezione dichiarata, pgTAP della frase) si ripropone a Tid con il
caso, non in blocco.

## 10. Analisi della ripartenza (solo il §10.17.5 e il §10.17.6; il resto nell'archivio)

### 10.17 Il giro di Q-IM-DC-1 (b) (il lato DB è chiuso; resta il passo BE/FE)

#### 10.17.5 La richiesta al team BE/FE

**Chi cambia per primo: il FE**, con la chiave, prima dell'apply (`check_i18n_keys` legge la doc auto-generata). Il
resto dopo l'apply, e **DB e BE/FE si committano insieme**: finché il BE salta `COLONNA_FERMA`, la riga ferma da una
regola (ora `RIGA_FERMA`) andrebbe all'`UPDATE` e il guard rifiuterebbe il gesto col 409 (un rifiuto in più, nessuna
scrittura sbagliata).

1. **FE, la chiave nuova** in `frontend/src/locales/it.json` e `en.json`, sotto
   `vendite.ordini.data_consegna_confermata_reason`: `riga_ferma`. Testo proposto: it «La data di consegna confermata
   di questa riga è bloccata: non si cambia.», en «The confirmed delivery date of this line is locked: it cannot be
   changed.». Nessun segnaposto. ✅ **Aggiunta il 2026-12-08** col testo proposto (sessione FE del brief delle schede,
   ok Tid: il guard i18n fermava ogni commit FE). Il resto del passo resta da fare. La chiave `colonna_ferma` resta, e ora vuol dire il lock di tutta la colonna:
   valutare se il testo lo dice («La data di consegna confermata è bloccata su tutte le righe: non si cambia.»).
   ⚠️ (verifica 2026-12-07) **Una seconda chiave**, quella del gruppo saltato nel dialog: in
   `frontend/src/locales/it.json` e `en.json` (L2382) `vendite.date_consegna.saltate_motivo.colonna_ferma` («{n} con la
   data bloccata») diventa `riga_ferma` (it «{n} con la data bloccata su quella riga», en «{n} with the date locked on
   that line»): `COLONNA_FERMA` non è più un motivo di salto. Questa la legge solo il FE, e va col passo dopo l'apply.
2. **BE/FE, l'utility delle date in blocco**: i motivi da saltare diventano `RIGA_SPEDITA` e `RIGA_FERMA`;
   `COLONNA_FERMA` esce dall'insieme, e il lock vivo va all'`UPDATE`, dove lo rifiuta il trigger col 409 del gesto
   intero. Elenco chiuso dei file (cercati per `COLONNA_FERMA`, `colonna_ferma` e `_righe_date_consegna`, verifica
   2026-12-07):
   * `backend/apps/vendite/db/ordini_repository.py` L132-140: il commento e la tupla `("RIGA_SPEDITA", "COLONNA_FERMA")`
     → `("RIGA_SPEDITA", "RIGA_FERMA")`;
   * `backend/apps/vendite/api/_date_consegna_schema.py` L55: la descrizione OpenAPI di `saltate_per_motivo`
     (`COLONNA_FERMA` → `RIGA_FERMA`, la regola di riga; il lock vivo è il 409);
   * `backend/apps/vendite/tests/db/test_date_consegna_righe_db.py` (L16, L33, L317-359: il test della riga ferma si
     aspetta `{"COLONNA_FERMA": 1}`, dopo l'apply è `{"RIGA_FERMA": 1}`; più il test nuovo col lock vivo del §10.16.1);
   * `backend/apps/vendite/tests/services/test_date_consegna_righe.py` L49, L73 (`saltate_per_motivo` simulato);
   * `frontend/src/vendite/_shared/dateConsegna/DateConsegnaRigheDialog.vue` L75-76 (la mappa motivo → chiave:
     `RIGA_FERMA` → `…saltate_motivo.riga_ferma`, `COLONNA_FERMA` esce) e `DateConsegnaRigheDialog.spec.js`;
   * le pagine: `docs/it/backend/vendite/manual/api_ordini.md`, la voce `scrivi_data_consegna` di
     `docs/it/dev/backend/catalogo-building-block-backend.md` (e l'indice rigenerato), `docs/it/guide/gestione-ordini.md`
     §3.5.
3. ⚠️ **Il codice di `COLONNA_FERMA` cambia**: non è più `E_COLONNA_NON_MODIFICABILE`, è quello del trigger di lock della
   colonna (oggi nessun lock vivo sta sulla data, fatto datato). Censire i lettori che leggono il `codice` del motivo
   della data e contano su quel valore. `RIGA_FERMA` porta `E_COLONNA_NON_MODIFICABILE`, già nelle policy.
4. **Censimento**: (a) i lettori di `can_edit_data_consegna_confermata` che contano su «false quando una regola è
   accesa» (garanzia ritirata, §10.17.4); (b) ~~le chiamate del BE a `script.fn_doc_colonna_modificabile`~~: cercate in
   `backend/` e `frontend/src/` (verifica 2026-12-07), nessuna; la funzione si ritira nel `-09` (§10.17.7).
5. **Nessuna firma che il BE chiama cambia**: le check, la capability e la vista hanno la stessa firma e le stesse
   colonne.

✅ **Fatto il 2026-12-08** (sessione BE/FE, `dev/backend-tid`, da committare):

* punti 1 e 2: la chiave del gruppo saltato è `saltate_motivo.riga_ferma` (testi proposti), `colonna_ferma` del
  motivo dice ora «bloccata su tutte le righe»; la tupla è `("RIGA_SPEDITA", "RIGA_FERMA")`; schema OpenAPI, commenti
  del mixin, dialog e spec, test BE e le tre pagine allineati. Verdi: `test_date_consegna_righe_db` (10, E2E sul DB),
  `test_date_consegna_righe` (12), vitest del dialog (19), `check_i18n_keys`;
* ⚠️ **il test nuovo col lock vivo non si scrive in Django**: il lock vivo è un trigger, e l'app non fa DDL. Lo prova
  il pgTAP owner `test-data-consegna-confermata-lock-vivo-v1` (5), con gli stessi motivi da saltare; il test BE lo
  dichiara in testata;
* punto 3: nessun lettore BE/FE legge il `codice` del motivo della data. Il FE legge il `reason` (`motivoDaCodiceBlocco`,
  `labelOrCode` sulla `reason_key`); l'unico `E_COLONNA_NON_MODIFICABILE` asserito è il 409 della riga singola con una
  regola, che resta tale;
* punto 4 (a): i lettori di `can_edit_data_consegna_confermata` (`OrdiniRigheTable`, `OrdiniDrawer`,
  `useDateConsegnaRighe`, il dialog di riga, `ordini_service`, `views_ordini`) non contano su «false quando una regola è
  accesa». La tabella delle righe unisce la capability al motivo di riga della vista, che porta `RIGA_FERMA`, e
  l'utility in blocco salta la riga.
* ⚠️ **Fuori tema, trovato da `/verifica` lo stesso giorno e corretto con ok di Tid** (va nello stesso commit BE):
  l'utility in blocco mandava all'`UPDATE` anche le righe-**onere** dell'ordine, e il guard
  `E_RIGA_ONERE_DATA_CONSEGNA` rifiutava il gesto intero su ogni ordine con un onere, su tutte e due le colonne.
  Ora il repository dell'ordine dichiara le righe che portano date (`_righe_con_date_consegna`, il predicato del
  guard): gli oneri in blocco non sono né scritti né contati; sulla riga singola resta il 409. Presidi:
  `test_date_consegna_righe_db` 11 e 12 (l'11 rosso col codice di prima). Allineati catalogo BB e indice,
  `api_ordini.md`, `gestione-ordini` §3.5. Nessuna richiesta al DB.

#### 10.17.6 Per Tid: l'ordine

la chiave `riga_ferma` del FE (§10.17.5, punto 1) → migrazione di `20261207-08`, `-09`, `-10`, `-11` → pgTAP sul
runner (`test-data-consegna-confermata-lock-vivo-v1` è da owner) → doc rigenerata → il passo
BE/FE → commit insieme.

✅ **2026-12-07, com'è andata**: Tid ha applicato `-08` … `-11`, i pgTAP sono verdi sul runner, la doc è rigenerata,
e il lato DB si committa **da solo**, prima della chiave FE e del passo BE. Fino al passo BE/FE valgono le due
conseguenze dette al §10.17.5, senza scritture sbagliate:

* `check_i18n_keys` è rosso: la `reason_key` `vendite.ordini.data_consegna_confermata_reason.riga_ferma` è nella doc
  rigenerata e non in `frontend/src/locales/it.json` né `en.json`;
* l'utility delle date in blocco salta ancora `COLONNA_FERMA`: una riga ferma da una regola condizionale (ora
  `RIGA_FERMA`) va all'`UPDATE`, e il guard rifiuta il gesto intero col 409; il test BE
  `test_ordine_la_riga_ferma_dal_lucchetto_si_salta_a_parte` è rosso finché l'insieme non diventa `RIGA_SPEDITA`,
  `RIGA_FERMA`. Oggi nessuna regola condizionale sta sulla data (fatto datato), quindi nell'uso il rifiuto non si vede.

## 11. Giro 4: D-IM-4 funzione per funzione, il §7.4 scritto (analisi, sessione DB, 2026-12-08)

Corpi letti dal catalogo di dbdev (`pg_get_functiondef`), montaggi da `pg_trigger`, il 2026-12-08: la doc
auto-generata non serve da fonte per funzioni che il giro riscrive. Niente eseguito. Le funzioni sono le 8 del §6.1,
le 5 del §9.1 (quattro miste più `vendite.trgfn_ddt_righe_prelievi_guard`) e le 4 del debito «guard di valore sotto
la `a09`» (§9.1): 17.

**Brief vicini verificati** (2026-12-08, ricerca dei 17 nomi in `work-in-progress/`):
[brief-db-revisione-magazzino](../../work-in-progress/brief-db-revisione-magazzino.md) lascia esplicitamente a questo brief la divisione di
`magazzino.trgfn_documento_interno_guard_transizione` («fuori da qui»); la sua riga M11 (le pagine della matrice dei
documenti interni) si allinea nel giro che divide la funzione, e la revisione non la rifà.
[gestione-pratiche-come-procedere](../../work-in-progress/gestione-pratiche-come-procedere.md) nomina `pratiche.trgfn_workflow_definizioni_guard`
in un elenco di guard, senza proporne niente: nessun conflitto.

### 11.1 La risposta generale al §7.4: la catena dei trigger fa da precondizione

Il §7.4 temeva che dividere costringesse a scrivere due volte la condizione di stato. Sui corpi letti, quasi mai:

* **Il rifiuto interrompe la catena.** Se la metà `a03`/`a05` non solleva, la metà `a10` gira su una riga che la
  regola d'immutabilità ha già accettato, e può darlo per scontato senza ricontrollarlo. Esempio, la promo: oggi su
  una promo SCADUTA il ramo d'immutabilità fa `RETURN NEW` e salta i controlli di `E_PROMO_RETROATTIVA`; ma quei
  controlli scattano solo su una data **cambiata**, e su una promo scaduta il cambio l'ha già rifiutato la metà
  `a03`. La metà `a10` non deve sapere che la promo è scaduta.
* **Si duplica solo un salto che lascia passare la riga senza giudicarla**: un `RETURN` anticipato che vale per
  tutte e due le metà e non è una regola d'immutabilità (la riga base della mappatura delle unità, la conversione il
  cui articolo è sparito). Succede in una funzione sola, `catalogo.trgfn_uom_guard_storia`.
* **Il resto della copia è colla**: l'etichetta della riga per la frase (il codice del BA del cliente, il nome della
  conversione). Non è una regola, e due letture non divergono in un modo che cambia l'esito.

Da qui il criterio della forma (Q-G4-1): **due funzioni**, quando le metà non condividono un salto; **una funzione
con due montaggi** quando lo condividono (argomento `immutabile` | `valore`, come il default in due passaggi di
`linee-guida-trigger`) oppure quando i rami sono già divisi per evento (basta montarla due volte con eventi diversi).

Tre funzioni non si dividono affatto, perché il ramo «non si tocca» **ha già una sede**:

* nel lucchetto di colonna (`automazione-db` §4.1: «una FK di appartenenza che non può cambiare si dichiara qui,
  non in un ramo del guard»; con D-IM-2-bis LOCK_COLUMNS è la sede di «immutabile sempre»): la struttura del legame
  della distinta, la riga e il componente di un prelievo;
* in un guard `a05` già vivo, che dice la stessa regola con lo stesso codice: l'origine di una versione di
  template pubblicata.

### 11.2 Funzione per funzione

Per ognuna: i rami, la fase del ramo «non si tocca» (criterio di D-IM-1-bis: un verbo o uno stato riapre la
colonna? No → `a03`; sì, o la regola dice la strada → `a05`), la forma, le condizioni duplicate, che cosa cambia
per chi scrive.

**1. `anagrafiche.trgfn_clienti_guard_stato_date`** (`a10`, `INSERT`/`UPDATE`).

* Rami: «non si nasce annullati», il grafo delle transizioni, la data che lo stato pretende, la chiusura non prima
  dell'attivazione (valore); «da chiuso la data di chiusura non cambia» (`E_CLIENTE_DATA_CHIUSURA_IMMUTABILE`).
* Fase `a03`: dagli stati chiusi (CH, CM, CW, CF) il grafo porta solo a CF, che è chiuso. Il grafo è un seed di
  `80_data` (`20261014-09`), non una tabella del pannello: è contratto, non contenuto.
* Forma: due funzioni. Nasce `anagrafiche.trgfn_clienti_guard_data_chiusura_ferma`, `a03`, `BEFORE UPDATE OF
  data_chiusura`; la funzione di oggi perde il ramo e resta `a10`.
* ⭐ **Regola del 2**: l'elenco degli stati chiusi è scritto due volte nella funzione e una in
  `dbops.fn_pgtap_crea_cliente`; divisa, la funzione lo porterebbe in due funzioni. Si estrae
  `anagrafiche.fn_stati_cliente_chiusi()`, accanto a `anagrafiche.fn_stati_cliente_fornitura()`, e le copie si
  ritirano nello stesso giro.
* Colla: il codice del BA per la frase, letto da tutte e due.
* Per chi scrive: su un cliente chiuso, un `UPDATE` che cambia la data di chiusura e chiede una transizione non
  ammessa riceve la frase della data, non quella del grafo; uno che punta lo stato a un id inesistente riceve
  ancora la frase della data, non `E_PADRE_INESISTENTE`.

**2. `anagrafiche.trgfn_conti_legami_guard_predefinito`** (`a12`) — ⚠️ **non è mista**, il §6.1 la contava male.
`E_CONTO_PREDEFINITO_BLOCCATO` confronta due valori di `NEW` (`predefinito`, `bloccato`) e non guarda `OLD`: è la
coerenza del valore nuovo, gemella del `CHECK chk_*_predefinito_non_bloccato`. Esce dal giro. Il suo `a12` era stato
scelto per parlare dopo il lucchetto quando questo era `a10`. Oggi il lucchetto è `a03` e `a10` basterebbe, ma non è
un difetto: resta.

**3. `catalogo.trgfn_articoli_componenti_block_modifica_struttura`** (`a10`, `UPDATE OF` struttura e `valido_al`,
`DELETE`).

* Rami: il `DELETE` sempre e la struttura sempre (`E_BOM_MODIFICA_VIETATA`); «il legame finito non cambia fine»
  (`E_BOM_LEGAME_CHIUSO`); la chiusura retroattiva, ciò che la chiusura vieta, l'avviso dei prezzi (valore).
* Forma, in tre pezzi:
  * le sei colonne di struttura (`prodotto_id`, `componente_id`, `coeff_qta`, `obbligatorio`,
    `esposizione_in_fattura`, `valido_dal`) passano nel registro di LOCK_COLUMNS, col loro codice (Q-G4-4). È ciò
    che le conversioni di unità fanno già: le loro colonne di struttura le blocca il lucchetto, e
    `catalogo.trgfn_uom_guard_storia` lo dice nel suo commento. Guadagno: il form le vede ferme
    (`dbops.vw_non_editable_fields`), oggi no;
  * il `DELETE` sempre: `script.trgfn_prevent_modification_generic`, il building block «rifiuta sempre», montato
    `BEFORE DELETE` in `a03` con `E_BOM_MODIFICA_VIETATA`, come per E6;
  * `E_BOM_LEGAME_CHIUSO`, `a03`: il tempo non torna indietro, e `script.fn_data_operativa` è il giorno vero nel fuso
    dell'azienda. Perde la precondizione `NEW.valido_al >= NEW.valido_dal`: oggi, su un legame chiuso, una fine nuova
    prima dell'inizio riceve la frase del periodo; dopo riceve «il legame è finito», cioè prima l'immutabilità;
  * il resto resta `a10`. La funzione cambia nome, perché il nome di oggi direbbe il contrario di quello che fa: da
    `block_modifica_struttura` a una funzione che giudica la chiusura.
* ⭐ **Regola del 2, trovata qui** (Q-G4-2): «una storia datata si chiude solo da ieri in avanti, e una chiusa non
  cambia più fine» è scritta due volte con lo stesso significato. Nel legame della distinta è scritta sul posto
  (`OLD.valido_al < oggi`, minimo `oggi - 1`). Nelle conversioni di unità la dice `catalogo.fn_uom_conversione_capability`
  (`chiudibile` = fine assente o non passata, `data_min_chiusura` = il maggiore fra inizio e ieri). Il giro riscrive
  tutte e due: è il momento di estrarla.

**4. `documenti.trgfn_template_documenti_versioni_guard_derivata_da`** (`a10`) — ⚠️ **il ramo d'immutabilità è una
copia**.

* `E_DOCUMENTI_VERSIONE_PUBBLICATA_IMMUTABILE` su `derivata_da_versione_id` fuori bozza lo dice già, con lo **stesso
  codice**, `documenti.trgfn_template_documenti_versioni_protect_pubblicata`, in `a05`. Fuori bozza (PUBBLICATA,
  OBSOLETA) quella rifiuta ogni `UPDATE`, tranne la chiusura della versione precedente fatta dal verbo
  (PUBBLICATA → OBSOLETA, a porta aperta). Il confronto delle colonne di quella eccezione non elenca
  `derivata_da_versione_id`. La copia copre solo quel buco.
* Forma: `derivata_da_versione_id` entra nell'elenco della regola 3 di `protect_pubblicata`, il ramo si toglie, e
  `guard_derivata_da` resta `a10`, di solo valore. Nessuna funzione nuova, nessun cambio di frase fuori dal verbo.
* Il `RETURN` anticipato «nessuna delle due colonne cambia» è un salto del ramo di valore, e resta lì.
* Vicino, da dire (Q-G4-7): anche la regola 2 (BOZZA → PUBBLICATA dal verbo) non elenca `derivata_da_versione_id`,
  quindi la pubblicazione può cambiare l'origine. Oggi è ammesso, e il giro non lo cambia.

**5. `magazzino.trgfn_documento_interno_guard_transizione`** (`a10`, ×3: inventari, rettifiche, trasferimenti).

* Rami: il `DELETE` solo in DRAFT, la porta POSTED (solo l'operazione, dentro un verbo); la matrice delle transizioni
  (valore).
* Fase `a05` per tutti e due: da CONFIRM si torna in DRAFT (`magazzino.fn_documento_interno_transizioni`), e la porta è
  una regola di strada.
* Forma: due funzioni. Nasce una funzione `a05` con il `DELETE` e la porta, montata `BEFORE DELETE OR UPDATE OF
  <stato>` con gli stessi due argomenti. Quella di oggi resta `a10` con la sola matrice, `BEFORE UPDATE OF <stato>`.
  Nessuna condizione duplicata: la porta non dipende dalla matrice.
* ⚠️ **L'ordine si rovescia** (il caso del §7.4, Q-G4-3). DRAFT → POSTED scritto dall'app: oggi «transizione non
  ammessa», domani «POSTED solo dall'operazione». È la regola (la strada prima del valore). L'operatore che va
  all'operazione da DRAFT riceve il rifiuto dell'operazione, che dice lo stato che serve: è un passo corto, non un
  giro a vuoto, e da DRAFT POSTED non si raggiunge in nessun caso senza l'operazione.

**6. `pagamenti.trgfn_sistemazioni_guard_transizione`** (`a15`, `INSERT`/`UPDATE`).

* Rami: «l'atto terminale non si modifica», con il varco RIPORTO e il rifiuto che indica la distinta
  (`E_SISTEMAZIONE_IMMUTABILE`, `E_SISTEMAZIONE_ANNULLO_NON_AMMESSO`); «nasce in BOZZA», le transizioni da BOZZA
  (valore).
* Fase `a05`: CONFERMATA → ANNULLATA è un varco, cioè una strada.
* Forma: due funzioni. Nasce `pagamenti.trgfn_sistemazioni_guard_atto_terminale`, `a05`, `BEFORE UPDATE`. La funzione
  di oggi resta col valore e passa da `a15` (che la norma dà alle derivazioni) ad `a10`. Dentro `a10` l'ordine coi due
  guard del perimetro non cambia (`guard_scope_…` < `guard_transizione`).
* Nessuna condizione duplicata: se il varco è passato, `NEW.stato` è ANNULLATA, e il controllo delle transizioni da
  BOZZA è falso da sé.
* Controllo del §6.2: fra `a05` e `a15` nessun `BEFORE` assegna una colonna che il varco confronta; audit e `tx_id`
  stanno dopo e sono fuori dal confronto (`script.fn_colonne_fuori_confronto`).
* Per chi scrive: su un atto terminale il rifiuto d'immutabilità parla prima dei due guard del perimetro.
* Fuori dal giro: `trg_sistemazioni_a20_guard_dati_ins_upd` è un guard di valore anche lui nella zona delle
  derivazioni. Non è misto: resta.

**7. `pratiche.trgfn_workflow_definizioni_guard`** (`a10`, `UPDATE OF` stato e intestazione).

* Rami: le transizioni (valore); l'intestazione fuori da BOZZA (`E_DEFINIZIONE_PUBBLICATA_IMMUTABILE`).
* Fase `a03`: BOZZA → PUBBLICATA → RITIRATA, senza ritorno, scritto nella funzione stessa. È lo stesso criterio che ha
  messo in `a03` `pratiche.trgfn_template_flussi_guard_immutabile` (giro 2).
* Forma: due funzioni; nasce `pratiche.trgfn_workflow_definizioni_guard_intestazione_ferma`, `a03`, `BEFORE UPDATE OF`
  le cinque colonne.
* Difetto di oggi che il giro chiude: la tabella ha la `a09`, e su una definizione pubblicata un cambio di
  `tipo_prestazione_id` o `emittente_fiscale_id` verso un id inesistente riceve `E_PADRE_INESISTENTE`.

**8. `vendite.trgfn_promo_articoli_guard_data_driven`** (`a10`, `INSERT`/`UPDATE`).

* Rami: SCADUTA (nessuna colonna di dominio cambia) e INIZIATA (solo descrizione, fine, `meta`): immutabilità
  (`E_PROMO_SCADUTA_IMMUTABILE`, `E_PROMO_INIZIATA_CAMPI_RISTRETTI`); `E_PROMO_RETROATTIVA` all'`INSERT` e sulle due date
  (valore).
* Fase `a03`: lo stato è derivato dalle date contro il giorno vero; una promo iniziata non torna futura.
* Forma: due funzioni; nasce una funzione `a03`, `BEFORE UPDATE`. La metà `a10` si riduce a: all'`INSERT` l'inizio nel
  futuro; in modifica, un inizio **cambiato** non nel passato e una fine **cambiata** non nel passato. Non serve sapere
  lo stato (§11.1): l'inizio cambia solo se la promo è futura, la fine solo se non è scaduta, e il resto l'ha già
  rifiutato la metà `a03`.
* Si perde solo il dettaglio `op` del log (`UPDATE/INIZIATA`, `UPDATE/FUTURA`): diventa `UPDATE`. Il codice confrontato
  su SCADUTA è già normalizzato dall'`a01` del maiuscolo.

**9. `catalogo.trgfn_articoli_guard_flags_struttura_bom_attiva`** (`a10`, `UPDATE OF` tre flag).

* Rami: `is_composito`/`requires_serial` fermi se l'articolo è padre di una distinta in vigore o futura,
  `is_solo_componente` fermo se è componente di una distinta in vigore (immutabilità); «un componente non diventa
  composito» (valore, §9.1).
* Fase `a05`: la distinta si chiude, e il flag torna libero.
* Forma: due funzioni; nasce una funzione `a05` coi due rami. Ordina prima di
  `trg_articoli_a05_guard_struttura_se_usato_upd` («flags» < «struttura»), e quella guarda le stesse tre colonne
  (`catalogo.fn_articolo_colonne_struttura`) con un altro «uso», i documenti, e con una porta di correzione. Le due
  restano separate: unirle darebbe la porta di correzione anche alla distinta, che è un cambio di modello e il giro non
  lo propone.
* ⚠️ Difetto di oggi (Q-G4-5): i due rami sollevano `E_BOM_MODIFICA_VIETATA`, la cui frase parla di «campi di struttura
  o eliminazione di righe» della distinta. Su un flag dell'articolo dice la cosa sbagliata. Il ramo diviso prende un
  codice suo.

**10. `catalogo.trgfn_uom_guard_storia`** (`a10`, ×2: mappatura dell'articolo, conversioni).

* Rami: spegnere o cancellare una riga con giorni passati (`E_UOM_STORIA_IN_VIGORE`), la fine di una riga chiusa
  (`E_UOM_STORIA_CHIUSA`): immutabilità; la chiusura retroattiva (valore).
* Fase `a03`: il tempo, come al punto 3.
* Forma: **una funzione, due montaggi** (Q-G4-1). Le due metà condividono due salti che non sono regole: la riga base
  della mappatura (la giudica `catalogo.trgfn_articoli_uom_operativa_guard_base`) e la conversione il cui articolo o
  unità non c'è più (la cancellazione in cascata). Divise, quei salti sarebbero scritti due volte. Argomento
  `immutabile` in `a03` (`BEFORE DELETE OR UPDATE OF attivo, valido_al`), `valore` in `a10` (`BEFORE UPDATE OF
  valido_al`); senza argomento, o con uno diverso, `E_TRIGGER_ARGOMENTI_INVALIDI`.
* `E_UOM_STORIA_CHIUSA` perde la precondizione del periodo, come al punto 3.
* Con Q-G4-2 la capability è quella condivisa con la distinta.

**11. `catalogo.trgfn_articoli_uom_operativa_guard_base`** (`a10`, `INSERT`/`UPDATE OF`/`DELETE`).

* Rami: in modifica e in cancellazione la riga base non si sposta, non smette di essere la base, non si spegne, non si
  toglie (immutabilità); all'`INSERT`, la riga base sta sull'unità dell'articolo e nasce accesa (valore, §9.1).
* Fase `a03`: la riga base segue l'articolo, e nessuno stato la riapre.
* Forma: **la stessa funzione, montata due volte per evento**: `a03` `BEFORE UPDATE OF … OR DELETE`, `a10` `BEFORE
  INSERT`. I rami sono già divisi su `TG_OP`, quindi il corpo non cambia.
* ⚠️ All'`INSERT` la frase di `E_UOM_RIGA_BASE_IMMUTABILE` («non si cambia, non si spegne e non si toglie») non dice
  il motivo, cioè che la riga nasce sull'unità sbagliata o spenta (Q-G4-5): il montaggio `a10` prende un codice suo.

**12. `anagrafiche.trgfn_identita_digitali_guard_revoca`** (`a10`, `INSERT`/`UPDATE`/`DELETE`).

* Rami: il segno della revoca si scrive solo dai verbi; una veste revocata non si cancella e non cambia quaterna fuori
  dal verbo (`E_VESTE_REVOCA_SOLO_DAL_VERBO`): strada; nessuna veste accesa sulla quaterna di una revocata
  (`E_VESTE_REVOCATA`): coerenza del valore.
* Fase `a05`: regola del proprietario.
* Forma: due funzioni. Nasce una funzione `a05` coi rami della strada; la funzione di oggi tiene `E_VESTE_REVOCATA` in
  `a10`. Il ramo di valore non legge `script.fn_is_proprietario_tabella`: nessuna condizione duplicata.
* Per chi scrive: oggi sulla tabella non c'è niente sotto la `a09`, e una scrittura diretta del segno con le date
  sbagliate riceve la frase delle date (`a10_date_validita` < `a10_guard_revoca`). Domani riceve «solo dal verbo».
* Il lotto L6 dell'area clienti, che teneva fermo il giro 4 (§10.7), è committato dal 2026-12-06.

**13. `vendite.trgfn_ddt_righe_prelievi_guard`** (`a05`, `INSERT`/`UPDATE`/`DELETE`).

* Rami: «un prelievo non cambia riga né componente» (immutabilità); la regola del kit (valore, oggi **sotto** la
  `a09`).
* Forma: `ddt_riga_id` e `ddt_riga_componente_id` sono FK di appartenenza, quindi vanno nel registro di LOCK_COLUMNS
  (Q-G4-4), con un codice che porta la colonna nella frase (`E_DDT_PRELIEVO_INCOERENTE` aspetta riga e motivo, e non
  si presta). La funzione perde il ramo e passa ad `a10`. Il `RETURN` anticipato «la riga non si vede» (cascata, RLS)
  resta al solo ramo di valore. Bene così: l'immutabilità non dipende più dal vedere la riga.
* Per chi scrive: su una bolla fuori bozza il cambio di riga riceve «non si cambia» dal lucchetto (`a03`), prima di
  «fuori bozza» (`a05_doc_bozza`), come vuole D-IM-3. La regola del kit parla dopo la `a09`.

**Il debito «guard di valore sotto la `a09`»** (§9.1): quattro guard di valore, non misti.

**14. `anagrafiche.trgfn_dati_societari_guard_tipo_soggetto`** (`a05`, `INSERT`).

* Giudica se la natura del soggetto ammette i dati societari: è un valore, quindi va in `a10`.
* Il suo commento e la nota `_dati-societari` vogliono che parli «per primo, prima della forma e del canale». Dentro
  `a10` lo fa la descrizione: un nome che ordina prima di `guard_canale_fe` (per esempio
  `a10_guard_ammessi_dal_tipo_soggetto`), con un pgTAP sulla frase.
* Il ramo `E_DATI_SOCIETARI_SOGGETTO_NON_TROVATO`, dopo la `a09`, scatta solo se chi scrive non vede il soggetto
  (RLS). Resta.

**15, 16, 17. `config.trgfn_parameters_guard_tipo_valore`** (`a07`), **`config.trgfn_parameter_overrides_guard_tipo_valore`**
(`a07`), **`config.trgfn_parameter_overrides_guard_ammette_override`** (`a05`).

* Valore tutti e tre, quindi `a10`.
* Su `config.parameters` non c'è una `a09` (nessun padre): lì nessun difetto, solo la fase.
* ⚠️ In `a10` l'alfabeto metterebbe `fk_surrogate_dispatch` (il valore esiste nella tabella che il codice indica) prima
  della forma del valore. Oggi la forma parla prima, ma nessun commento dice se è voluto (Q-G4-6). La proposta tiene la
  forma prima: `fk_surrogate_dispatch` passa ad `a12` sulle due tabelle. Sugli override l'ordine diventa
  `a09` → `guard_ammette_override` → `guard_emittente_scope` → `guard_tipo_valore` → `a12` dispatch: il perimetro
  ora parla prima della forma, tutti e due giudizi di valore.

### 11.3 Che cosa nasce e che cosa cambia nome (per il range)

| # | Funzione | Che cosa cambia |
| --- | --- | --- |
| 1 | stati del cliente | funzione `a03` nuova; `fn_stati_cliente_chiusi` nuova, tre copie ritirate |
| 3 | legame della distinta | 6 righe LOCK_COLUMNS; `prevent_modification_generic` sul `DELETE`; funzione `a03` del legame chiuso; la funzione di valore rinominata; Q-G4-2: la capability condivisa |
| 4 | origine della versione | `protect_pubblicata` riscritta (una colonna nell'elenco); `guard_derivata_da` senza il ramo |
| 5 | documenti interni | funzione `a05` nuova (×3 montaggi); la funzione di oggi senza `DELETE` |
| 6 | sistemazioni | funzione `a05` nuova; la funzione di oggi da `a15` ad `a10` |
| 7 | definizioni di workflow | funzione `a03` nuova |
| 8 | promo | funzione `a03` nuova; la metà di valore riscritta |
| 9 | flag di struttura | funzione `a05` nuova, codice nuovo |
| 10 | storia delle unità | una funzione, due montaggi per tabella (argomento) |
| 11 | riga base delle unità | due montaggi per evento; codice nuovo per l'`INSERT` |
| 12 | vesti revocate | funzione `a05` nuova |
| 13 | prelievi | 2 righe LOCK_COLUMNS, codice nuovo; la funzione in `a10` |
| 14 | dati societari | rinomina in `a10` |
| 15-17 | parametri | rinomina in `a10` (tre); `fk_surrogate_dispatch` in `a12` (due) |

In più: i messaggi dei codici nuovi (CSV di `codici_errore` e `messaggi_errore`), il presidio
`dbops/test-immutabilita-parla-per-prima-v1` (gli elenchi dei test 5 e 6 per funzione; per le funzioni a due montaggi,
l'argomento o l'evento, come il test 8), i pgTAP che nominano i trigger o asseriscono la frase (28 file, cercati per
nome il 2026-12-08), le pagine `manual/`.

### 11.4 Garanzie ritirate

* **La struttura del legame della distinta e la riga di un prelievo acquistano la porta di manutenzione di
  LOCK_COLUMNS** (`zeroerp.allow_lock_columns_override`), se Q-G4-4 è (a). Oggi il guard scritto a mano non ha porte:
  «non cambia, nemmeno dalla manutenzione»; domani «non cambia, salvo la porta». È lo stesso passo di D-IM-2-bis
  (§7.5). Lettori lato DB che contano sulla proprietà, da censire nel giro: chi ricopia `coeff_qta`,
  `obbligatorio`, `esposizione_in_fattura` dal legame (le righe componenti dei documenti, i prezzi bundle del legame),
  e chi legge il prelievo per riga (lo scarico di magazzino della bolla). Lato BE/FE: §11.6.
  ✅ **Censito il 2026-12-08 (§11.11)**: i lettori della distinta prendono una fotografia, quelli del prelievo lavorano
  fuori bozza, dove la `a05` lo ferma senza porta. In più `is_base` della riga base (Q-G4-10 a): dalla porta un
  articolo può restare senza base, ed è dichiarato.
* Nessun'altra. Le precondizioni tolte ai punti 3 e 10 allargano un rifiuto, non lo tolgono. La divisione cambia
  **quale** frase si legge, non **se** la scrittura passa: l'insieme dei rifiuti di ogni tabella resta lo stesso,
  tranne le aggiunte dette (punto 4, nessuna; punti 3 e 10, il legame chiuso con una fine prima dell'inizio).

### 11.5 Le guide, con l'esito

`scripts/guide_coinvolte.py --oggetti` sulle 17 funzioni, 2026-12-08:

| Guida o nota | Esito |
| --- | --- |
| `generazione-cliente` (lo schema dei `BEFORE`, la tabella dei trigger) | **indietro** dopo il giro: `guard_stato_date` descrive quattro regole in un trigger, diventano due trigger. Si aggiorna nel giro |
| `gestione-delle-istanze-utility` («Vedi anche») | **indietro**, minore: il «Vedi anche» prende la funzione nuova |
| `risorse-umane-e-accessi` (§La revoca, tabella dei trigger) | **indietro** dopo il giro: la riga di `guard_revoca` si divide in due |
| `architettura-permessi-e-autorizzazioni` («Vedi anche», la porta della registrazione) | **indietro** dopo il giro: la porta passa alla funzione `a05` nuova |
| `configurazione-e-gestione-parametri` | **coerente**: nomina le funzioni e cosa giudicano, non le fasi |
| `gestione-conti-bancari` | **coerente**: il predefinito esce dal giro |
| nota `anagrafiche/_dati-societari` | **indietro**: dice «fase `a05`»; la regola («per primo, prima della forma e del canale») resta vera in `a10` |
| `linee-guida-trigger` §«La fase» | **indietro** se Q-G4-1 è sì: «una funzione, due montaggi» oggi è scritto per il default; si allarga al guard le cui metà condividono un salto |
| `automazione-db` §4.1 | **coerente**: il giro la applica (le FK di appartenenza nel registro) |

**Orfani** (nessuna guida li nomina): le funzioni di distinta, unità di misura, promo, origine della versione di
template, sistemazioni, definizioni di workflow, prelievi. Distinta, unità di misura e promo sono concetti del dominio
`catalogo`/`vendite` senza una guida: è un segnale, e decide Tid se e dove scriverla. Il giro non la scrive.

### 11.6 La richiesta che andrà al team BE/FE (dopo il giro)

Non cambia nessuna firma che il BE chiama. Cambiano i nomi di trigger e funzioni che finiscono nel log
(`function_name`), alcune frasi (l'ordine, §11.2), tre codici nuovi (Q-G4-5) e un codice di lucchetto (Q-G4-4), e la
vista `dbops.vw_non_editable_fields`, che prende la struttura del legame della distinta e la riga del prelievo.

La richiesta: **«censisci chi legge il nome di queste funzioni o dei loro trigger, chi conta sulla frase o sul codice
di un rifiuto che il giro sposta, e chi legge `vw_non_editable_fields` per la distinta e per i prelievi»**. File già
noti (ricerca per nome il 2026-12-08, non letti): `backend/apps/core/services/error_policies_generated.py`,
`error_ui_overrides.py`, `apps/catalogo/db/catalogo_repository.py`, `catalogo_uom_repository.py`,
`apps/magazzino/db/famiglie.py`, `apps/vendite/services/promo_articoli_service.py`, i test in
`apps/catalogo/tests/db/` (3), `apps/pratiche/tests/db/test_ha_ba_attivo_db.py`,
`apps/vendite/tests/services/test_promo_articoli_service.py`, due smoke di `backend/scripts/tests/`,
`frontend/src/catalogo/components/ArticoloUomForm.vue`, `frontend/src/core/utils/senzaCampiFermi.js`. L'elenco è un
punto di partenza, non un confine.

**Consolidata dopo il giro 4b (2026-12-08):**

* **La vista della distinta** (`vw_articoli_componenti_dettaglio`): un legame con la fine futura ora è chiudibile,
  e `ArticoloBomDrawer` mostrerà «chiudi» anche lì (la data minima e quella proposta vengono dalla regola).
* **Quattro codici nuovi**, da gestire e da coprire con un ripiego in `error_messages_fallback.py`, che è scritto
  a mano: `E_ARTICOLO_FLAG_FERMO_DALLA_DISTINTA`, `E_UOM_RIGA_BASE_NASCITA_ERRATA`,
  `E_DDT_PRELIEVO_RIGA_IMMUTABILE`, `E_UOM_IS_BASE_IMMUTABILE`. Dopo l'apply: `manage.py genera_error_policies`.
* **I nomi nel log** (`function_name`): `trgfn_articoli_componenti_block_modifica_struttura` non c'è più. Le
  funzioni nuove sono `…_guard_legame_chiuso`, `…_guard_chiusura`, `trgfn_uom_guard_chiusura` e
  `…_guard_base_ferma`; i trigger dei parametri, dei dati societari e delle conversioni hanno cambiato nome.
* **`vw_non_editable_fields`** prende la struttura del legame della distinta (6 colonne), la riga del prelievo
  (2 colonne) e `is_base` della mappatura.
* Il censimento si fa sui file del paragrafo, più `error_messages_fallback.py` e `ArticoloBomDrawer.vue`.

**Esito del team BE/FE (sessione BE/FE, `dev/backend-tid`, 2026-12-08, da committare).** Branch allineato a
`ac01b9a9d` (#390); prerequisiti verificati su dbdev (`-49`, `-50` applicati, i 4 codici nel catalogo).

* **Rotto all'arrivo**: `test_il_file_generato_e_allineato_al_catalogo`, rosso appena git e dbdev hanno coinciso.
  `genera_error_policies` rifatto (i 4 codici e le note del giro 4a; `--check` pulito), e i 4 ripieghi senza
  segnaposto in `error_messages_fallback.py`, accanto ai loro vicini. Verdi i test delle policy (29) e, sul DB vero,
  i test di catalogo, unità di misura e prelievi (208).
* **Nomi nel log** (`function_name`): nessun lettore BE/FE.
* **Codici spostati**: i test BE che li asseriscono (`test_uom_storia_db`, `test_vincoli_catalogo_db`) restano verdi;
  i due smoke del catalogo asseriscono codici che non cambiano. Corretti i due commenti indietro
  (`smoke-test-catalogo-phase3.sh`, la funzione ritirata dal `-37`; `smoke-test-catalogo-crud.sh`, la riga base
  ferma ora la dice `…_guard_base_ferma`).
* **`vw_articoli_componenti_dettaglio`**: stesse colonne. `puo_chiudersi` vero anche su una fine futura:
  `ArticoloBomDrawer` segue la vista e offre «Chiudi» anche lì, come dice `distinta-dei-kit` §4.2. Nessun cambio.
* **`vw_non_editable_fields` e la garanzia ritirata (§11.4)**: nessun lettore BE/FE dipende dal «non cambia mai».
  Il form del legame si apre tutto in sola lettura e non legge i campi fermi; il BE non sposta un prelievo
  (`UPDATE_KEYS_PRELIEVO` non ha la riga né il componente); `is_base` non lo scrive nessuno
  (`ArticoloUomForm`); nessuno apre `zeroerp.allow_lock_columns_override`.
* **Guide**: `distinta-dei-kit` §6 diceva che il form legge i campi fermi dal registro: **indietro** sul
  meccanismo (il form è tutto in sola lettura), corretta. `unita-di-misura` coerente: `ArticoloUomForm` toglie dal
  payload i campi fermi (`senzaCampiFermi`).
* **Pagine API** (dopo `/verifica`, 2026-12-08), confrontate col catalogo di dbdev: `api_catalogo` (la chiusura del
  legame anche con la fine futura e la sua sede; i flag fermi sotto una distinta, coi due codici; i quattro codici
  della riga base dietro l'API; i `non_editable_fields` veri della mappatura, `is_base` compreso; il lucchetto della
  struttura del legame) e `api_ddt` (la voce del prelievo non cambia: `E_DDT_PRELIEVO_RIGA_IMMUTABILE`).

### 11.7 Le decisioni prima del codice

* **Q-G4-1, la forma della divisione.** Due funzioni di norma; una funzione con due montaggi quando le metà
  condividono un salto che non è una regola (`uom_guard_storia`, con argomento) o quando i rami sono già divisi per
  evento (`uom_operativa_guard_base`). La norma (`linee-guida-trigger`) si allarga a questo caso. **Proposta: sì.**
* **Q-G4-2, la storia datata in una sede.** (a) Si estrae nel giro la capability della chiusura di una storia datata,
  letta dal legame della distinta e dalle conversioni di unità; `catalogo.fn_uom_conversione_capability` la chiama o si
  ritira, e la copia scritta nel guard della distinta si ritira. (b) Resta debito, con un rimando nel registro.
  **Proposta: (a)**: alla seconda copia si estrae, e il giro riscrive già tutte e due.
* **Q-G4-3, documenti interni: la strada prima della matrice.** (a) Si accetta il rovescio del punto 5, e un pgTAP
  asserisce la frase. (b) La porta POSTED resta nella funzione della matrice, come eccezione dichiarata.
  **Proposta: (a)**.
* **Q-G4-4, LOCK_COLUMNS per le colonne «sempre» del legame della distinta e del prelievo.** (a) Nel registro, con la
  porta di manutenzione (garanzia ritirata, §11.4), come D-IM-2-bis per le testate. (b) Un guard `a03` scritto a mano,
  senza porta e senza che il form le veda. **Proposta: (a)**: è la sede che `automazione-db` §4.1 dà alle FK di
  appartenenza, e il form smette di mostrarle modificabili.
* **Q-G4-5, tre codici dove la frase di oggi dice la cosa sbagliata.** Il flag dell'articolo in una distinta (oggi
  `E_BOM_MODIFICA_VIETATA`), la riga base nata sull'unità sbagliata (oggi `E_UOM_RIGA_BASE_IMMUTABILE`), il prelievo
  che cambia riga (oggi `E_DDT_PRELIEVO_INCOERENTE`, che non si presta al lucchetto). **Proposta: sì**, nel giro,
  perché il giro riscrive già quei rami.
* **Q-G4-6, parametri: la forma prima del valore che esiste.** (a) `fk_surrogate_dispatch` in `a12`, così la forma
  continua a parlare prima; (b) l'alfabeto di `a10`, e l'esistenza parla prima della forma. **Proposta: (a)**: un
  valore che non ha la forma del tipo non è un codice da cercare.
* **Q-G4-7, la pubblicazione può cambiare l'origine della versione** (punto 4). (a) Resta com'è: il giro non la
  tocca. (b) `derivata_da_versione_id` entra anche nell'elenco della regola 2 di `protect_pubblicata`. **Proposta:
  (a)**: è la bozza che si pubblica, non una versione pubblicata che cambia; non è il tema del brief.
* **Q-G4-8, due giri invece di uno**, come D-IM-5. Giro 4a, le divisioni senza registro: 1, 4, 5, 6, 7, 8, 11, 12.
  Giro 4b, il registro e la capability: 3, 9, 10, 13, più il debito sotto la `a09` (14-17). Ognuno chiudibile da
  solo, con la sua `/verifica-db`. **Proposta: sì.**

### 11.8 Il piano (parte col via e il range)

- [x] 2026-12-08 Il §7.4 scritto: i rami, le fasi, le condizioni duplicate, la forma (§11.1, §11.2)
- [x] 2026-12-08 L'analisi critica del §11 (§11.9): C1 … C7, Q-G4-9 … Q-G4-13
- [x] 2026-12-08 Tid: Q-G4-1 … Q-G4-13 come proposte; il via e il range del giro 4a (`20261207-12` … `-32`)
- [x] 2026-12-08 Giro 4a: le funzioni nuove e quelle ridotte, `fn_stati_cliente_chiusi`, `protect_pubblicata`, il
      seed delle note, il presidio, i pgTAP sulla frase, guide e pagine; prova sullo scratch (§11.10)
- [x] 2026-12-08 Giro 4a: `/verifica-db` in una sessione nuova (§11.10, «La verifica»)
- [x] 2026-12-08 Giro 4a: Tid applica `-12` … `-27`; pgTAP verdi sul runner; doc auto-generata
- [x] 2026-12-08 Giro 4a, dopo l'apply: le pagine `manual/` delle sette funzioni nuove, dal loro `COMMENT` (V3)
- [x] 2026-12-08 Giro 4a: V5, la regola del tempo della promo in una sede sola (`-28` … `-31`,
      `test-promo-vincoli-temporali-v1`, la pagina `manual/` della regola); prova sullo scratch
- [x] 2026-12-08 Giro 4a: Tid applica `-28` … `-31`; pgTAP verdi sul runner; doc auto-generata; commit
- [x] 2026-12-08 Giro 4a: `manage.py genera_error_policies` (sessione BE/FE, insieme al 4b; da committare)
- [x] 2026-12-08 Giro 4b: il registro (Q-G4-4) e il censimento della garanzia ritirata, la capability condivisa
      (Q-G4-2), le divisioni del catalogo, il debito sotto la `a09`; prova sullo scratch (§11.11)
- [x] 2026-12-08 Giro 4b: Tid applica `-32` … `-49` (dbdev e scratch) e il `-50` (dbdev); doc auto-generata; commit
- [x] 2026-12-08 Giro 4b: il `-50` sullo scratch (letto da `databasechangelog`)
- [x] 2026-12-08 Giro 4b: `db-ci-apply`; pgTAP verdi sul runner (`genera_error_policies` committato `1d49198ea`)
- [x] 2026-12-08 Giro 4b: la costruzione da zero, sullo scratch rifatto da zero con la suite intera (Tid). La CI di
      GitHub si fermava al pre-commit, `check-i18n-keys` dell'area clienti
- [x] 2026-12-08 Archiviazione in `work-done/2026/`, i debiti del §12 nel registro dei residui
- [x] 2026-12-08 Giro 4b: `/verifica-db` in una sessione nuova, prima dell'apply (§11.11, «La verifica»)
- [x] 2026-12-08 La richiesta al team BE/FE (§11.6), consolidata dopo ciascun giro (esito al §11.6; da committare)

### 11.9 Analisi critica del §11 (sessione DB, 2026-12-08)

Riletti i 17 corpi, `protect_pubblicata`, `catalogo.fn_uom_conversione_capability`, `script.trgfn_lock_columns`,
i `BEFORE` delle 15 tabelle e `dbops.lock_columns_conditional` sul catalogo di dbdev, il 2026-12-08.
`scripts/guide_coinvolte.py` rilanciato sugli oggetti che il §11 non elencava (`dbops.lock_columns_conditional`,
`catalogo.fn_uom_conversione_capability`, `protect_pubblicata`, `config.stati_cliente`,
`anagrafiche.fn_stati_cliente_fornitura`, `script.trgfn_lock_columns`): esiti nella tabella in fondo. L'impianto del
§11 regge (§11.1 è giusto: il rifiuto interrompe la catena). Sei punti lo correggono, uno lo allarga.

**C1. Punto 9: il check 3 non è un valore, e i tre rami hanno già una sede gemella.** I tre rami di
`trgfn_articoli_guard_flags_struttura_bom_attiva` sono registrati come regole condizionali del lucchetto in
`dbops.lock_columns_conditional` (righe 1, 2, 3 e 4: il commento della funzione lo dice, «la regola gemella del
form»). Il form li vede già fermi attraverso `dbops.fn_lucchetto_colonne`. Il §11.2 mette il check 3 («un componente
non diventa composito», `E_BOM_COMPONENTE_DIVENTA_COMPOSITO`) fra i valori, in `a10`. Ma da `false` l'unico cambio
possibile è verso `true`: la regola 4 lo dice come «non si tocca finché è componente di una distinta», cioè `a05`.
Si sposta con gli altri due (Q-G4-9). Le `descrizione` delle righe 1-4 nominano la funzione e il «check N»: si
allineano nel giro, dal seed (`80_data`, §11.2 di `linee-guida-sql`), non con un `UPDATE`.

**C2. Punto 11: metà del ramo d'immutabilità della riga base è già nel lucchetto.** Su `articoli_uom_operativa`
LOCK_COLUMNS ferma già `articolo_id` e `uom_id` (`a03`, `E_UOM_STORIA_IMMUTABILE`). Il ramo «la riga base non si
sposta» di `guard_base` si raggiunge quindi solo a porta di manutenzione aperta, e allora la chiude: per la riga base
la porta non vale. È una copia oppure una regola più forte, e nessun commento dice quale (Q-G4-10). Con (a)
anche `is_base` entra nel registro (non cambia mai, in nessuna delle due direzioni), e a `guard_base` in `a03`
restano solo «la riga base non si spegne e non si toglie». Il punto 11 usa allora il registro e va nel giro 4b,
con il punto 10, che sta sulla stessa tabella (Q-G4-8).

**C3. Punto 10: i due salti condivisi non obbligano a una funzione sola (Q-G4-1).** Il salto della riga base è una
condizione su `OLD` e si scrive nel `WHEN` del montaggio su `articoli_uom_operativa` (`WHEN (NOT OLD.is_base)`).
Il salto della cascata (`fn_uom_conversione_nome` restituisce `NULL` perché l'articolo o l'unità non c'è più) serve
solo al `DELETE`, e il `DELETE` lo giudica solo la metà `a03`: sulla metà `a10` (`UPDATE OF valido_al`) la FK
garantisce il padre. Le due metà si dividono in due funzioni senza scrivere due volte un salto. Il nome per la frase
è già un building block (`catalogo.fn_uom_conversione_nome`), la chiusura lo diventa con Q-G4-2. Se anche C2 va
come (a), nessuno dei 17 casi chiede la forma «una funzione, due montaggi», e la norma non si allarga.

**C4. Punto 4: la copia copre un buco che esiste solo dentro il verbo, e il buco è più largo.** L'eccezione della
regola 3 di `protect_pubblicata` scatta solo a porta aperta (`v_porta`: la GUC sulla riga **e** il proprietario,
cioè dentro `fn_pubblica_template_documento_versione`). Fuori dal verbo `protect_pubblicata` rifiuta già ogni cambio
con lo stesso codice, e parla prima (`a05` < `a10`). Il ramo di `guard_derivata_da` è quindi una copia, salvo dentro
il verbo. Dentro il verbo, però, l'eccezione è un **elenco delle colonne confrontate**: oltre a
`derivata_da_versione_id` restano fuori `titolo`, `meta` e `attivo`. Il verbo scrive solo `stato` e `valido_al`, e
la guida `documenti-e-stampe` dice «una versione pubblicata non cambia più, nemmeno quando diventa obsoleta».
Aggiungere una colonna all'elenco ripara un caso e lascia gli altri, e anche la prossima colonna nuova. La forma
giusta è il complemento: «cambiano solo `stato` e `valido_al`», con il resto fuori confronto da
`script.fn_colonne_fuori_confronto`, come fa già il varco delle sistemazioni (Q-G4-11). Q-G4-7 resta (a): la
regola 2 riguarda la bozza che si pubblica.

**C5. Punto 3 e Q-G4-2: la «storia datata» non ha la stessa regola di cancellazione.** Il legame della distinta non
si cancella **mai**, nemmeno se non è ancora in vigore. La conversione di unità si cancella finché non è in vigore
(`puo_eliminarsi = NOT in_vigore`). La chiusura invece ha lo stesso significato nei due posti: la fine passata
ferma la riga, la data minima è il maggiore fra l'inizio e ieri. La capability condivisa può quindi coprire solo
la chiusura. Resta da decidere se la differenza sulla cancellazione è voluta (Q-G4-12). Poi
`fn_uom_conversione_capability` la chiama o si ritira: il BE la legge (`catalogo_uom_repository.py` è nell'elenco
del §11.6), quindi il ritiro è un passo BE e va scritto nella richiesta.

**C6. Punto 1: la sede degli stati chiusi è giusta, il gruppo `AN` no.** `config.stati_cliente.codice` raggruppa già
CH, CM, CW, CF sotto `CH`. Però la colonna è scrivibile dall'app e senza lucchetto (sta nel pannello; il lucchetto ha
solo `codice_interno`). Il gruppo quindi è contenuto, non contratto, e `fn_stati_cliente_chiusi` su `codice_interno`,
come `fn_stati_cliente_fornitura`, è la sede giusta. La stessa funzione però legge «non si nasce annullati» proprio
dal gruppo (`v_a_gruppo = 'AN'`): dal pannello, cambiando un gruppo, si cambia una regola. La funzione si riscrive
nel giro, e il ramo va letto su `codice_interno` (AN, AG) (Q-G4-13).

**C7. Q-G4-6: la fase `a12` non serve.** La norma ordina dentro `a10` con l'alfabeto della descrizione, e «una fase
nuova non si inventa». `fk_surrogate_dispatch` è scritto a mano (non è un trigger generato da `ci_apply`), quindi
si può rinominare: `a10_guard_valore_esiste` ordina dopo `a10_guard_tipo_valore` sulle due tabelle, e sugli
override dopo `guard_ammette_override` e `guard_emittente_scope`. Stesso esito di (a), dentro la norma: è la (c).

**Precisazioni minori, da scrivere nel giro, senza decisione:**

* punto 6: la fase `a05` è giusta, ma il motivo no. Il varco RIPORTO → ANNULLATA non è una strada: nessuna GUC,
  nessun verbo. È uno stato (CONFERMATA) in cui si ammette solo l'annullo: «non si tocca in questo stato»;
* punto 8: il §11.2 non dice il difetto più visibile che la divisione chiude. Su una promo scaduta, cambiare
  l'articolo verso uno non ammesso fa parlare prima `a10_guard_articolo_ammesso`, verso uno inesistente la `a09`, e
  spegnerla fa parlare i due `block_deact` in `a10`. I pgTAP sulla frase devono coprire questi tre casi;
* punti 15-17: su `config.parameters` c'è anche `trg_parameters_a10_guard_ammette_override_upd`, che il §11.2 non
  nomina. Giudica un'altra colonna, quindi l'ordine non cambia l'esito, ma va nell'elenco del presidio.

| Guida o nota (oggetti nuovi) | Esito |
| --- | --- |
| `documenti-e-stampe` («una versione pubblicata non cambia più, nemmeno quando diventa obsoleta») | **coerente** con C4: oggi è il codice a non rispettarla, dentro il verbo |
| `automazione-db` §«Il lucchetto di una riga ha una sede sola» | **coerente** con C1 e C2: le regole condizionali restano lì, il guard che le fa rispettare cambia nome e fase |
| `generazione-cliente` | già **indietro** al §11.5; con C6 il ramo dell'annullato cambia sede, non comportamento |
| `gestione-degli-indirizzi`, note `_chiave-unica-cliente` e `_identificativo-fiscale` | **coerenti**: nominano gli oggetti per altre regole, che il giro non tocca |

**Orfano**: `catalogo.fn_uom_conversione_capability`. Va col segnale già detto al §11.5 per le unità di misura.

**Le domande nuove** (si aggiungono al §11.7):

* **Q-G4-9, il check 3 del flag composito in `a05`** con i check 1 e 2 (C1); le descrizioni del registro condizionale
  si allineano dal seed. **Proposta: sì.**
* **Q-G4-10, la riga base e la porta di manutenzione** (C2). (a) Il ramo «la riga base non si sposta» si ritira
  (copia di LOCK_COLUMNS), `is_base` entra nel registro, e la porta vale anche per la riga base (garanzia ritirata,
  da censire come al §11.4). (b) Resta, dichiarato: «la riga base non si sposta nemmeno dalla manutenzione».
  **Proposta: (a)**: la manutenzione esiste per correggere, e la riga base sbagliata è il caso tipico.
* **Q-G4-1, rivista** (C3): due funzioni anche per la storia delle unità, col salto della riga base nel `WHEN`; la
  norma non si allarga. **Proposta: sì**, e la vecchia proposta del §11.7 cade.
* **Q-G4-11, la regola 3 di `protect_pubblicata` in forma di complemento** (C4); il ramo di `guard_derivata_da` si
  ritira. **Proposta: sì.**
* **Q-G4-12, la cancellazione nella storia datata** (C5). (a) La capability condivisa copre solo la chiusura; la
  cancellazione resta per tabella, e la differenza si scrive come scelta. (b) È una svista, e si allinea una delle
  due (quale la decide Tid). **Proposta: (a)**, salvo che Tid veda una ragione per allinearle.
* **Q-G4-13, «non si nasce annullati» su `codice_interno`** (C6), nel giro 4a. **Proposta: sì.**
* **Q-G4-6, rivista** (C7): (c) il dispatch rinominato `a10_guard_valore_esiste`, niente `a12`. **Proposta: (c).**
* **Q-G4-8, rivista**: il punto 11 passa al giro 4b (C2). Giro 4a: 1, 4, 5, 6, 7, 8, 12. Giro 4b: 3, 9, 10, 11, 13,
  14-17.

### 11.10 Il giro 4a (sessione DB, 2026-12-08)

**Le decisioni di Tid, 2026-12-08** («d'accordo con tutte le proposte»): Q-G4-1 rivista (due funzioni, la norma non
si allarga), Q-G4-2 (a), Q-G4-3 (a), Q-G4-4 (a), Q-G4-5 sì, Q-G4-6 (c), Q-G4-7 (a), Q-G4-8 rivista, Q-G4-9 …
Q-G4-13 come proposte. Range del giro 4a: `20261207-12` … `-32`.

**I changeSet** (`20_code/<schema>/`), scritti e provati, non applicati:

| # | Schema | Che cosa |
| --- | --- | --- |
| -12 | anagrafiche | `fn_stati_cliente_chiusi()` nuova, IMMUTABLE: `CH`, `CM`, `CW`, `CF` |
| -13 | anagrafiche | `trgfn_clienti_guard_data_chiusura_ferma`, `a03`, `WHEN` la data cambia (punto 1) |
| -14 | anagrafiche | `guard_stato_date` solo valore: senza la data ferma, gli stati chiusi dalla funzione, la nascita annullata su `codice_interno` (Q-G4-13) |
| -15 | dbops | `fn_pgtap_crea_cliente` legge gli stati dalle due sedi; firma ancorata con `%TYPE` (il cancello delle forme) |
| -16 | anagrafiche | `trgfn_identita_digitali_guard_revoca_dal_verbo`, `a05`, INSERT/UPDATE/DELETE (punto 12) |
| -17 | anagrafiche | `guard_revoca` solo `E_VESTE_REVOCATA`, rimontata `a10` su INSERT/UPDATE |
| -18 | documenti | `protect_pubblicata`: la regola 3 per complemento (Q-G4-11); il trigger rimontato con `derivata_da_versione_id` nell'`UPDATE OF` |
| -19 | documenti | `guard_derivata_da` senza il ramo d'immutabilità (punto 4) |
| -20 | magazzino | `trgfn_documento_interno_guard_stato_strada`, `a05` ×3: il DELETE solo in DRAFT e la porta POSTED (punto 5) |
| -21 | magazzino | `guard_transizione` la sola matrice, rimontata `a10` su UPDATE OF stato |
| -22 | pagamenti | `trgfn_sistemazioni_guard_atto_terminale`, `a05`, col varco del RIPORTO (punto 6) |
| -23 | pagamenti | `guard_transizione` solo il percorso; il trigger da `a15` ad `a10` |
| -24 | pratiche | `trgfn_workflow_definizioni_guard_intestazione_ferma`, `a03` (punto 7) |
| -25 | pratiche | `workflow_definizioni_guard` le sole transizioni, rimontata su UPDATE OF stato |
| -26 | vendite | `trgfn_promo_articoli_guard_campi_fermi`, `a03`: SCADUTA e INIZIATA (punto 8) |
| -27 | vendite | `guard_data_driven` solo le date nel passato; il dettaglio `op` del log è `UPDATE` |

`-28` … `-32` sono segnaposto vuoti: restano liberi per il giro 4b, o si tolgono alla chiusura.

**Seed.** `80_data/sql/config/codici_errore.csv`: la `note` di sette codici nomina la funzione che li solleva ora
(`E_CLIENTE_DATA_CHIUSURA_IMMUTABILE`, `E_VESTE_REVOCA_SOLO_DAL_VERBO`, `E_MAG_DOCUMENTO_POSTED_SOLO_DA_OPERAZIONE`,
`E_MAG_DOCUMENTO_NON_ELIMINABILE`, `E_SISTEMAZIONE_IMMUTABILE`, `E_SISTEMAZIONE_ANNULLO_NON_AMMESSO`,
`E_DOCUMENTI_VERSIONE_PUBBLICATA_IMMUTABILE`). Nessun codice nuovo nel 4a: i tre di Q-G4-5 sono del 4b.

**I pgTAP.** Il presidio `dbops/test-immutabilita-parla-per-prima-v1` prende le sette funzioni nuove nei test 5 e 6.
La frase si prova nei domini, dove le fixture ci sono già: ogni caso mette nella stessa scrittura la regola
d'immutabilità e una di valore, e risponde la prima. Sono tutti rossi senza l'estratto e verdi con:

| Test | Caso |
| --- | --- |
| `anagrafiche/test-cliente-manuale-chiave-unica-v1` (18b) | un chiuso cambia la data e va a uno stato che non esiste |
| `pratiche/test-workflow-definizioni-fase1` (5b-bis) | una pubblicata cambia tipo di prestazione (inesistente) e torna in BOZZA |
| `vendite/test-promo-articoli-guard-data-driven-v1` (5b, 10b) | una promo scaduta o iniziata con un articolo che non esiste |
| `pagamenti/test-sistemazione-annullo-riporto` (7b) | un atto confermato con una fattura di destinazione che non esiste |
| `magazzino/test-capability-documenti-interni-v1` (3, 3b) | la matrice sulle nove transizioni non verso POSTED; verso POSTED parla la porta, da tutti e tre gli stati |
| `dbops/test-immutabilita-parla-per-prima-giro-4a-v1` (1-3), nuovo, runner owner | la chiusura a porta aperta col titolo cambiato (il complemento) |

⚠️ **Il ramo di `guard_derivata_da` non era una copia piena** (trovato alla stesura delle pagine `manual/`):
`protect_pubblicata` non era montata su `derivata_da_versione_id`, quindi un `UPDATE` della sola origine di una
pubblicata non la faceva scattare, e senza il ramo passava (`documenti/test-documenti-template-standard-v1`, 29
rosso). Il -18 rimonta il trigger con l'origine nell'elenco: da allora il ramo è una copia, e il -19 lo ritira. Le
altre colonne fuori elenco (titolo, meta, attivo) restano libere fuori dalla chiusura, come oggi.

Allineati ai nomi nuovi: `documenti/test-documenti-pubblicazione-e-copia-v1` (3, il montaggio),
`anagrafiche/test-veste-revocata-v1` (2), `magazzino/test-documenti-interni-guard-v1` (5),
`script/test-colonne-fuori-confronto-v1` (10), `script/test-colonne-tecniche-e-audit-v1` (6),
`script/test-fn-is-proprietario-tabella-v1` (7).

**La prova sullo scratch** (`prova_changeset.py`, i 16 changeSet in testa), 2026-12-08: i pgTAP che nominano gli oggetti
toccati, poi tutti i 91 che scrivono sulle sette tabelle: nessun rosso nuovo dal codice. Restano al runner di Tid:

* `anagrafiche/test-veste-revocata-v1` gira come applicazione: sullo scratch (proprietario) 4, 5, 8, 13, 16 sono rossi
  per costruzione, e senza l'estratto si interrompeva già al test 1;
* `pratiche/test-workflow-definizioni-fase0` non apre con `BEGIN`: la prova non lo lancia;
* rossi uguali prima e dopo (runner app sul proprietario): `documenti/test-documenti-numero-versione-v1` (3),
  `test-documenti-pubblicazione-e-copia-v1` (8), `test-porta-pubblicazione-template-v1` (6),
  `script/test-fn-is-proprietario-tabella-v1` (2), `vendite/test-porta-reset-lotto-e-fondo-v1` (3),
  `anagrafiche/test-clienti-garanzia-tipo-catalogo-v1` (interrotto allo stesso punto).

Cancelli sui 16 changeSet: COMMENT al presente, forme, letterali, timestamp, runOnChange, preCondition/seed,
GRANT, DDL/trigger, v1 congelato: verdi. Preambolo e testo di catalogo sui pgTAP toccati: verdi.

**Le guide, con l'esito** (`guide_coinvolte.py` sui 16 changeSet):

| Guida o pagina | Esito |
| --- | --- |
| `generazione-cliente` | **aggiornata**: la riga di `guard_stato_date` divisa in due, il «Vedi anche», la data ferma fra i blocchi in testa |
| `gestione-delle-istanze-utility` | **aggiornata**: il «Vedi anche» |
| `risorse-umane-e-accessi` | **aggiornata**: §La revoca e la tabella dei trigger, due righe |
| `architettura-permessi-e-autorizzazioni` | **aggiornata**: la porta della registrazione passa alla funzione `a05` |
| `gestione-dei-pagamenti` | **aggiornata**: la riga dell'atto terminale |
| nota `magazzino/_documenti-interni` | **aggiornata**: la porta parla prima della matrice; le due funzioni |
| `documenti-e-stampe`, `gestione-listini`, `gestione-pratiche` | **coerenti**: non entrano nelle fasi |
| le altre 20 (soggetti, log, data operativa) | **coerenti**: nominano oggetti di contorno |
| `linee-guida-trigger` | **coerente**: Q-G4-1 rivista non allarga la norma |
| pagine `manual/` dei sette guard divisi | **aggiornate** |

**Il BE.** Nessuna firma chiamata dal BE cambia, e nessun codice. Il vocabolario del BE tiene già fuori `POSTED`
(`STATI_RICHIEDIBILI`), quindi la frase verso POSTED non arriva mai all'utente; i test BE che asseriscono i codici
(`test_documento_interno_db`, `test_promo_articoli_service`) chiedono codici che non cambiano. Nessuno legge il
`function_name` del log né il dettaglio `op` della promo (cercati il 2026-12-08). Quattro commenti indietro corretti
qui (`magazzino_repository.py`, `famiglie.py`, `promo_articoli_service.py`, `test_promo_articoli_service.py`).
`error_policies_generated.py` copia la `note` del catalogo: si rigenera dopo l'apply
(`manage.py genera_error_policies`).

**La verifica** (`/verifica-db`, sessione nuova, 2026-12-08). Meccanica pulita: nessun numero doppio, nessun changelog
pushato modificato (solo il CSV del seed, 1357 righe a 5 campi, LF), `-12` … `-27` non applicati su dbdev, le
preCondition guardano solo oggetti di changeSet precedenti. Corpi confrontati col rollback (il vivo di dbdev): i rami
spostati sono identici, gli attributi ripetuti. Ordine dei `BEFORE` riletto su dbdev: su `clienti` nessun trigger prima
di `a03` scrive la data di chiusura, e `set_periodo` gira dopo come prima; su `sistemazioni` fra `a05` e `a15` nessun
`BEFORE` assegna; su `promo_articoli` `valido_al` è `NOT NULL`, quindi il ramo INIZIATA riscritto senza
`oggi <= valido_al` non cambia esito. Nessun lettore dei trigger cancellati o rinominati (pgTAP, `prosrc` di dbdev,
backend, doc).

* **V1, corretto: `-18` e `-19` dicevano che `protect_pubblicata` ferma «ogni colonna»** di una versione fuori bozza.
  Il montaggio resta un elenco (`UPDATE OF`): `titolo`, `meta` e `attivo` restano correggibili fuori dalla chiusura,
  come dice `template_documenti_versioni`. Il complemento vale nella chiusura. Corretti il commento del corpo e il
  `COMMENT` di tutte e due, e la pagina `manual/` di `guard_derivata_da`.
* **V2, corretto: tredici pagine `manual/` vicine e una pagina BE** attribuivano ancora porta `POSTED`, `DELETE`, varco
  del riporto, intestazione ferma e revoca dai verbi alla funzione di prima: `template_documenti_versioni`,
  `workflow_definizioni`, `trgfn_template_flussi_guard_immutabile`, `fn_posta_inventario`, `inventari`,
  `rettifiche`, `trasferimenti`, `trgfn_documento_interno_righe_guard_testata`, `fn_is_proprietario_tabella`,
  `fn_annulla_sistemazione`, `sistemazioni`, `identita_digitali`, `fn_capability_promo_articolo`;
  `backend/vendite/manual/api_promo_articoli`. Data in testa a tutte.
* **V3, deciso da Tid il 2026-12-08 come proposto: le sette funzioni nuove non hanno una pagina `manual/`.** Nessuna
  regola la impone (anagrafiche e vendite ne hanno molte senza), ma `documenti` e `pratiche` le hanno tutte, e le
  pagine delle funzioni divise rimandano già alle nuove. Si scrivono dopo l'apply, insieme alla doc auto-generata,
  partendo dal `COMMENT` (§11.8).
  **Fatto il 2026-12-08**, dopo l'apply: `fn_stati_cliente_chiusi`, `trgfn_clienti_guard_data_chiusura_ferma`,
  `trgfn_identita_digitali_guard_revoca_dal_verbo`, `trgfn_documento_interno_guard_stato_strada`,
  `trgfn_sistemazioni_guard_atto_terminale`, `trgfn_workflow_definizioni_guard_intestazione_ferma`,
  `trgfn_promo_articoli_guard_campi_fermi`. Le sezioni «metà a05» delle pagine di partenza (la porta `POSTED` e il
  cestino; l'atto terminale e il varco del riporto) passano nelle pagine nuove, e lì resta un rimando.
* **V4, dichiarato: il §11.9 chiedeva per la promo tre frasi** (articolo non ammesso, articolo inesistente,
  spegnimento con figli). Il giro prova l'inesistente (5b, 10b: `a03` prima della `a09`). Gli altri due stanno in
  `a10`, dopo la `a09`: l'ordine lo presidia il montaggio (test 5 e 6 del presidio), e un caso costruito non
  aggiungerebbe una fase da provare. Sono presidi d'ordine, non test della frase.
* **V5, deciso da Tid il 2026-12-08 come proposto: debito vicino, non del giro.**
  `script.fn_capability_promo_articolo` ricopia la regola dei due guard della promo invece di leggerla da una check
  (§12 di `linee-guida-sql`): è una seconda copia della stessa logica. Il giro non la tocca: è una voce del §12.
  **Fatto il 2026-12-08, su richiesta di Tid** («fai v3 e v5»), nello stesso range:
  * `-28` crea `vendite.fn_promo_vincoli_temporali(valido_dal, valido_al, oggi)`, `IMMUTABLE`: lo stato temporale,
    le colonne ferme (nell'ordine che il form riceve oggi) e le date minime. Senza date è la promo che nasce
    (FUTURA). Il giorno lo passa chi chiama;
  * `-29` il guard dei campi fermi legge stato e colonne ferme dalla regola sulle date di `OLD`, e confronta le
    colonne per nome (`to_jsonb`); `-30` il guard delle date legge i minimi di una promo che nasce, validi per
    ogni data che si scrive (l'inizio cambiato arriva in `a10` solo su una futura, la fine solo su una non
    scaduta); `-31` la capability rende la regola con lo stesso JSON, chiave per chiave. Stessi codici, stessi
    valori, stesso esito; rollback = il vivo di dbdev;
  * presidio: `db/pgtap/vendite/test-promo-vincoli-temporali-v1.sql` (24): gli stati coi bordi, le colonne ferme
    che sono colonne della tabella, la capability su una promo costruita in ogni stato, il guard su **ogni**
    colonna ferma (l'elenco dei casi si confronta con quello della regola), i tre lettori che la chiamano;
  * pagine: la nuova `vendite/manual/fn_promo_vincoli_temporali`, riscritta `fn_capability_promo_articolo`,
    aggiornate `trgfn_promo_articoli_guard_data_driven`, `promo_articoli` e la pagina BE `api_promo_articoli`.
  * prova (`prova_changeset.py -28 -29 -30 -31`): `test-promo-vincoli-temporali-v1` 24/24,
    `test-promo-articoli-guard-data-driven-v1` 20/20 prima e dopo, `test-promo-articoli-v1` 9/9 prima e dopo;
    catalogo identico dopo il `ROLLBACK`. `pre-commit` verde sui file di V5. Il BE legge la capability come un
    blob opaco (`promo_articoli_repository.get_capabilities`): nessuna ricaduta.
* La prova (`prova_changeset.py`, i 16 in ordine, dopo le correzioni): `test-immutabilita-parla-per-prima-giro-4a-v1`
  0/3 senza e 3/3 con; `test-immutabilita-parla-per-prima-v1` 9/9; `test-documenti-template-standard-v1` 38/38;
  `test-documenti-pubblicazione-e-copia-v1` 19 ok e 8 rossi, gli stessi di prima (runner app sul proprietario).
  `pre-commit run --files` sul perimetro: verde, salvo `check-i18n-keys` (`riga_ferma`, il rosso noto del §10.17.6).

### 11.11 Il giro 4b (sessione DB, 2026-12-08)

**Il via di Tid, 2026-12-08** («via al giro 4b, range da 20261207-32»), con le decisioni del §11.10: Q-G4-1 rivista
(due funzioni), Q-G4-2 (a), Q-G4-4 (a), Q-G4-5 sì, Q-G4-6 (c), Q-G4-9, Q-G4-10 (a), Q-G4-12 (a). Perimetro: i punti
3, 9, 10, 11, 13 del §11.2 e il debito sotto la `a09` (14-17). Range usato: `20261207-32` … `-48`. Il segnaposto
vuoto `20_code/dbops/20261207-32-segnaposto-giro-4a-immutabilita-mctit.yaml` è **tolto**: il numero `-32` lo
prende la regola nuova.

**I changeSet**, scritti e provati, non applicati:

| # | Schema | Che cosa |
| --- | --- | --- |
| -32 | script | `fn_storia_datata_chiusura(valido_dal, valido_al, oggi)`, `IMMUTABLE`: `chiudibile`, `data_min_chiusura`, `data_default_chiusura`. La regola della chiusura di una riga datata, in una sede (Q-G4-2 a) |
| -33 | catalogo | `fn_uom_conversione_capability` legge la regola; firma e JSON invariati |
| -34 | catalogo | `vw_articoli_componenti_dettaglio` legge la regola. ⚠️ **Cambio di esito, voluto**: un legame con la fine futura ora è chiudibile (prima lo era solo quello senza fine, mentre il guard già lo accettava) |
| -35 | catalogo | `trgfn_articoli_componenti_guard_legame_chiuso`, `a03`, `UPDATE` quando `valido_al` cambia: `E_BOM_LEGAME_CHIUSO` |
| -36 | catalogo | il `DELETE` del legame: `prevent_modification_generic` (`E_BOM_MODIFICA_VIETATA`) |
| -37 | catalogo | `trgfn_articoli_componenti_guard_chiusura`, `a10`: la fine nuova dalla regola. **Ritirata** `trgfn_articoli_componenti_block_modifica_struttura` (DROP): la struttura passa al registro |
| -38 | catalogo | `trgfn_articoli_guard_flags_struttura_bom_attiva` rimontata in `a05`, col codice nuovo `E_ARTICOLO_FLAG_FERMO_DALLA_DISTINTA` (punto 9) |
| -39 | catalogo | `trgfn_uom_guard_storia` in `a03`, solo ciò che non si tocca mai; sulla mappatura `WHEN (NOT OLD.is_base)` |
| -40 | catalogo | `trgfn_uom_guard_chiusura`, `a10` sulle due tabelle: la chiusura retroattiva, dalla regola (`E_UOM_STORIA_CHIUSURA_RETROATTIVA`) |
| -41 | catalogo | `trgfn_articoli_uom_operativa_guard_base_ferma`, `a03`, `DELETE` o `UPDATE OF attivo`, `WHEN (OLD.is_base)` |
| -42 | catalogo | `trgfn_articoli_uom_operativa_guard_base` solo all'`INSERT`, col codice nuovo `E_UOM_RIGA_BASE_NASCITA_ERRATA` |
| -43 | vendite | `trgfn_ddt_righe_prelievi_guard`: resta il kit, in `a10` (`trg_ddt_righe_prelievi_a10_guard_kit_ins_upd`); la riga passa al registro |
| -44 | anagrafiche | `trg_dati_societari_a10_guard_ammessi_dal_tipo_soggetto_ins`: da `a05` ad `a10`, dopo la chiave del soggetto |
| -45, -46 | config | i guard di valore dei parametri in `a10` (`…_guard_tipo_valore_ins_upd`, `…_guard_valore_esiste_ins_upd`, `trg_parameter_overrides_a10_guard_ammette_override_ins_upd`) |
| -47 | catalogo | `trg_unita_misura_conversioni_a10_guard_tipo_ins_upd`: il nome intero della tabella (debito del §12) |
| -48 | 90_end | `fn_run_automations_lock_columns('AUTO', ARRAY['catalogo','vendite'])`, dietro una preCondition `HALT` sulle 9 righe del registro e sui 3 codici. Rollback `SELECT 1` |
| -49 | vendite | `COMMENT ON TABLE vendite.ddt_righe_prelievi` al presente: la bozza al building block, riga e componente al lucchetto, il guard alla sola regola del kit. Indietro dal 2026-10-08; scritto dalla `/verifica-db` |
| -50 | catalogo | i `COMMENT` di `fn_chiudi_legame_distinta`, `fn_check_legame_distinta_chiudibile`, `fn_prezzi_legame_oltre_la_fine` e della colonna `articoli_componenti.esposizione_in_fattura` senza la funzione ritirata dal `-37`. Scritto dalla `/verifica-db` dopo l'apply |

**Il seed**: 9 righe di `automation_lock_columns` (6 per il legame della distinta con `E_BOM_MODIFICA_VIETATA`;
`is_base` con `E_UOM_IS_BASE_IMMUTABILE`; `ddt_riga_id` e `ddt_riga_componente_id` con
`E_DDT_PRELIEVO_RIGA_IMMUTABILE`). Quattro codici nuovi in `codici_errore` e `messaggi_errore` (id 1621-1624). Tre
sono quelli di Q-G4-5; **il quarto, `E_UOM_IS_BASE_IMMUTABILE`, è in più e si dichiara**: `is_base` entra nel
lucchetto, e il codice della riga base spenta o tolta diceva una cosa diversa. `valido_al` resta fuori dal
lucchetto della distinta: lo giudicano la `a03` del legame chiuso e la `a10` della chiusura.

**%TYPE**: le firme e i `DECLARE` sono ancorati; i tipi nudi (`v_chiudibile boolean` nel `-35`, il ritorno di
`fn_storia_datata_chiusura`) hanno la ragione accanto: nessuna colonna dietro.

**I pgTAP**:

| File | Che cosa cambia |
| --- | --- |
| `script/test-fn-storia-datata-chiusura-v1` (nuovo, plan 9) | i casi su un giorno fisso; `IMMUTABLE`; la capability e la vista dipendono dalla regola (OID da `pg_depend`); i tre guard della chiusura la chiamano (`prosrc`). Non asserisce che nessuno la ricopi |
| `dbops/test-immutabilita-parla-per-prima-v1` (plan 10) | le `a03` e la `a05` nuove negli elenchi; le conversioni nel test 7; il test 10: le colonne del lucchetto sono le 9 |
| `catalogo/test-uom-fattore-e-regole-v1` (plan 36) | il 20 e il 22 sul modello nuovo; 25f e 25g: `is_base` nei due versi → `E_UOM_IS_BASE_IMMUTABILE` |
| `catalogo/test-uom-storia-v1` (plan 25) | il 25: i montaggi per funzione, la riga base fuori |
| `catalogo/test-vw-articoli-componenti-dettaglio-capabilities-v1` (plan 13) | il legame con la fine futura, chiudibile |
| `catalogo/test-distinta-predicati-guard-e-form-v1` | il rifiuto si legge dal codice, non dalla frase |
| `catalogo/test-distinta-storia-e-ritorni-v1`, `test-articoli-vincoli-note-uom-overlap` | la frase e la fixture del modello nuovo. ⚠️ Il 13 attendeva la frase della simulazione del mirror, più vecchia del CSV («finche' una distinta lo legge»): rosso sul runner il 2026-12-08, allineato al CSV, verde |
| `vendite/test-ddt-magazzino-testata-v1` (plan 10) | il 10: il prelievo spostato di riga → `E_DDT_PRELIEVO_RIGA_IMMUTABILE` |
| `vendite/test-fatture-righe-kit-qta-periodo-v1`, `test-righe-e-componenti-debiti-residui-v1` | i montaggi per nome nuovo (il lucchetto, la `a10` del kit) |
| `anagrafiche/test-soggetto-natura-identificativo-ruoli-v1`, `test-dati-societari-policy` (plan 14) | il nome in `a10`; il 14: sulla tabella la chiave inesistente (`a09`) parla prima del guard della natura. ⚠️ Rosso sul runner il 2026-12-08 (42501), verde sullo scratch: l'applicazione scrive la tabella solo dal verbo, e il verbo rifiuta da sé il soggetto inesistente. La prova gira col proprietario e non lo vedeva. Il 14 ora è un presidio d'ordine, coi trigger cercati per funzione: verde sul runner |
| `script/test-trgfn-guard-date-validita-v1` | il test 8 era **indietro sul modello**: spostava `valido_dal` di una mappatura scritta, dove parla prima il lucchetto (`a03`). Ora le date invertite si provano all'inserimento, come il 9 |
| altri cinque | solo commenti |

**La prova** (`prova_changeset.py`, i 16 di `20_code` in ordine, il mirror di `80_data` e `ci_apply` simulati,
poi il `-48`; 37 pgTAP): tutti verdi con l'estratto. Senza, erano rossi o interrotti i dodici che il giro riscrive
sul modello nuovo (il nuovo compreso). `test-trgfn-guard-date-validita-v1` dopo la correzione del test 8: 12/12
prima e dopo. L'estratto gira per intero, e dopo il `ROLLBACK` il catalogo è identico. Resta un rosso, uguale prima e
dopo: `catalogo/test-chiudi-legame-con-prezzi-v1` 11, «la porta senza il proprietario non apre». È un test di
perimetro, e dalla prova, che gira col proprietario, la porta si apre per costruzione. I ⚠️ delle preCondition
dipendono dai changeSet precedenti del lotto o dal mirror. Non sono difetti.

**Il censimento della garanzia ritirata** (§11.4, Q-G4-10 a). La porta `zeroerp.allow_lock_columns_override` ora
apre tre cose:

* **la struttura del legame della distinta**: chi copia `coeff_qta`, `obbligatorio`, `esposizione_in_fattura`
  (l'anteprima, le righe componenti dei documenti, i prezzi bundle) prende una fotografia. La porta non cambia i
  documenti già scritti;
* **la riga di un prelievo**: chi la legge (`fn_posta_ddt`, la merce da movimentare, le viste dei DDT) lavora
  fuori bozza, dove i prelievi li ferma la `a05` `doc_bozza`. Quella porta il lucchetto non la apre;
* **`is_base`**: se la porta lo apre, un articolo può restare senza riga base. È la garanzia ritirata da dichiarare
  (Q-G4-10 a), e vale solo per la manutenzione.

**Cambi di frase, non di esito**: il flag in una distinta ora parla prima di `guard_struttura_se_usato` (punto 9);
sugli override il perimetro dell'emittente parla prima della forma; un dato societario su un soggetto inesistente
riceve `E_PADRE_INESISTENTE`. Il prelievo spostato di riga su una bolla fuori bozza ora lo ferma il lucchetto
(`a03`), prima di `doc_bozza` (`a05`). **Q-G4-9**: le descrizioni di `lock_columns_conditional` nominano la
funzione e la check, non il codice né la fase. Nessuna riga da allineare.

**Le guide** (`guide_coinvolte.py` sui file del giro):

* `gestione-listini` §5.3: **indietro**, aggiornata. C'erano il lucchetto e il `DELETE` generico; ora vi si dice
  anche che una fine futura si può anticipare;
* la nota `anagrafiche/_dati-societari`: **indietro**, aggiornata. Ora dice «fase `a10`, dopo la chiave del
  soggetto»;
* **coerenti**: `configurazione-e-gestione-parametri`, `automazione-db`, le guide di ordini, contratti, offerte e
  preventivi, i presidi, `pgtap-come-si-scrive`, `architettura-permessi-e-autorizzazioni`, `soggetti-e-ruoli`;
* **orfani**: i prelievi non avevano una pagina `manual/`. ✅ Scritte il 2026-12-08 dalla `/verifica-db`, su
  richiesta di Tid: `vendite/manual/ddt_righe_prelievi` e `vendite/manual/trgfn_ddt_righe_prelievi_guard`.
  Scrivendole è venuto fuori che il `COMMENT ON TABLE vendite.ddt_righe_prelievi` è indietro dal 2026-10-08: dice
  «Si scrive solo in bozza (trgfn_ddt_righe_prelievi_guard)», mentre la bozza la dice il building block dal
  `20261008-93`, e dal giro 4b la riga del prelievo la ferma il lucchetto. ✅ Corretto dal `20261207-49` (Tid, 2026-12-08).
* **le due guide che mancavano**, scritte su richiesta di Tid il 2026-12-08:
  * `guide/distinta-dei-kit`: la struttura di un kit, che cosa ammette, la storia del legame, la chiusura coi
    prezzi. Il §5.3 di `gestione-listini` ora rimanda a questa guida e tiene solo il lato dei prezzi; ci puntano
    le pagine `manual/` della distinta e `gestione-commesse`;
  * `guide/unita-di-misura`: le famiglie, l'unità base e la riga base, i due modi di convertire, la conversione
    come storia, i documenti, i listini. `gestione-preventivi` rimanda a questa guida, e le altre guide dei
    documenti rimandano a `gestione-preventivi`;
  * le due voci sono in `mkdocs.yml`, prima di «Gestione listini».

**Le pagine `manual/`**:

* nuove:
  * `script/fn_storia_datata_chiusura`;
  * `catalogo/trgfn_articoli_componenti_guard_legame_chiuso`;
  * `trgfn_uom_guard_chiusura`;
  * `trgfn_articoli_uom_operativa_guard_base_ferma`;
* rinominata: `trgfn_articoli_componenti_block_modifica_struttura` diventa `…_guard_chiusura` (`git mv`) ed è
  riscritta;
* riscritta: `trgfn_articoli_uom_operativa_guard_base`;
* aggiornate, con la data: le pagine di tabelle, viste e funzioni toccate in `catalogo`, `script`, `anagrafiche` e
  `config`, e `dev/manual/modello-componenti-bom`.

**I commenti BE/FE indietro**, corretti dalla sessione DB. Il diff non tocca nessuna riga eseguibile:

* `catalogo_uom_repository.py`;
* `error_ui_overrides.py`;
* tre test in `apps/catalogo/tests/db/`;
* `ArticoloUomForm.vue`;
* `ArticoloBomDrawer.vue`.

**`pre-commit`** sul perimetro: verde, tranne `check-i18n-keys` (`riga_ferma`). È il rosso noto del §10.17.6.

**L'ordine per Tid**:

1. apply: `20_code` (`-32` … `-47`, `-49`), poi il mirror di `80_data` (codici, messaggi, registro), poi `90_end` `-48`;
2. `db-ci-apply`;
3. il runner sui pgTAP del giro;
4. la doc auto-generata;
5. `manage.py genera_error_policies`: i 4 codici nuovi, e le note del giro 4a;
6. ~~`/verifica-db` in una sessione nuova~~: fatta il 2026-12-08, prima dell'apply (qui sotto).

**La verifica (`/verifica-db`, sessione nuova, 2026-12-08, prima dell'apply).**

* **Coerente**: numeri, `id` e `logicalFilePath`; nessun changelog pushato modificato (il segnaposto `-32` era
  vuoto); gli attributi di `pg_proc` delle sei funzioni riscritte, identici prima e dopo l'estratto (§13.7); la
  vista senza reloptions da perdere; i montaggi (eventi, `UPDATE OF`, ordine nelle fasi) contro i trigger vivi; i
  tre CSV (campi, LF, id e codici unici, i `%s` contro gli argomenti, il lucchetto ne passa uno); le due guide
  nuove.
* **Corretto**: il messaggio di `E_ARTICOLO_FLAG_FERMO_DALLA_DISTINTA` diceva «in una distinta in vigore o che
  entrera' in vigore» anche per `is_solo_componente`, che il check 2 ferma solo su una distinta in vigore: ora
  «non si cambia finche' una distinta lo legge». La stessa imprecisione in `guide/distinta-dei-kit` (§3 e tabella
  degli errori). La riga del pgTAP nuovo in questo paragrafo, che gli attribuiva più di quanto asserisce.
* **Lasciato**: il messaggio di `E_UOM_RIGA_BASE_IMMUTABILE` dice ancora «non si cambia, non si spegne e non si
  toglie», mentre il codice copre ora lo spegnere e il togliere. La frase resta vera; la asseriscono
  `test-uom-fattore-e-regole-v1` e il ripiego BE.
* **La prova** (16 `20_code`, mirror di `80_data` simulato, `-48`; 76 pgTAP: i toccati, i vicini per codice o
  tabella, i presidi del registro): nessun rosso nuovo; otto file rossi senza l'estratto diventano verdi. Restano
  uguali prima e dopo, quindi non del giro: `test-chiudi-legame-con-prezzi-v1` (1, già detto),
  `test-articoli-seed-uom-base-lock` (1), `test-dati-societari-alla-nascita-v1` (1),
  `test-fn-scrivi-dati-societari-v1` (1), `test-istanza-dello-stesso-soggetto-v1` (1),
  `test-esecutivi-ba-coppia-v1` (1), `test-lotto-dell-azienda-v1` (2), `test-documenti-numero-versione-v1` (3),
  `test-ui-catalogo-liste-v1` (8). Sullo scratch, da owner: si leggono sul runner.
  ✅ **Tre sono chiusi il 2026-12-08** (rossi riportati da Tid dal runner): erano test rimasti indietro, e si è
  corretto il test. `test-istanza-dello-stesso-soggetto-v1` (8): spostare un indirizzo su un altro ruolo lo rifiuta
  per primo il lucchetto `a03` del titolare (`E_INDIRIZZO_RUOLO_TITOLARE_IMMUTABILE`), come vuole la norma.
  `test-documenti-template-standard-app-v1` (3): la colonna `standard` la ferma il lucchetto `a03`
  (`E_COLONNA_NON_MODIFICABILE`) prima del guard `a05` «sola lettura». `test-dati-societari-alla-nascita-v1` (3):
  `20261206-66` ha aggiunto in coda `p_nominativo_contatto`, e il test controlla ora gli ultimi due parametri.
  ⚠️ Resta la nota della riga `documenti,template_documenti,standard` di `automation_lock_columns.csv`, che dice
  ancora «dall'applicazione su una riga standard parla prima il guard a05»: per la colonna `standard` non è più
  vero. È un seed di `80_data`, si corregge con un apply (Tid decide).
  ✅ **Corretta nel CSV il 2026-12-08** (decisione di Tid: «correggi la nota dal CSV»): il lucchetto vale per
  chiunque scriva e, girando in `a03`, sulla colonna parla prima del guard `a05`; il guard ferma
  dall'applicazione ogni altra scrittura di un modello standard (le altre colonne, la nascita, la cancellazione:
  letto dal corpo vivo su dbdev). Il loader `20260110-15` è `runOnChange`: la applica Tid col migrate.
* ✅ **Finestra fino alla doc rigenerata**, chiusa il 2026-12-08: la pagina auto-generata della funzione ritirata,
  che includeva la `manual/` rinominata, è sparita con la rigenerazione.
* ⚠️ **Censimento saltato, trovato dopo l'apply** (doc rigenerata, 2026-12-08): il `-37` ritira
  `catalogo.trgfn_articoli_componenti_block_modifica_struttura`, ma quattro `COMMENT` vivi la nominano ancora **al
  presente**, come se giudicasse: `catalogo.fn_chiudi_legame_distinta` («coi guard della distinta
  (…block_modifica_struttura: E_BOM_LEGAME_CHIUSO, E_BOM_CHIUSURA_RETROATTIVA)»),
  `script.fn_check_legame_distinta_chiudibile` («il primo motivo lo sollevano …block_modifica_struttura e …»),
  `vendite.fn_prezzi_legame_oltre_la_fine` (fra i «Lettori») e la colonna
  `catalogo.articoli_componenti.esposizione_in_fattura` («Campo di struttura: non cambia (…block_modifica_struttura)»).
  Nei corpi non c'è (`prosrc`; `fn_prezzi_legame_oltre_la_fine` è `BEGIN ATOMIC`, e non la chiama). Le note dei CSV
  e del registro la citano al passato, e vanno bene. La verifica le aveva viste prima dell'apply e scartate come doc
  da rigenerare, senza guardare da dove venivano. Si corregge col `-50`, un changeSet di soli `COMMENT` sui quattro
  oggetti. ✅ Scritto il 2026-12-08 (Tid): `20_code/catalogo/20261207-50`, cambia la sola frase che la nominava, il
  rollback è il testo vivo. Applicato su dbdev il 2026-12-08: nessun `COMMENT` vivo nomina più la funzione, e la
  doc rigenerata la cita solo nella storia delle pagine `manual/`. Lato BE, un commento in `backend/scripts/tests/smoke-test-catalogo-phase3.sh` (riga 231)
  nomina la funzione: entra nella richiesta del §11.6.

## 12. I debiti dichiarati dei giri chiusi (raccolti il 2026-12-08)

Sono rimasti nei paragrafi dei giri chiusi, ora nell'archivio
([brief-db-immutabilita-parla-per-prima-storia](brief-db-immutabilita-parla-per-prima-storia.md)).
Si raccolgono qui perché restino in vista. ✅ Alla chiusura del brief (2026-12-08) i quattro aperti sono passati nel
[registro dei residui aperti](../../work-in-progress/registro-residui-aperti.md). Lo stato è verificato il 2026-12-08 sulla doc
auto-generata, rigenerata il 2026-12-07.

* **Il prefisso accorciato su nove tabelle** (§9.3, decisione di Tid del 2026-12-06): `offerte_eccezioni`,
  `prevrighe_comp`, `ordrighe_comp`, `ddtrighe_comp`, `contrighe_comp`, `uom_conversioni`, `tfhe`, `listrighe_comp`,
  `stiva_movimenti`. Lì il prefisso ordina **dopo** il nome intero, quindi non cambia chi parla sull'immutabilità.
  Prendono il nome intero quando un cantiere riapre i loro trigger. ✅ `uom_conversioni` è chiuso il 2026-12-08 dal
  giro 4b (`-47`, `trg_unita_misura_conversioni_a10_guard_tipo_ins_upd`); restano le altre otto.
* **D-IM-7, DELETE_BLOCK resta in `a10`** (§9.3): eccezione dichiarata. Si sposta quando un cantiere riapre
  l'automazione.
* **Due commenti `--` con un nome di trigger vecchio** (§9.6), in `anagrafiche.trgfn_efba_guard_storia_emittente`
  (`trg_emittenti_fiscali_ba_a05_block_sposta_upd`) e in `vendite.fn_imposta_data_documento_lotto`
  (`trg_fatture_a10_guard_data_numerata_upd`). Si riscrivono quando un lavoro riapre le funzioni.
* **Il COMMENT di `vendite.trgfn_doc_fornitura_segue_cliente`** (§10.9) dice ancora «la coppia si cambia solo in
  bozza (lock di testata)». Resta vero per `istanza_utility_id`, mentre la utility non si cambia mai e la ferma il
  lucchetto. Si corregge al prossimo giro che ricrea la funzione.
* ✅ **Chiuso il 2026-12-08 (V5, `-28` … `-31`): la capability della promo ricopiava i guard.**
  `script.fn_capability_promo_articolo` scriveva di nuovo, invece di leggerla da una check, la regola di `vendite.trgfn_promo_articoli_guard_campi_fermi` (i
  campi fermi di una promo iniziata o scaduta) e di `vendite.trgfn_promo_articoli_guard_data_driven` (le date nel
  passato). Capability e guard leggono la stessa check (§12 di `linee-guida-sql`): oggi coincidono, ma sono due
  copie. La check è `vendite.fn_promo_vincoli_temporali`, e la leggono tutti e tre.
* ✅ **Chiuso, verificato il 2026-12-08:** i commenti nel corpo di `fn_available_actions_{contratto, preventivo,
  reso, ddt}` (§10.11), che dicevano «letta dal montaggio del lock di testata». Nella doc auto-generata non ci sono
  più.
