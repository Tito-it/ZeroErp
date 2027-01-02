## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_attivita_fatturabili_guard_ba_coerenza`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) — la tabella su cui è montato
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il conto che paga, col suo punto di fornitura
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_attivita_fatturabili_guard_commessa](/dbzero/vendite/funzioni/trgfn_attivita_fatturabili_guard_commessa) — l'altra coerenza: l'attività e la sua commessa

---

### 🎯 Scopo Principale

Controlla che un'attività da fatturare e il suo billing account parlino dello stesso punto di fornitura: l'istanza di utility scritta
sulla riga deve essere quella del billing account a cui la riga è intestata.

---

### Che cosa verifica

* Il billing account indicato **esiste**.
* Il **punto di fornitura** della riga è quello di quel billing account.

Il controllo si fa prima di ogni inserimento e di ogni modifica, e vale per ogni riga. L'errore dice quale valore ci si aspettava.

---

### ⭐ «Ci ha già pensato chi la crea» non è una garanzia

Ogni attività nasce da una riga di commessa, e la commessa è già coerente col suo billing account. Il guard controlla lo stesso. Che
qualcun altro se ne occupi è una convenzione: un guard esiste per il giorno in cui la scrittura arriva da un'altra strada.

---

### Il billing account non può mancare

È obbligatorio sulle attività fatturabili: se un'attività è *fatturabile*, qualcuno la deve pagare. Il billing account rappresenta quel
qualcuno anche prima che esista un cliente anagrafico, come per l'allaccio di un'utenza nuova.

---

### Codici errore

* `E_PARAMETRI_TABELLA` — il billing account non esiste, o chi scrive non lo vede.
* `E_COERENZA_ID` — il punto di fornitura della riga non è quello del billing account.

---

### Test

* `db/pgtap/vendite/test-af-billing-account-obbligatorio-v1.sql` — il billing account obbligatorio, e il punto di fornitura diverso
  rifiutato.

---

### Note di migrazione

* 2026-09-10 — il controllo comincia a valere davvero: prima saltava le righe nate da una commessa, cioè tutte. Nello stesso giorno il
  billing account diventa obbligatorio (brief-db-perimetro-emittente-righe-documento).

---

{% include-markdown "signature-core.md" %}
