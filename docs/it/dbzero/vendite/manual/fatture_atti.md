## 📘 Documentazione Concettuale – Tabella `vendite.fatture_atti`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la fattura a cui il blocco appartiene
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — le righe, che nominano il loro blocco
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — l'atto da cui si copiano numero, data e codici
> * [vendite.fatture_riepiloghi_iva](/dbzero/vendite/tabelle/fatture_riepiloghi_iva) — lo stesso schema per il blocco dei riepiloghi IVA
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_fattura_satellite_guard_congelamento](/dbzero/vendite/funzioni/trgfn_fattura_satellite_guard_congelamento) — il congelamento dei satelliti della fattura
> * [vendite.fn_svuota_fatture_by_ids](/dbzero/vendite/funzioni/fn_svuota_fatture_by_ids) — li cancella quando una fattura si svuota e la testata resta
>
> Guide:
>
> * [Legami della fattura](/guide/legami-della-fattura) — che cosa segue una fattura quando si cancella

---

### 🎯 Scopo Principale

`vendite.fatture_atti` è fatta per registrare **a quale atto si riferisce una fattura**: il contratto da cui
nasce, con numero, data e i tre codici che una pubblica amministrazione richiede (**CIG**, **CUP** e **codice
commessa**). Oggi il database è pronto e nessuno la scrive.

Prevede **una riga per ogni coppia (fattura, contratto)**: due righe per una fattura che mette insieme lavori di
due contratti, una per chi ne riguarda uno solo, nessuna per una fattura che non nasce da un contratto.

---

### ⭐ Perché una tabella a parte, e non tre colonne sulla fattura

La risposta viene dal formato della **fattura elettronica**, non da una preferenza tecnica.

Nella FatturaPA i riferimenti dell'atto stanno in un blocco che si chiama `DatiContratto`, e quel blocco **si può
ripetere**: ogni occorrenza porta i suoi codici *e l'elenco delle righe della fattura a cui si riferisce*. È fatto
per il caso in cui un documento parla di più atti insieme.

Metterli sulla testata avrebbe funzionato solo con un contratto per fattura. Metterli su ogni riga avrebbe
costretto chi genera il file a rimettere insieme i blocchi confrontando dei testi: due atti che condividono un
codice ma non la data si sarebbero fusi o spezzati a seconda di come si guardava, **senza che niente segnalasse
l'errore**.

Così invece **una riga di questa tabella *è* un blocco del file elettronico**, e le righe che la nominano sono la sua
lista. La tabella dei riepiloghi IVA funziona allo stesso modo per il blocco `DatiRiepilogo`.

---

### ⛔ I valori sono una fotografia, non un collegamento

Numero, data e i tre codici sono **copie** del contratto, fatte quando la fattura si forma.

È la ragione per cui quelle colonne esistono invece di leggere il contratto ogni volta: se domani qualcuno corregge
il CIG in anagrafica, perché era sbagliato o perché il contratto è stato rinnovato, **una fattura già emessa non
deve cambiare**. Un documento fiscale dice quello che diceva il giorno in cui è stato emesso.

Il collegamento al contratto (`contratto_id`) c'è lo stesso, ma serve a un'altra cosa: ricostruire da dove viene
quella riga. **Chi stampa o trasmette il documento legge le colonne copiate.**

---

### Le regole che il database garantisce da sé

| Regola | Perché conta |
| --- | --- |
| **Un blocco solo per ogni atto, su ogni fattura** | Due blocchi per lo stesso contratto significherebbero lo stesso CIG scritto due volte nello stesso documento |
| **Il contratto va sempre indicato**, e con lui numero e data | Senza contratto la regola qui sopra si aggirerebbe lasciando il campo vuoto: due righe «senza contratto» non si darebbero fastidio |
| **Una riga di fattura può puntare solo a un blocco della *propria* fattura** | È il difetto che non si vedrebbe: una riga agganciata all'atto di un altro documento non produce nessun errore, fa solo sparire il CIG dalla fattura in cui doveva comparire |

CIG, CUP e commessa possono mancare: un contratto senza questi codici è il caso ordinario. Anche
`fatture_righe.fattura_atto_id` può essere vuoto: è il caso della riga che non viene da un contratto.

---

### Oltre la soglia fiscale non si tocca più

Quando la fattura diventa un documento fiscale definitivo la tabella non si scrive e non si cancella. Lo decide lo
stesso controllo che protegge gli altri satelliti della fattura, e la soglia è quella degli stati del documento.

---

### Che cosa succede quando una fattura si cancella o si svuota

Gli atti **muoiono con la fattura**: sono la fotografia di *quel* documento, e senza il documento non hanno più
oggetto. Se la fattura si svuota e la testata resta (recupero del numero, correzione) si cancellano lo stesso, **dopo**
le righe, perché una riga può nominarne uno.

Per la stessa ragione **non si conserva lo storico delle modifiche**: la tabella si rifà da capo a ogni rigenerazione, e
le versioni intermedie sarebbero copie identiche. Resta il timbro della transazione, che lega gli atti alle righe nate
nella stessa scrittura.

---

### Chi la vede

È sotto RLS, con lo stesso perimetro della fattura: l'operatore vede e scrive gli atti delle fatture delle sue aziende,
il cliente legge quelli delle sue.

---

### ⚠️ Che cosa oggi non copre

* **Nessuno la scrive.** Nessuna funzione del database né il backend crea gli atti o valorizza
  `fatture_righe.fattura_atto_id`: la formazione della fattura non riconosce ancora da quali contratti vengono le
  righe. Una fattura di oggi non ha blocchi, e CIG e CUP restano solo sul contratto (FO-13, FO-25).
* **La generazione del file elettronico.** La tabella prepara il dato, non lo stampa, e il generatore della FatturaPA non
  esiste ancora. Numero e data sono fra le colonne copiate perché, quando arriverà, non ci sia niente da ricostruire.
* **Gli ordini attuativi degli accordi quadro.** Nella pubblica amministrazione un contratto quadro ha un CIG «padre» e i
  singoli ordini ne hanno uno derivato. Qui l'atto è solo un contratto: per una sorgente di tipo diverso andrà deciso
  come indicarla.

---

### Codici errore

* `E_FATTURA_SATELLITE_CONGELATO` — dal controllo del congelamento: la fattura è oltre la soglia fiscale.

---

### Test

* `db/pgtap/vendite/test-fatture-atti-v1.sql` — due atti sulla stessa fattura, il doppio rifiutato, la riga che punta
  all'atto di un'altra fattura rifiutata, la copia che non segue il contratto, il congelamento, la cancellazione con la
  fattura.
* `db/pgtap/rls/test-rls-fatture-residuo.sql` — il perimetro.

---

### Note di migrazione

* 2026-08-31 — nasce la metà del database: tabella, aggancio della riga e congelamento
  (brief-db-fatture-atti-riferimenti-contratto).

---

{% include-markdown "signature-core.md" %}
