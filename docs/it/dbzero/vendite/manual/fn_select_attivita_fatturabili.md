## 📘 Documentazione Concettuale – Funzione `vendite.fn_select_attivita_fatturabili`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) — le attività che seleziona e blocca
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — la riga di commessa, che dice il gruppo fatturabile
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il cliente, da cui utility ed emittente
> * [config.tipi_doc_fiscale](/dbzero/config/tabelle/tipi_doc_fiscale) — il tipo documento richiesto
>
> Approfondimento funzioni:
>
> * [vendite.fn_emit_attivita_fatturabili_da_commessa](/dbzero/vendite/funzioni/fn_emit_attivita_fatturabili_da_commessa) — il pull, che mette il marchio del giro
> * [vendite.fn_gruppo_fatturabile_key_di_attivita](/dbzero/vendite/funzioni/fn_gruppo_fatturabile_key_di_attivita) — la chiave del gruppo
> * [backend.fn_execute_pipeline_step](/backend/vendite/funzioni/fn_execute_pipeline_step) — il passo di pipeline che la chiama
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il giro di fatturazione

---

### 🎯 Scopo Principale

Sceglie le attività fatturabili con cui un lotto costruirà le righe di fattura e, se richiesto, le blocca per quel lotto in un passo
solo. Senza blocco è una prova a secco: legge e non scrive.

---

### Che cosa è eleggibile

Un'attività approvata, non fatturata, non sospesa, non già in mano a un giro. In più:

* il **tipo di documento** è quello del lotto;
* la **competenza** arriva fino al mese del lotto, compreso: gli arretrati rientrano;
* il **posticipo**, se c'è, è già scaduto alla data di fatturazione, che se non si dice è la data operativa.

Mese e tipo di documento sono obbligatori. I filtri facoltativi sono cliente, utility, valuta, emittente, area geografica e un tetto
al numero di righe. Utility ed emittente si ricavano dal cliente. Le righe si prendono in ordine di data dell'attività.

---

### ⭐ Un giro prende solo ciò che il suo pull ha consegnato

Chi dichiara il proprio giro riceve **soltanto** le attività con il marchio di quel giro (`emit_batch_id`), scritto dall'emissione.

Senza questa regola un'attività liberata da un giro disfatto sarebbe indistinguibile da una appena consegnata: la commessa che il pull
ha **respinto** finirebbe in fattura lo stesso, e senza nessun errore.

* **Non si può dimenticare.** Chi blocca deve dichiarare il giro, e dichiararlo vuol dire prendersi il suo perimetro: sono lo
  stesso parametro.
* **Vale anche senza blocco.** Un'anteprima che dichiara il giro vede esattamente ciò che il giro prenderà.
* Una lettura senza giro non ha questo filtro: non fattura niente, e non può fare danni.

⚠️ L'altra faccia: un'attività marchiata da un lotto che poi la scarta per tipo, competenza o posticipo non la prende nessun altro
lotto. Il difetto sta nell'emissione, che la marchia senza guardare questi tre fatti (CO-1).

---

### Il filtro per gruppo fatturabile

Nessun elenco vuol dire nessuna restrizione; un elenco vuoto non prende niente; una chiave che non esiste non prende niente e non è
un errore.

Serve anche qui, e non solo nell'emissione, perché qui si scelgono le attività **già esistenti**. Nessuno degli altri criteri sa da
quale documento viene un'attività: un'emissione chiesta per un gruppo potrebbe prenderne un altro dello stesso perimetro. Sarebbe una
fattura corretta nella forma e sbagliata nel perimetro, l'errore peggiore perché silenzioso.

⭐ Il gruppo si legge dalla riga di commessa, a cui l'attività è sempre legata, e non da una copia sull'attività: nessuna colonna in
più su una tabella molto usata, e nessuna copia che possa restare indietro. Il collegamento si fa solo quando il filtro c'è.

---

### ⚠️ Il blocco riguarda solo le attività

Le righe già bloccate da un altro giro si saltano, senza aspettare. Il blocco non si estende alla riga di commessa nemmeno col filtro
per gruppo: fermerebbe approvazioni e oneri mentre si fattura, e aprirebbe uno stallo che oggi non c'è.

L'attività bloccata riceve il lucchetto, il giro che lo tiene, e lo stato di esecuzione in attesa.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — manca il mese, il tipo di documento, oppure il giro quando si chiede il blocco.

---

### Test

* `db/pgtap/vendite/test-af-emit-batch-marchio-v1.sql` — il marchio del giro.
* `db/pgtap/vendite/test-emissione-mirata-gruppi-fatturabili-v1.sql` — il filtro non consuma le attività residue di altri gruppi.

---

### Note di migrazione

* 2026-06-19 — il blocco si restringe alle attività.
* 2026-07-27 — arriva il filtro per gruppo (brief-db-emissione-fattura-per-documento-sorgente).
* 2026-09-04 — un giro prende solo ciò che il suo pull ha marchiato: prima prendeva tutto ciò che era libero e in competenza
  (brief-residuo-fatturabili-e-bandiere-esito-parziale).
* 2026-11-07 — l'attività perde le sue colonne di provenienza, e il gruppo si legge solo dalla riga di commessa
  (brief-db-sorgente-documento-e-riga).

---

{% include-markdown "signature-core.md" %}
