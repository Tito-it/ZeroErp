## 📘 Documentazione Concettuale – Trigger function `dbops.trgfn_tx_id_managed`

> **Ultimo aggiornamento**: 1 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [dbops.transaction_ids](/dbzero/dbops/tabelle/transaction_ids) — il registro in cui si verifica l'id della sessione
> * [config.parameters](/dbzero/config/tabelle/parameters) — il parametro `tx_id_bypass_enabled`
>
> Approfondimento funzioni:
>
> * [dbops.fn_get_or_create_session_tx_id](/dbzero/dbops/funzioni/fn_get_or_create_session_tx_id) — dà l'id quando la sessione non ne ha
> * [dbops.fn_run_automations_tx_id](/dbzero/dbops/funzioni/fn_run_automations_tx_id) — monta questo trigger sulle tabelle
> * [script.fn_log_error_only](/dbzero/script/funzioni/fn_log_error_only) — registra gli avvisi senza sollevare
> * [script.fn_log_and_raise_error](/dbzero/script/funzioni/fn_log_and_raise_error) — registra e solleva gli errori veri
> * [script.uuid_nil](/dbzero/script/funzioni/uuid_nil) — la sentinella
>
> Guide:
>
> * [Transaction ID](/guide/tx_id_implementation_guide) — il disegno completo del `tx_id`
> * [Messaggi di errore e generazione log](/guide/Messaggi-di-Errore-e-Generazione-Log) — la convenzione `E_` / `W_`

---

### 🎯 Scopo Principale

Il trigger `BEFORE INSERT OR UPDATE` che dà a ogni riga di una tabella tracciata il **`tx_id`
della sua ultima scrittura**, come `data_update` e `user_update`: tutte le righe scritte nella
stessa transazione, inserite o modificate, portano lo stesso id. Se il chiamante ha scritto il
`tx_id` lo lascia com'è, altrimenti prende quello della sessione, verificato nel registro, o ne fa
generare uno.

Lo monta l'automazione dei transaction id su ogni tabella con una colonna `tx_id` di tipo UUID; il
nome del trigger viene dal modello della regola.

---

### ⭐ Un `tx_id` scritto dal chiamante esce subito

Il `tx_id` è scritto dal chiamante quando all'`INSERT` è valorizzato, o quando all'`UPDATE` è
**diverso** da quello che la riga aveva. Allora la funzione esce senza leggere il parametro del
bypass né toccare le funzioni di `script`: tutto il resto serve solo a calcolare il valore. È anche
ciò che permette al canale di log, che scrive soltanto `INSERT` col proprio `tx_id` e ha diritti sul
solo schema `dbops`, di scrivere senza fallire per permessi.

La normalizzazione della stringa vuota sta prima dell'uscita, ed è un ordine vincolante.

---

### ⭐ Un `UPDATE` che non cambia `tx_id` prende la transazione in corso

Su un `UPDATE` che non scrive `tx_id`, `NEW.tx_id` porta il valore vecchio, cioè la transazione
della scrittura precedente. La funzione non lo prende per un valore del chiamante: passa dai rami
qui sotto e assegna l'id della transazione in corso. Un `UPDATE` che riscrive apposta lo **stesso**
valore non si distingue da uno che non lo scrive, e prende anch'esso la transazione in corso.

Due conseguenze da sapere:

* ogni `UPDATE` di questo tipo legge il parametro del bypass e il registro, coi privilegi di chi
  scrive: la funzione non è `SECURITY DEFINER`;
* una migrazione gira senza canale di log, quindi le righe che modifica ricevono la sentinella
  `script.uuid_nil()`: l'ultima scrittura è di una transazione non tracciata.

Lo storico è `AFTER UPDATE` e fotografa la riga salvata: il trigger del `tx_id`, che è `BEFORE`,
scatta sempre prima di lui, quindi la versione nuova porta il `tx_id` della modifica.

---

### Quando il chiamante non ha scritto il `tx_id`

1. **Il bypass.** Si legge `tx_id_bypass_enabled` in `config.parameters`; se non accende il
   bypass, si legge sempre l'override di sessione `myapp.bypass_tx_id_check`. Con il bypass attivo nessun id si
   genera né si verifica: vale quello della sessione, o la sentinella nulla.
2. **L'id della sessione.** Se il GUC `dbops.tx_id` è pubblicato, deve esistere in
   `dbops.transaction_ids`: se c'è si usa.
3. **Nessun id in sessione.** Lo chiede a `dbops.fn_get_or_create_session_tx_id`, che lo genera e
   lo registra fuori transazione, o restituisce la sentinella se il canale non c'è.

