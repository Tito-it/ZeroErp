## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_crea_cliente`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — la riga che la funzione fa nascere
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il conto del cliente, nuovo o esistente
>
> Approfondimento funzioni:
>
> * [script.fn_guard_campi_ammessi](/dbzero/script/funzioni/fn_guard_campi_ammessi) — il guard che rifiuta la chiave fuori elenco (`E_CAMPO_NON_AMMESSO`)
> * [anagrafiche.fn_crea_billing_account](/dbzero/anagrafiche/funzioni/fn_crea_billing_account) — il billing account nuovo, con la sua istanza
> * [script.fn_get_or_create_soggetto_ruolo](/dbzero/script/funzioni/fn_get_or_create_soggetto_ruolo) — il ruolo cliente, creato se manca
> * [anagrafiche.fn_crea_contatto](/dbzero/anagrafiche/funzioni/fn_crea_contatto) — il contatto del ruolo
> * [anagrafiche.fn_crea_indirizzi_ruolo](/dbzero/anagrafiche/funzioni/fn_crea_indirizzi_ruolo) — gli indirizzi del ruolo
> * [anagrafiche.fn_crea_indirizzo_ruolo](/dbzero/anagrafiche/funzioni/fn_crea_indirizzo_ruolo) — l'indirizzo di una sola fornitura
> * [script.fn_scrivi_riga_da_jsonb](/dbzero/script/funzioni/fn_scrivi_riga_da_jsonb) — la scrittura della riga dai campi
> * [anagrafiche.fn_stati_cliente_chiusi](/dbzero/anagrafiche/funzioni/fn_stati_cliente_chiusi) — quali stati sono chiusi
> * [anagrafiche.fn_update_cliente](/dbzero/anagrafiche/funzioni/fn_update_cliente) — il verbo gemello, per la modifica
>
> Guide:
>
> * [Generazione di un cliente](/guide/generazione-cliente) — il percorso della creazione
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — quale indirizzo usa una fornitura

---

### 🎯 Scopo Principale

`anagrafiche.fn_crea_cliente` fa di un soggetto un cliente in un'istruzione sola: il ruolo cliente (creato se
manca), il billing account, la riga del cliente, il suo contatto e i suoi indirizzi. Restituisce il cliente, il
billing account, l'istanza e il ruolo.

È la sede unica della creazione: la usano l'applicazione, le fixture dei test e il provisioning dei dati di
sviluppo.

---

### La fornitura: un billing account nuovo o uno esistente

* **Un billing account nuovo**: si indica la utility e i campi del conto (la categoria è obbligatoria). Il
  conto nasce con `anagrafiche.fn_crea_billing_account`, su un'istanza indicata o su una fittizia nuova coi
  campi dell'istanza. Si può chiedere anche l'**azienda** del conto: il conto si lega a quella, e il rifiuto
  arriva se l'azienda di chi lavora l'ha già legato a un'altra.
* **Un billing account esistente**: si indica il conto, e il cliente è suo, sull'istanza del conto se non se ne
  indica un'altra. Insieme a un conto esistente non si passano i campi di un conto o di un'istanza nuovi, né
  l'azienda.

Senza l'uno e senza l'altro la chiamata è malformata.

---

### Lo stato in cui nasce

* **Senza stato**, il cliente nasce attivo, con la data di attivazione del giorno operativo. Chi chiama può
  passare un'altra data di attivazione.
* **Con uno stato indicato** (per esempio un pre-contrattuale), le date sono di chi chiama, e le pretende
  `anagrafiche.trgfn_clienti_guard_stato_date`.

---

### I campi del cliente sono un elenco chiuso

Pagamento (termine e modalità), garanzia, servizio da fatturare, stato e date. Un campo assente o nullo prende
il valore predefinito della colonna; una chiave fuori elenco è rifiutata col suo nome (`E_CAMPO_NON_AMMESSO`).
La fornitura non è fra i campi: billing account, istanza e ruolo li decide la funzione.

La riga si rilegge a istruzione finita per il suo billing account, sotto la RLS di chi chiama: il conto appena
nato si vede solo dopo il legame all'azienda, che un trigger scrive alla fine dell'istruzione.

---

### Gli indirizzi: del ruolo o della fornitura

Lo stesso soggetto può essere cliente più volte, una per fornitura, anche con aziende diverse. Il ruolo è uno solo, e un suo
indirizzo vale per tutte le forniture che non ne hanno uno proprio, di qualunque azienda.

