## 📘 Documentazione Concettuale – Funzione `script.fn_check_fatture_con_rettifiche`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — le righe guardate, e l'auto-riferimento della riga che ne rettifica un'altra
> * [vendite.resi_righe_accrediti](/dbzero/vendite/tabelle/resi_righe_accrediti) — l'accredito di una merce resa sulla riga di fattura
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — la riga di commessa che rettifica una riga di fattura
> * [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) — l'attività che rettifica una riga di fattura
>
> Approfondimento funzioni:
>
> * [script.fn_check_lotto_riportabile_a_draft](/dbzero/script/funzioni/fn_check_lotto_riportabile_a_draft) — la porta del ritorno in bozza
> * [script.fn_check_lotto_annullabile](/dbzero/script/funzioni/fn_check_lotto_annullabile) — la porta dell'annullamento
> * [script.fn_check_fattura_eliminabile_da_lotto](/dbzero/script/funzioni/fn_check_fattura_eliminabile_da_lotto) — la porta della singola fattura
> * [vendite.fn_cleanup_fatture_by_ids](/dbzero/vendite/funzioni/fn_cleanup_fatture_by_ids) — la pulizia, che la chiama come propria difesa
> * [vendite.fn_annulla_accredito_riga_reso](/dbzero/vendite/funzioni/fn_annulla_accredito_riga_reso) — la via d'uscita: annullare l'accredito
> * [script.fn_check_fatture_con_plafond_consumato](/dbzero/script/funzioni/fn_check_fatture_con_plafond_consumato) — la sorella, sullo stesso stampo
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — la nota di credito e il legame di riga

---

### 🎯 Scopo Principale

Dice se sulle righe di un insieme di fatture è già stato registrato un accredito; se nessuna riga è rettificata risponde
con un elenco vuoto, altrimenti con un motivo solo.

Una riga rettificata non si può cancellare: chi la rettifica la nomina, e quel legame è ciò che dice quanto si può
ancora accreditare e qual è il documento originale. La funzione non scrive e non solleva errori di dominio.

---

### Il motivo

Il motivo `RIGHE_RETTIFICATE`, col codice `E_FATTURE_RIGHE_RETTIFICATE`, porta nel dettaglio quante righe delle fatture
sono rettificate, e la `reason_key` `vendite.lotti.azione_reason.righe_rettificate`. Si contano le righe di fattura
bloccate, non i riferimenti che puntano a loro: all'operatore serve sapere quante righe del suo documento sono
intoccabili. Lo stesso conteggio, come testo, sta nei `valori`, che riempiono la frase del codice.

---

### ⭐ Quattro modi di rettificare una riga, una domanda sola

Una riga di fattura è rettificata quando la nomina come riga rettificata uno di questi quattro:

* l'**accredito di una merce resa** (`vendite.resi_righe_accrediti`);
* una **riga di commessa** di rettifica (`vendite.commesse_attivita`);
* un'**attività fatturabile** di rettifica (`vendite.attivita_fatturabili`);
* un'**altra riga di fattura**, quella della nota di credito (`vendite.fatture_righe`, che punta a sé stessa).

Sono la stessa cosa vista da quattro lati, e le quattro chiavi esterne non lasciano cancellare la riga rettificata.
Per questo la funzione le guarda tutte e quattro insieme: una porta che ne guardasse tre lascerebbe partire la
cancellazione, e la fermerebbe la chiave esterna con un errore tecnico invece della frase giusta.

Le altre figlie delle righe di fattura (l'attività che la riga fattura, la riga capofila di un kit, il movimento del
plafond) non sono rettifiche: le prime due si cancellano o si liberano insieme alla fattura, il movimento del plafond ha
la sua check sorella.

---

### ⚠️ L'auto-riferimento conta solo se la nota di credito resta

La riga di una nota di credito che rettifica una riga di fattura blocca solo se la nota sta **fuori** dall'insieme che
si sta cancellando. Se le due fatture muoiono insieme, la chiave esterna è soddisfatta alla fine dell'istruzione e non
c'è niente da impedire. Senza questa eccezione si bloccherebbe il caso normale: la fattura e la sua nota di credito
nello stesso lotto.

Le altre tre figlie non hanno eccezione: non sono righe di fattura, e la cancellazione non le porta via.

---

### ⛔ Si rifiuta, non si scollega

La funzione non propone di azzerare il legame. Quella colonna è il secondo tetto dell'accredito («questa riga ha
fatturato dieci pezzi, non se ne possono accreditare undici») e il riferimento al documento originale che finisce nella
fattura elettronica della nota di credito. Toglierlo mentre le quantità si ricalcolano sarebbe il momento peggiore.

La via d'uscita per l'operatore è annullare prima l'accredito, poi ripetere il reset.

---

### Chi la chiama

* le tre porte del reset, ognuna nella sua check: il ritorno in bozza e l'annullamento del lotto, e la singola fattura
  tolta dal lotto. Per loro tramite il pulsante si spegne col motivo. Il controllo sul numero della fattura non copre
  questo caso: l'accredito si registra prima della numerazione;
* la pulizia delle fatture, che la chiama come difesa propria e rifiuta prima di cancellare, chiunque la chiami.

Un insieme vuoto o assente non è un errore: risponde con l'elenco vuoto, perché un lotto senza fatture è un caso
legittimo.

---

### Codici errore

* `E_FATTURE_RIGHE_RETTIFICATE` — non lo solleva: è il codice che porta nel motivo.

---

### Test

* `test-riporta-lotto-a-draft-v1.sql` — il ritorno in bozza davanti a una riga rettificata.
* `test-elimina-fattura-da-lotto-v1.sql` — la singola fattura davanti a una riga rettificata.
* `test-cleanup-fattura-copertura-figlie-v1.sql` — la pulizia e le figlie che trattengono una fattura.

---

### Note di migrazione

* 2026-08-22 — nasce, condivisa dalle tre porte del reset: prima il reset di una fattura con righe accreditate passava
  il controllo e si fermava sulla chiave esterna dentro la pulizia.
* 2026-12-22 — il motivo porta i `valori` della frase.

---

{% include-markdown "signature-core.md" %}
