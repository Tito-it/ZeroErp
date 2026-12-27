# Brief DB + BE/FE — Le azioni dei documenti di vendita: un contratto solo, e due richieste ereditate

## ⏭️ Chi riparte — aggiornato al 2026-12-27

**Riparte: la sessione DB**, con le tre descrizioni di seed (passo 6), che non aspettano nessuno. Il cantiere del §2 è **deciso,
non iniziato**: parte con le azioni dei documenti d'acquisto (D-CV-3). Il **BE/FE** ha finito le due richieste del §1
(2026-12-27, §1.3) e riparte solo dopo il passo 4.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | team BE/FE | ✅ La ristampa del lotto inviato (2026-12-27) | §1.1, §1.3 | — |
| 2 | team BE/FE | ✅ La consultazione degli errori mostra la frase composta e i valori (2026-12-27) | §1.2, §1.3 | — |
| 3 | Tid | ✅ Le scelte D-CV-1 … D-CV-3 (2026-12-27) | §2.2 | — |
| 4 | sessione DB | Il building block e le otto funzioni | §2 | le azioni dei documenti d'acquisto, o un altro lavoro che riapre le otto funzioni |
| 5 | team BE/FE | I lettori del contratto nuovo, censiti prima di cominciare | §2.3 | 4 |
| 6 | sessione DB | Tre descrizioni di seed rimaste indietro | §1.3 | —, non blocca |
| 7 | sessione DB | Archiviazione | — | 5, 6 |

**Decisioni aperte di Tid:** nessuna.
**Da committare:** niente (2026-12-27); il lavoro BE/FE del §1 è su `dev/backend-tid`.

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-27. **A chi:** Tid, team DB, team BE/FE.
> **Origine:** la chiusura di [brief-db-revisione-script](../work-done/2026/brief-db-revisione-script.md): Q-S-4 (accolta da Tid il 2026-12-20 come
> cantiere a sé, in un brief nuovo alla chiusura) e le due richieste al BE/FE che quel brief lascia aperte (C1-3 e Q-S-17).
> **Brief vicini verificati:** nessuno in `work-in-progress/` tratta le azioni dei documenti di vendita.
> [analisi-simmetria-acquisti-vendite](analisi-simmetria-acquisti-vendite.md) e
> [brief-db-acquisti-allineamento-tabelle](brief-db-acquisti-allineamento-tabelle.md) preparano le tabelle d'acquisto: le loro
> azioni nasceranno sul building block di qui, se c'è già.
> **Guide verificate** (`scripts/guide_coinvolte.py`, sei): `modello-documento-di-vendita`, `gestione-preventivi`,
> `gestione-offerte-commerciali`, `gestione-ordini`, `gestione-ddt`, `gestione-commesse` nominano le funzioni. L'esito si scrive
> alla ripresa, prima dell'analisi. La regola della forma sta in `linee-guida-sql` §12.

## 1. Le due richieste ereditate

### 1.1 La ristampa del lotto inviato (C1-3)

**La decisione** (Tid, 2026-12-26): la ristampa massiva resta anche sul lotto `INVIATA`, che ha le stesse fatture numerate del
`DEFINITIVA`. Il DB è applicato (`20261226-95`, `-96`): la regola sta in `script.fn_lotto_ristampabile(stato_doc_fiscale_id)`.
⚠️ Finché il BE non segue, sul lotto inviato il pulsante del dettaglio compare e il servizio rifiuta con
`E_LOTTO_NON_RISTAMPABILE`.

1. `backend/apps/vendite/db/vendite_repository.py`: `ristampabile` della lista da
   `script.fn_lotto_ristampabile(fl.stato_doc_fiscale_id)`, al posto del confronto con `STATO_DEFINITIVA`;
2. `backend/apps/vendite/services/pipeline_service.py`, `ristampa_lotto`: il rifiuto dallo stesso predicato, non da
   `_get_lotto_in_stato(DEFINITIVA)`; restano la visibilità del lotto (404) e il codice `E_LOTTO_NON_RISTAMPABILE`;
3. i test `test_lotto_azioni_permesse_db.py` (il 5 oggi si aspetta la sola `DEFINITIVA`) e
   `test_numerazione_esiti_service.py`; la descrizione di `ApiFatturazioneRistampaLotto` in `views.py`;
4. frontend: niente nella logica, legge già `ristampabile` e le azioni del dettaglio.

### 1.2 La consultazione degli errori (Q-S-17)

Il registro degli errori conserva i **valori**, e la frase si compone alla lettura, nella lingua di chi legge. Il DB è applicato
(`20261226-79 … -84`). Senza queste modifiche la consultazione resta com'è, coi `%s` a video.

1. `backend/apps/core/db/dbops_repository.py`, `list_error_logs`: `messaggio`, `causa` e `soluzione` vengono da
   `script.fn_messaggio_errore_composto(m.codice, e.valori)`, in `CROSS JOIN LATERAL`, e si aggiunge `e.valori`. La lingua è
   quella di sessione, che il middleware imposta già. ⚠️ La funzione si aggancia **dopo** la paginazione (la pagina in una
   sottoquery con `ORDER BY` e `LIMIT`, poi il `LATERAL`, poi lo stesso `ORDER BY`): agganciata prima, il conteggio la
   eseguirebbe su tutto il registro. Filtri, conteggio di ripiego e `codice` restano com'erano;
2. `backend/apps/core/types.py`, `ErrorLogRow`: `valori`, un elenco di testi o `None`;
3. i test `test_dbops_error_log_repository.py` e `test_error_log_api.py`; la pagina
   `docs/it/backend/amm-software/manual/api_error_log.md`;
