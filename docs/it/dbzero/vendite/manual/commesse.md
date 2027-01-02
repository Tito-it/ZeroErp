## 📘 Documentazione Concettuale – Tabella `vendite.commesse`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.stati_commessa](/dbzero/vendite/tabelle/stati_commessa) — gli stati, e che cosa permettono
> * [vendite.transizioni_stati_commessa](/dbzero/vendite/tabelle/transizioni_stati_commessa) — i passaggi ammessi
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — le righe della commessa
> * [vendite.commesse_sorgenti](/dbzero/vendite/tabelle/commesse_sorgenti) — i documenti che l'hanno riempita
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_or_create_commessa](/dbzero/vendite/funzioni/fn_get_or_create_commessa) — trova la commessa giusta, o la crea
> * [vendite.fn_get_commessa_stato](/dbzero/vendite/funzioni/fn_get_commessa_stato) — la testata e i contatori delle righe
> * [vendite.fn_cambia_stato_commessa](/dbzero/vendite/funzioni/fn_cambia_stato_commessa) — il verbo di stato
> * [vendite.trgfn_commesse_guard_chiave_immutabile](/dbzero/vendite/funzioni/trgfn_commesse_guard_chiave_immutabile) — ferma le condizioni di pagamento
>
> Guide:
>
> * [Gestione commesse](/guide/gestione-commesse) — la commessa dal push alla fattura
> * [Numerazione documenti e codici](/guide/numerazione-documenti-e-codici) — il codice e il progressivo

---

### 🎯 Scopo Principale

La testata della commessa: il contenitore in cui il lavoro dei documenti di vendita si raccoglie prima di diventare fattura. Dice per chi
è il lavoro, chi lo fattura, con quali regole, e a che punto è.

Sta in mezzo al percorso: il documento va in commessa, le righe di commessa diventano attività fatturabili, e da quelle nasce la fattura.

---

### ⭐ Una commessa è la sua chiave

Undici elementi dicono quale lavoro può stare insieme: il cliente, l'utility, l'azienda, il tipo di commessa, la politica di fatturazione, la
fatturazione immediata, la priorità, le due date della competenza, il termine e la modalità di pagamento. Due documenti che ne hanno anche
uno solo diverso vanno in commesse diverse.

Termine e modalità di pagamento non si cambiano più quando la commessa ha delle righe.

---

### Lo stato

Nasce nello stato iniziale del vocabolario, messo dal trigger della nascita, e cambia solo passando da un verbo, lungo la matrice dei
passaggi. Che cosa si può fare in uno stato lo dicono i segnali di `vendite.stati_commessa`.

---

### L'azienda è quella del cliente

L'emittente non si sceglie: si ricava dal billing account, ed è ciò che decide chi vede la commessa. È sempre presente. Un guard rifiuta un
emittente che non è quello del cliente, e un altro i documenti di un'azienda diversa.

L'utility deve essere fra quelle che l'azienda gestisce.

---

### Il codice, e da dove viene

Il codice è composto dal registro dell'azienda: la sigla dell'azienda, l'anno, il progressivo. È unico **da solo**, in tutto il database:
porta la sigla dell'azienda, quindi non si ripete fra aziende. Gli altri documenti sono unici solo dentro il loro registro.

Registro, anno e progressivo stanno anche in tre colonne. ⭐ **Non sono un doppione del codice**: dentro una stringa quelle informazioni
erano una convenzione di chi la compone, e per interrogarle bisognava spezzare il testo. Un test confronta la stringa con le colonne.

⚠️ Le tre colonne possono essere vuote: una commessa che non nasce dalla funzione che la crea non ha un registro. Il progressivo dà l'ordine
dentro registro e anno, che la stringa non dà più quando le cifre aumentano. È vuoto se il codice non viene dal registro; che registro e
anno ci siano non basta a dirlo.

Codice, registro, anno e progressivo non si modificano.

---

### La commessa leggibile

Un codice non basta a riconoscere una commessa in una lista. Per questo ha anche:

* una **descrizione**, cioè l'oggetto in parole, facoltativa;
* la **data di apertura**, che per una commessa nuova è oggi nel fuso dell'azienda, ed è sempre presente;
* un **responsabile**, che è una risorsa umana e non un ruolo qualsiasi, facoltativo.

⚠️ **La data di apertura non è la competenza.** La competenza è il periodo del lavoro: con una colonna sola si risponderebbe a due domande
diverse.

⚠️ **Una persona responsabile di una commessa non si può disattivare**, nemmeno se la commessa è chiusa. Per liberarla si cambia il
responsabile.

---

### ⚠️ Che cosa oggi non copre

* **La chiave è protetta solo in parte.** Con le righe dentro si possono ancora cambiare il tipo, la politica di fatturazione, la fatturazione
  immediata, la priorità, il periodo di competenza e l'utility: la commessa non corrisponde più alla chiave che l'ha generata (CO-10).

---

### Codici errore

* `E_CODICE_NON_MODIFICABILE` — si cambia il codice, il registro, l'anno o il progressivo.
* `E_COMMESSA_CHIAVE_IMMUTABILE` — si cambiano le condizioni di pagamento di una commessa con righe.
* `E_COMMESSA_STATO_TRANSIZIONE_INVALIDA` — il passaggio di stato non è ammesso.
* `E_DOC_STATO_SOLO_DAL_VERBO` e `E_DOC_STATO_INIZIALE_NON_VALIDO` — lo stato scritto senza un verbo, o alla nascita diverso da quello
  iniziale.

---

### Test

* `db/pgtap/vendite/test-commesse-schema-v1.sql` — la struttura.
* `db/pgtap/vendite/test-commessa-chiave-numerazione-v1.sql` — il codice confrontato con registro e anno.
* `db/pgtap/vendite/test-commesse-emittente-invariante-v1.sql` — l'azienda derivata dal cliente.

---

### Note di migrazione

* 2026-08-01 — le condizioni di pagamento entrano nella chiave.
* 2026-09-02 — arrivano registro e anno; dal 2026-12-25 anche il progressivo.
* 2026-09-13 — arrivano descrizione, data di apertura e responsabile. Le commesse che c'erano già hanno come data di apertura il giorno in
  cui la riga è stata scritta (brief-db-modifiche-certe-ciclo-vendita-e-articolo).

---

{% include-markdown "signature-core.md" %}
