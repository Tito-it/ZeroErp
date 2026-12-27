# Brief BE/FE — Gli indirizzi di chi è già cliente, e l'azienda del fornitore nella ricerca

> **Destinatario:** team BE/FE (`dev/backend-tid`).
>
> **Aperto il** 2026-12-27 · **Ultima revisione:** 2026-12-27

## ⏭️ Chi riparte — aggiornato al 2026-12-27

**Riparte: il team BE/FE.** Aperto, non iniziato. Il DB è applicato (`20261227-60`, `-61` e i CSV, Tid 2026-12-27).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | BE/FE | Il fornitore: la colonna dell'azienda nella ricerca, i test che si saltano | §1 | la PR del giro DB |
| 2 | BE/FE | Il cliente: l'avviso sull'indirizzo e la scelta «solo per questa / per tutte» | §2 | la PR del giro DB |
| 3 | Tid | Collaudo a video | §3 | 1, 2 |
| 4 | BE/FE | La suite intera e l'archiviazione | — | 3 |

**Decisioni aperte di Tid:** nessuna.

> **Origine:** il residuo di [brief-db-fornitore-per-azienda](../work-done/2026/brief-db-fornitore-per-azienda.md), chiuso il 2026-12-27 (§10.5). Le due parti
> sono indipendenti: stanno insieme perché nascono dallo stesso giro DB.
>
> **Brief vicini verificati:** [clienti-temi-aperti](clienti-temi-aperti.md) (subentro, disdetta, conto padre: stesso drawer, altri
> comportamenti, non iniziato).
>
> **Guide verificate:** `gestione-degli-indirizzi` e `generazione-cliente` descrivono già la regola del §2; `configurazione-liste`
> §11.6 è coerente (esiti nel §10.6 del brief DB). Le pagine `backend/` toccate si allineano in questo giro.

## 0. Il piano

* [ ] §1, il fornitore
* [ ] §2, il cliente
* [ ] §3, il collaudo a video
* [ ] la suite intera e l'archiviazione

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

* **Il drawer del cliente, l'avviso** (D-F-7, [§10.4](../work-done/2026/brief-db-fornitore-per-azienda.md)): alla scelta di un soggetto che è già cliente, il form dell'indirizzo dice quali
  altre utility ha **con l'azienda su cui si lavora** e chiede «solo per questa» (predefinito) o «per tutte». «Per tutte» manda
  `tutte_le_forniture: true` nell'elemento di `indirizzi` di `POST` del cliente (`indirizzo_per_madre` la lascia già passare). Le utility
  le dà già il ramo `CL` di `script.fn_get_search_detail`, ma le sue righe **non dicono l'azienda**: a un operatore bastano, perché vede
  solo la sua; per il super amministratore la lettura va ristretta nel repository con `script.fn_get_ba_emittente_sr_id` sul billing
  account, come fa già l'elenco dei clienti (`clienti_repository.py`). Chiuso lo dice `stato_codice_interno` (`CH`, `CM`, `CW`, `CF`), non
  `data_chiusura`. Se le altre forniture sono solo di un'altra azienda, nessuna domanda.
* `E_INDIRIZZO_RUOLO_TIPO_GIA_PRESENTE` può ora arrivare anche dalla creazione del cliente, su un'istanza esistente che ha un altro
  indirizzo o un altro cliente non chiuso (D-F-8, [§10.8](../work-done/2026/brief-db-fornitore-per-azienda.md)): si passa con `tutte_le_forniture` o con un'istanza nuova.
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