* **La prima volta** gli indirizzi si scrivono sul **ruolo**, con la copia degli obbligatori.
* **Se il soggetto è già cliente** (il ruolo ha già un altro conto) gli indirizzi del ruolo **non si toccano**: quello ricevuto si
  scrive sulla **fornitura che nasce**, anche se è di un tipo che il ruolo non ha.
* **Se chi scrive lo vuole per tutte**, l'elemento porta `tutte_le_forniture` a vero: l'indirizzo si scrive su ogni fornitura
  non chiusa del soggetto **con la stessa azienda**, al posto di quello che avessero. Le forniture con un'altra azienda non
  cambiano mai. Che una fornitura sia chiusa lo dice lo **stato** del cliente (`anagrafiche.fn_stati_cliente_chiusi`), non la
  data: un cliente ancora attivo con una chiusura futura riceve l'indirizzo, perché fino ad allora si fattura.

Un indirizzo uguale a quello che la fornitura userebbe già non si scrive. Fa eccezione il ruolo che ha conti anche con
un'altra azienda: la fornitura riceve comunque un indirizzo suo, così un'altra azienda non glielo può cambiare.

«Uguale» vuol dire lo stesso civico normalizzato, oppure gli stessi campi dell'indirizzo libero. Un indirizzo libero e un
civico sono sempre diversi, anche se si leggono allo stesso modo.

Una fornitura già esistente, che ha di suo un altro indirizzo di quel tipo, si cambia solo con `tutte_le_forniture`; senza, la
chiamata è rifiutata (`E_INDIRIZZO_RUOLO_TIPO_GIA_PRESENTE`).

⚠️ L'indirizzo di una fornitura è dell'**istanza**, e vale per ogni utility che ci sta sopra. Se il cliente nasce sull'istanza di un
altro cliente non chiuso, un indirizzo diverso da quello in uso cambierebbe anche il suo: la chiamata è rifiutata con lo stesso codice,
a meno che l'elemento porti `tutte_le_forniture`.

---

### Che cosa lascia agli altri

* **Il permesso** lo decide l'applicazione.
* **Le regole del cliente** le dicono i suoi trigger e vincoli: la utility che richiede il PDP, il PDP della
  stessa utility, un cliente per billing account, la chiave del cliente manuale.
* **Contatto e indirizzi** seguono le regole dei loro verbi; gli indirizzi obbligatori del ruolo si copiano dal
  primo indirizzo del ruolo, se mancano.

---

### ⚠️ Che cosa oggi non copre

* **In quali stati un cliente può nascere** il modello non lo dice: la funzione accetta qualunque stato con le
  sue date, perché il percorso degli stati vale solo per i cambi.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — `tutte_le_forniture` che non è vero o falso, soggetto mancante, campi che non sono oggetti, conto esistente insieme ai dati
  di uno nuovo o all'azienda, né conto né utility. Dal billing account nuovo, anche l'azienda chiesta diversa da
  quella a cui il conto è già legato.
* `E_CAMPO_NON_AMMESSO` — una chiave fuori elenco fra i campi del cliente (o del billing account, dal suo verbo).
* `E_SOGGETTO_RUOLO_NON_TROVATO` — il ruolo a cui il billing account nuovo dovrebbe appartenere non esiste.
* `E_INDIRIZZO_RUOLO_TIPO_GIA_PRESENTE` — l'istanza indicata ha già un altro indirizzo di quel tipo, o ci vive un altro cliente non chiuso
  che cambierebbe indirizzo.
* `E_ISTANZA_CONTO_GIA_PRESENTE` — dal guard del billing account: l'istanza indicata ha già quello della utility.
* `E_PDP_OCCUPATO` — dal guard del cliente: un altro cliente occupa il punto di prelievo in quel periodo.
* `E_MODIFICA_RISERVATA_AMMINISTRATORE` — uno dei due casi sopra, quando il conto o il cliente è di un'azienda che chi
  agisce non vede.

---

### Test

* `db/pgtap/anagrafiche/test-fn-crea-cliente-v1.sql` — il conto nuovo e quello esistente, con e senza sessione
  operatore, lo stato di nascita, le chiamate malformate, le chiavi fuori elenco, l'azienda chiesta; gli indirizzi
  del secondo cliente dello stesso soggetto (25-33).

---

### Note di migrazione

* 2026-10-18 — nasce, e prende il posto della creazione in più passi fatta dall'applicazione e degli
  inserimenti diretti delle fixture.
* 2026-12-27 — gli indirizzi di chi è già cliente si scrivono sulla fornitura, o su tutte quelle con la stessa azienda. Prima
  un tipo già presente si perdeva senza un avviso, e uno nuovo valeva anche per le altre forniture.

---

{% include-markdown "signature-core.md" %}