4. `frontend/src/amministrazione/components/ErrorLogDettaglioDrawer.vue`: i valori **sempre** accanto alla frase, con `None`
   («non registrati») distinto dall'elenco vuoto («nessuno»); le chiavi in `it.json` e `en.json`;
5. l'export passa da `list_error_logs` e segue da sé; decidere se il file porta anche i valori;
6. niente su `error_manager.py`: continua a passare un elenco vuoto;
7. solo commenti: `apps/core/db/presidi_repository.py` e `apps/core/middleware/user_language_middleware.py` citano
   `fn_get_messaggio` come sede della lingua. La sede è `script.fn_messaggio_errore_riga`.

### 1.3 Che cosa è stato fatto (BE/FE, 2026-12-27)

* **Ristampa.** `ristampabile` della riga di lotto viene da `script.fn_lotto_ristampabile`, e `ristampa_lotto` accetta o rifiuta
  leggendo quel campo: una lettura sola per il pulsante e per il rifiuto. Il test sul DB vero prova anche il lotto `INVIATA`.
* **Errori.** Fatti i punti 1-4 e 7. La frase è provata sul DB vero su righe costruite: con un valore, senza valori registrati,
  con l'elenco vuoto e nella lingua della sessione.
* **L'export (punto 5): i valori non hanno una colonna loro.** La frase composta li contiene già. Se servisse, la colonna nasce
  dal seed di `ui.lista_colonna`, quindi dal DB.
* **Guide:** `Messaggi-di-Errore-e-Generazione-Log` e `fatturazione` erano indietro e sono aggiornate; con loro le tre pagine
  `docs/it/backend/**/manual/` e il catalogo dei building block.
* **Al DB, classe C:** tre descrizioni di seed dicono ancora la regola vecchia. In `ui.lista_colonna`, lista 78, `messaggio`
  («la frase a catalogo»); in `config.codici_errore` e `config.messaggi_errore`, `E_LOTTO_NON_RISTAMPABILE` («lotto non
  DEFINITIVA», «il lotto non è definitivo»). Dopo il cambio il BE rigenera policy e ripieghi.

## 2. Il cantiere: le otto funzioni delle azioni

Le azioni che un documento propone (Emetti, Annulla, Chiudi…) le dicono otto funzioni: `script.fn_available_actions_preventivo`,
`_offerta`, `_contratto`, `_ordine`, `_ddt`, `_reso`, `_commessa`, `_lotto`. Ripetono la stessa ossatura: leggono lo stato, prendono
i passaggi permessi da `script.fn_doc_azioni_permesse`, compongono la stessa azione e calcolano gli stessi flag. È la regola del 2
su otto copie, e le copie rispondono già in modi diversi. Le tre di magazzino hanno un modello loro e restano fuori.

### 2.1 Dove divergono (riletto sulla doc autogenerata il 2026-12-27)

| La stessa domanda | Risposte |
| --- | --- |
| `can_change_state` | offerta, contratto, ordine, ddt e reso contano anche le azioni spente; commessa e lotto solo quelle accese; il preventivo non emette la chiave |
| `reason` e `reason_key` sull'azione | ci sono su sei; mancano su commessa e lotto, che portano solo `reasons` |

Dal censimento del 2026-12-20, da riverificare alla ripresa:

* `reasons` vale `null` nel reso quando non spegne niente, `[]` altrove;
* il motivo «documento senza righe» ha `codice` vuoto nel contratto e un codice suo nell'ordine;
* l'ordine dei motivi cambia: ordine e preventivo mettono annullo, emissione, senza righe; il reso annullo, senza righe,
  emissione. Il primo motivo mostrato dipende quindi dal documento.

I motivi scelti dal nome dell'azione (lotto) e dal codice dello stato (commessa) sono già corretti: `20261226-96` e
`20261227-03`.

**Che cosa succede oggi a video.** Nel frontend `can_change_state` la usa per nome solo il drawer dei documenti interni di
magazzino (cercato il 2026-12-27): la divergenza su quella chiave non risulta visibile sui documenti di vendita. È un duplicato,
classe C, finché un lettore nuovo non ci conta.

### 2.2 Le scelte di Tid (decise il 2026-12-27)

| # | Domanda | Decisione |
| --- | --- | --- |
| D-CV-1 | `can_change_state`: conta anche le azioni spente? | **Sì**, come `linee-guida-sql` §12.2: la barra compare proprio per mostrare il pulsante grigio col suo motivo. Cambiano commessa, lotto e preventivo |
| D-CV-2 | In che ordine escono i motivi? | Uno solo per tutti: prima ciò che vieta l'annullo, poi l'emissione, poi «senza righe». Cambia il reso |
| D-CV-3 | Quando si fa? | Quando un lavoro riapre queste funzioni, per esempio le azioni dei documenti d'acquisto, che altrimenti sarebbero la nona copia |

### 2.3 Il percorso

1. Il building block dell'azione e dei flag, con un pgTAP che confronta le otto funzioni sulla stessa forma.
2. Le otto funzioni lo chiamano, nello stesso giro: nessuna copia resta.
3. ⚠️ Cambia un contratto letto dal BE/FE. Garanzia toccata: «`can_change_state` falso = niente da fare» su commessa e lotto. La
   richiesta è «censisci i lettori di `available_actions` e `can_change_state` che contano sulla forma di oggi», prima di
   cominciare.
4. Le pagine `manual/` delle otto funzioni, la tabella di `linee-guida-sql` §12.4 e le guide del «Guide verificate».
