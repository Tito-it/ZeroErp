# Brief BE/FE — Gli indirizzi di chi è già cliente, e l'azienda del fornitore nella ricerca

> **Destinatario:** team BE/FE (`dev/backend-tid`).
>
> **Aperto il** 2026-12-27 · **Ultima revisione:** 2026-12-27

## ⏭️ Chi riparte — aggiornato al 2026-12-27, chiuso

**Nessuno: il brief è chiuso e archiviato il 2026-12-27.** Il giro è collaudato a video (Tid) e committato, le suite intere sono girate.

**Il residuo:** l'indirizzo del cliente nella ricerca universale (§4.3, classe C) è nel
[registro dei residui](../../work-in-progress/registro-residui-aperti.md), e aspetta una decisione di Tid.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ BE/FE | Il fornitore: la colonna dell'azienda nella ricerca, i test che si saltano (2026-12-27) | §1, §4 | — |
| 2 | ✅ BE/FE | Il cliente: l'avviso sull'indirizzo e la scelta «solo per questa / per tutte» (2026-12-27) | §2, §4 | — |
| 3 | ✅ Tid | Collaudo a video (2026-12-27); i difetti trovati lì sono corretti (§4.2) | §3 | — |
| 4 | ✅ | La suite intera (vitest dal BE/FE, Django da Tid) e l'archiviazione (2026-12-27) | — | — |

**Decisioni aperte di Tid:** nessuna qui; una nel registro dei residui.

> **Origine:** il residuo di [brief-db-fornitore-per-azienda](brief-db-fornitore-per-azienda.md), chiuso il 2026-12-27 (§10.5). Le due parti
> sono indipendenti: stanno insieme perché nascono dallo stesso giro DB.
>
> **Brief vicini verificati:** [clienti-temi-aperti](../../work-in-progress/clienti-temi-aperti.md) (subentro, disdetta, conto padre: stesso drawer, altri
> comportamenti, non iniziato).
>
> **Guide verificate:** `gestione-degli-indirizzi` e `generazione-cliente` descrivono già la regola del §2; `configurazione-liste`
> §11.6 è coerente (esiti nel §10.6 del brief DB). Le pagine `backend/` toccate si allineano in questo giro.

## 0. Il piano

* [x] §1, il fornitore (2026-12-27)
* [x] §2, il cliente (2026-12-27)
* [x] §3, il collaudo a video (Tid, 2026-12-27)
* [x] la suite intera e l'archiviazione (2026-12-27)

## 1. Il fornitore

* **La ricerca universale:** `SearchDrawer.vue` aggiunge la colonna dell'azienda alle righe del fornitore
  (`emittente_ragione_sociale`).
* **Test che si saltano da soli:** senza tipi obbligatori per `FO`, `test_creazioni_dalle_madri_db.py` (righe 232, 264, 318) e
  `test_tipi_indirizzo_proponibili_db.py` (riga 236) fanno `skipTest`: verdi senza verificare. Il requisito va costruito dal test, o
  il caso spostato sul cliente.
* **Censisci i lettori** degli indirizzi del ruolo che contano su «un fornitore ha un indirizzo di fatturazione»: dal 2026-12-27 non è
  più obbligatorio, e chi cerca un indirizzo scende su quello del soggetto.

## 2. Il cliente

**La regola, decisa da Tid (2026-12-27):** se il soggetto è già cliente, l'indirizzo scritto col nuovo cliente vale solo per la fornitura
nuova. L'interfaccia avvisa che ce ne sono altre e chiede se vale per tutte. Tutto resta **dentro la stessa azienda**. Il DB lo fa già: finché
il video non chiede, vale «solo per questa».

* **Il drawer del cliente, l'avviso** (D-F-7, [§10.4](brief-db-fornitore-per-azienda.md)): alla scelta di un soggetto che è già cliente, il form dell'indirizzo dice quali
  altre utility ha **con l'azienda su cui si lavora** e chiede «solo per questa» (predefinito) o «per tutte». «Per tutte» manda
  `tutte_le_forniture: true` nell'elemento di `indirizzi` di `POST` del cliente (`indirizzo_per_madre` la lascia già passare). Le utility
  le dà già il ramo `CL` di `script.fn_get_search_detail`, ma le sue righe **non dicono l'azienda**: a un operatore bastano, perché vede
  solo la sua; per il super amministratore la lettura va ristretta nel repository con `script.fn_get_ba_emittente_sr_id` sul billing
  account, come fa già l'elenco dei clienti (`clienti_repository.py`). Chiuso lo dice `stato_codice_interno` (`CH`, `CM`, `CW`, `CF`), non
  `data_chiusura`. Se le altre forniture sono solo di un'altra azienda, nessuna domanda.
* `E_INDIRIZZO_RUOLO_TIPO_GIA_PRESENTE` può ora arrivare anche dalla creazione del cliente, su un'istanza esistente che ha un altro
  indirizzo o un altro cliente non chiuso (D-F-8, [§10.8](brief-db-fornitore-per-azienda.md)): si passa con `tutte_le_forniture` o con un'istanza nuova.
* **Censisci i lettori** degli indirizzi del cliente che leggono il solo indirizzo del ruolo senza passare dalla fornitura.

## 3. Le prove

* **Test da rilanciare:** `test_indirizzi_obbligatori_db`, `test_assegna_ruolo_indirizzi_db`, `test_clienti_fornitori_scrittura_db`,
  `test_search_detail_non_trovato_db`, `test_ricerca_full_db`, `test_liste_configurabili_seed`, `test_provisioning_sviluppo_db`.