⚠️ Se la riga `tx_id_bypass_enabled` manca dalla tabella dei parametri, il bypass vale **spento**:
la funzione scrive l'avviso `W_TXID_BYPASS_PARAMETRO_ASSENTE` nel log, non ferma la scrittura, e
l'override di sessione si legge comunque.

---

### ⚠️ L'id non registrato avverte, e non blocca

Se il GUC contiene un id che il registro non conosce, la funzione registra `W_TXID_NOT_REGISTERED`
e prosegue: è un avviso, come dice il prefisso. Il caso non dovrebbe presentarsi, perché
`dbops.fn_get_or_create_session_tx_id` pubblica solo id registrati: succede se qualcuno imposta il
GUC a mano.

La riga riceve la **sentinella** `script.uuid_nil()`, non l'id non registrato: il valore assegnato
è sempre quello calcolato dai rami, e il GUC non si rilegge alla fine. Un GUC che non è un uuid vale
assente, e l'id si genera come senza GUC. Col bypass, invece, il GUC pubblicato si usa così com'è:
il bypass è la deroga che salta la verifica.

---

### Codici errore

* `E_SQL_READ_TABLE` — la lettura di `config.parameters` fallisce (per esempio per permessi): è
  bloccante, e la scrittura della riga si ferma.
* `W_TXID_BYPASS_PARAMETRO_ASSENTE` — il parametro del bypass non c'è: il bypass vale spento;
  registrato, non sollevato.
* `W_TXID_NOT_REGISTERED` — l'id pubblicato nella sessione non è nel registro: registrato, non
  sollevato.
* `E_TXID_GENERATION` — la generazione dell'id fallisce con un errore: è bloccante.

---

### Test

* `db/pgtap/dbops/test-tx-id-coerenza-non-registrato.sql` — senza canale una scrittura tracciata
  riesce con la sentinella; un GUC forzato a un id non registrato non blocca la scrittura, e la
  riga porta la sentinella; con il
  bypass la scrittura riesce; un `tx_id` esplicito si conserva tale e quale, anche con il GUC
  avvelenato; l'uscita anticipata sta prima della lettura dei parametri.
* `db/pgtap/dbops/test-tx-id-ultima-scrittura-v1.sql` — in tre transazioni simulate (id registrati
  e pubblicati a turno nel GUC, quindi verde anche in CI): un `UPDATE` che non scrive `tx_id`
  prende la transazione in corso; una riga inserita e una aggiornata nella stessa transazione, su
  due tabelle, portano lo stesso id; un `tx_id` diverso dal vecchio si tiene, anche col GUC
  avvelenato; `tx_id = NULL` e lo stesso valore riscritto prendono la transazione in corso; GUC non
  registrato e bypass danno la sentinella come all'`INSERT`; su ogni tabella con storico il trigger
  del `tx_id` scatta prima di quello dello storico.
* `db/pgtap/dbops/test-tx-id-bypass-parametro-assente-v1.sql` — senza la riga del parametro il
  corpo scrive `W_TXID_BYPASS_PARAMETRO_ASSENTE` (non più un codice `E_`), porta il bypass a
  spento, e una scrittura tracciata passa col bypass di sessione; il codice è registrato come
  avviso.

---

### Note di migrazione

* 2026-07-22 — il ramo dell'id non registrato avverte e prosegue: prima sollevava, perché usava la
  funzione che registra e solleva al posto di quella che registra soltanto, e la riga che assegnava
  la sentinella era irraggiungibile. La discrepanza c'era fin dalla prima versione
  (`brief-db-coerenza-tx-id-non-registrato`).
* 2026-07-24 — l'uscita anticipata sale in testa: prima la funzione faceva tutto il giro anche per
  le righe che portavano il proprio `tx_id` (`brief-db-tx-id-uscita-anticipata`).
* 2026-11-08 — l'assegnazione finale non rilegge più il GUC: prima l'id non registrato vinceva
  sulla sentinella, e un GUC malformato faceva fallire la scrittura (`20261109-58`,
  brief-db-revisione-dbops D12-bis).
* 2026-11-08 — senza la riga del parametro il bypass vale spento e l'override di sessione si
  legge: prima il bypass restava indefinito, l'override si ignorava, e si scriveva
  `E_ERRORE_PARAMETRI_TABELLA`, un codice `E_` che non fermava niente.
* 2026-11-29 — un `UPDATE` che non cambia `tx_id` prende la transazione in corso: prima l'uscita
  anticipata prendeva il valore vecchio per un valore del chiamante, e la riga teneva la
  transazione in cui era nata (`20261128-33`, brief-db-tx-id-segue-ultima-modifica).

---

{% include-markdown "signature-core.md" %}
