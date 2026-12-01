> **Ultimo aggiornamento**: 2 dicembre 2026

### 🎯 A che cosa serve una tabella di `storico`

Ogni tabella di questo schema è l'**archivio temporale** di una tabella di uno schema
principale. Non contiene dati suoi: conserva **com'era** una riga prima di ogni cambio o
cancellazione.

Serve a rispondere a tre domande che sulla tabella viva non hanno risposta:

* *com'era questo record il giorno X?*
* *chi e quando l'ha cambiato?*
* *questa riga è stata cancellata, e cosa conteneva?*

⚠️ **La descrizione del contenuto sta nella tabella di origine.** Qui le colonne di dominio
non sono documentate una per una: sono le stesse della fonte, congelate dentro `snapshot`.
Il rimando in testa a ogni pagina porta al documento giusto.

---

### Come si popola

Non ci scrive nessuno a mano. La alimenta il trigger generico
`script.trgfn_storico_generic('<fonte>_id')`, agganciato **sulla tabella di origine** come
`trg_<tabella>_z90_storico_upd_dlt`, `AFTER UPDATE OR DELETE` per riga: la versione è la
riga com'è salvata, finita da tutti i `BEFORE` e con le colonne generate calcolate.

⭐ **Lo scrive solo il trigger, come proprietario.** Il trigger è `SECURITY DEFINER`:
l'applicazione modifica la tabella di origine, e la versione la scrive il trigger per lei.
Sulle tabelle di `storico` l'applicazione ha il solo `SELECT`: non può aggiungere una
versione, cambiarne una o cancellarla. La garanzia è il privilegio, non l'abitudine di chi
scrive. Il perché e il limite sono nella guida
[Storicizzazione delle tabelle](/guide/storicizzazione-tabelle), §«Chi scrive lo storico».

⚠️ **`UPDATE OR DELETE` — non `INSERT`.** È la conseguenza da tenere a mente: lo storico
registra lo stato **precedente** a ogni modifica, quindi **la nascita di una riga non è
tracciata**. La prima riga di storico compare al primo aggiornamento che cambia la riga, e
contiene i valori originali. Una riga creata e mai più cambiata non ha storia.

⚠️ **Un salvataggio che non cambia niente non lascia versioni.** Il trigger confronta la riga
prima e dopo senza le colonne che il database riscrive da sé a ogni salvataggio
(`data_update`, `user_update`, `tx_id`: [script.fn_colonne_tecniche](/dbzero/script/funzioni/fn_colonne_tecniche)).
Se il resto è uguale, la versione aperta resta quella di prima.
Per questo la versione aperta dice l'**ultimo cambio** della riga, mentre `data_update` e
`user_update` della tabella di origine dicono l'**ultimo salvataggio**: possono non
coincidere.

⚠️ **Quali tabelle hanno lo storico lo dice il registro**
[config.storico_set_storicizza](/dbzero/config/tabelle/storico_set_storicizza), non la riga. Una
tabella registrata lascia una versione a ogni modifica che cambia la riga e a ogni cancellazione;
una fuori registro non ne lascia. Una tabella di storico può quindi smettere di crescere perché la sua madre è uscita dal
registro: le versioni scritte restano, e non ne arrivano altre. Nessuna scrittura
dell'applicazione apre un buco nella storia di una tabella registrata.

⚠️ **Un documento ha storia dall'emissione, non dalla bozza** (classe `E` del registro). La
bozza è lavoro: lo storico di un preventivo, un ordine, un DDT, un reso o una fattura di
vendita, e delle loro righe, parte quando il documento diventa un fatto (per la fattura,
quando il fiscale si congela), e la prima versione vale da quel momento, non «da sempre». Una
bozza cancellata non lascia niente; un documento tornato in bozza lascia un vuoto fra due
versioni. La regola, caso per caso, sta nella guida
[Storicizzazione delle tabelle](/guide/storicizzazione-tabelle), §«Un documento si storicizza
dall'emissione». Gli ordini e i DDT d'acquisto, gli inventari, le rettifiche e i trasferimenti di magazzino
([magazzino.inventari](/dbzero/magazzino/tabelle/inventari) e gli altri due) e le versioni di
template restano in classe `C`.

---

### La struttura, uguale per tutte

| Colonna | Che cosa contiene |
|---|---|
| `id` | chiave tecnica dello storico (sequenza propria) |
| `<fonte>_id` | la riga di origine a cui la versione si riferisce |
| `snapshot` (`jsonb`) | **la riga com'era**, per intero |
| `change_type` / `tipo_operazione` | che tipo di cambiamento l'ha generata |
| `valid_from` / `valid_to` | l'intervallo in cui quella versione è stata quella corrente |
| `tx_id` | la transazione che ha prodotto il cambiamento. La scrive `dbops.trgfn_tx_id_managed`, montato su ogni tabella di storico come sulle madri |
| `user_insert` / `data_insert` | chi e quando: l'**operatore**, con la stessa regola della madre (il nome che il backend dichiara, altrimenti l'utente di connessione) |
| `ruolo_sessione` | da quale **porta del database** è passata la scrittura (l'utente di connessione); vuota nelle versioni scritte prima che esistesse |

⭐ **Il dato di dominio vive dentro `snapshot`, non in colonne proprie.** È ciò che rende lo
storico immune all'evoluzione della tabella viva: se domani la fonte guadagna o perde una
colonna, l'archivio non va migrato — gli snapshot vecchi restano leggibili così com'erano.

Il prezzo è che si interroga con gli operatori JSONB (`snapshot->>'colonna'`), non con SQL
piano, e che **nessun vincolo garantisce che il contenuto di `snapshot` corrisponda alla
struttura attuale** della fonte.

---

### Come si legge

Per ricostruire lo stato a una certa data si cerca la versione il cui intervallo
`[valid_from, valid_to)` contiene quel momento. `valid_to` nullo indica la versione più
recente archiviata — **non** la riga viva, che sta nella tabella di origine.

⚠️ Per la riga **corrente** non si guarda qui: si guarda la fonte. Lo storico contiene solo
ciò che è già stato superato.

---

### Note comuni

* **Le versioni non si riscrivono.** Il trigger chiude solo `valid_to` della versione
  aperta, quando ne scrive una nuova; il contenuto di una versione non cambia più, e una
  versione non si cancella. Lo garantisce il privilegio: l'applicazione legge soltanto. Un
  archivio riscrivibile non varrebbe come archivio.
* **Lo storico sopravvive alla fonte.** Se la tabella viva viene rimossa, il suo storico resta
  — ed è corretto: i dati archiviati non diventano meno veri perché la struttura che li
  produceva non c'è più.
* **`tx_id` è la chiave di correlazione** fra le righe archiviate dalla stessa operazione,
  anche su tabelle diverse: le versioni scritte nella stessa transazione portano lo stesso
  valore, lo stesso delle righe della madre.