* **Nuovo, come operatore:** «per tutte» sotto la row level security, che i pgTAP del DB provano da proprietario.

**A video:**

1. Un soggetto mai cliente: nessuna domanda.
2. Già cliente con la stessa azienda, «solo per questa»: l'altra fornitura tiene il suo indirizzo.
3. Lo stesso, «per tutte»: cambiano tutte quelle non chiuse.
4. Già cliente solo di un'altra azienda: nessuna domanda, e di là non cambia niente.
5. La ricerca di un fornitore di due aziende, da super amministratore: due righe, ciascuna con la sua azienda.

## 4. Il giro BE/FE (2026-12-27)

### 4.1 Che cosa è cambiato

* **La ricerca:** la colonna «Azienda» sta in `SearchDetailTable.vue` (le righe del fornitore), non in `SearchDrawer.vue`.
* **Le altre forniture:** rotta nuova `GET /clienti/altre-forniture/?soggetto_id=`, e non il ramo `CL` di
  `script.fn_get_search_detail`: è una lettura delle anagrafiche, e le regole restano quelle di `fn_crea_cliente`, chiamate dal
  repository (`fn_get_ba_nuovo_emittente_sr_id`, `fn_get_ba_emittente_sr_id`, `fn_stati_cliente_chiusi`). Nessun codice di stato è
  ricopiato nel backend o nel frontend.
* **Il drawer:** la domanda sta sopra il form dell'indirizzo, nomina utility e conto, parte da «solo per questa fornitura» e torna lì
  se cambia il soggetto. La scelta è una e vale per ogni indirizzo compilato. Il Salva aspetta la lettura; se fallisce, l'errore va a
  video e si salva «solo per questa».
* **`tutte_le_forniture` non booleano:** 400 col campo dal service (la madre lo tratterebbe da errore di chi la chiama).

⚠️ **Precisazione al §2:** con un'azienda scelta la RLS restringe anche il super amministratore. Vede tutte le aziende solo in «Tutti
gli emittenti», dove il cliente non si crea.

### 4.2 I test

* I quattro controlli che si saltavano ora scrivono il loro requisito (`tests/db/_matrice_indirizzi.py`, estratto da
  `test_indirizzi_obbligatori_db`).
* Un quinto era **rosso**, non saltato: `test_fornitore_privato_coi_soli_obbligatori_della_natura`. Stessa causa, stesso rimedio.
* Nuovo, come applicazione sotto la RLS: `test_altre_forniture_e_indirizzo_per_tutte` (due aziende, una fornitura chiusa, il super
  amministratore, le due scelte).
* ⚠️ I moduli che scrivono la matrice non girano in parallelo fra loro sullo stesso DB: l'id è `max + 1`, e va in deadlock.

* **`/verifica` (2026-12-27), un difetto corretto:** salvato con «per tutte», il passaggio del drawer in modifica azzerava la scelta dopo
  la fotografia, e il form appena salvato risultava modificato finché il dettaglio non arrivava (per sempre, se la lettura falliva).
  Ora in modifica la scelta non si tocca (`ClienteDrawer.spec`, prova 17).

* **Dal collaudo a video (Tid, 2026-12-27), un difetto corretto:** da una scheda in modifica a «Nuovo», la ricerca del soggetto si
  rimontava già aperta e non leggeva la config del ruolo: ogni soggetto spento, senza un motivo. Valeva per tutti i drawer che nascono
  da un soggetto, dal 2026-11-30. Ora `SoggettoResolver` la legge anche al montaggio (`SoggettoResolver.spec`, prova 10).

* **Il controllo sugli altri drawer (chiesto da Tid, 2026-12-27), un difetto corretto (classe A):** fornitore, vettore, PSP, reseller,
  operatore ed emittente, in modifica, non svuotavano la scheda di prima e accettavano una risposta in ritardo. Chiusa la scheda di A e
  aperta quella di B, i dati di A potevano restare a video e finire salvati su B. Ora il form si svuota prima della lettura, la risposta
  vecchia si scarta (`useFetchVersion`) e il Salva aspetta il dettaglio. Se non si legge, l'errore va in toast, anche per il cliente.

### 4.3 Il censimento dei lettori

| Lettore | Esito |
| --- | --- |
| Indirizzi dei documenti (`_indirizzi_repo_mixin.py`) e della fattura (`pipeline_repository.py`) | **non ne dipende**: li risolve il DB, con la fornitura; la stampa legge la copia del documento |
| Lista degli indirizzi del ruolo (`views_indirizzi_ruolo.py`) | **non ne dipende**: cascata fornitura, ruolo, soggetto; il drawer del cliente e i documenti passano l'istanza |
| Badge del cliente nuovo (`SoggettoPreviewBadges`, anteprima) | **non ne dipende**: mostra il ruolo, la fornitura non c'è ancora |
| Fornitore: scheda e nascita | **non ne dipende**: nessuno pretende la fatturazione, la lista scende sul soggetto |
| `script.fn_get_search_detail`, ramo `CL` [DB] | **da decidere**: mostra l'indirizzo fisico dell'istanza, poi quello del ruolo. Un indirizzo scritto sulla sola fornitura (residenza, domicilio fiscale) non si vede |

⚠️ Passato al registro dei residui alla chiusura (2026-12-27).

**Per Tid:** l'ultimo punto è di sola lettura (classe C). Si aggiunge la fornitura alla ricerca, al prossimo giro DB che tocca la
funzione, oppure si lascia com'è?
