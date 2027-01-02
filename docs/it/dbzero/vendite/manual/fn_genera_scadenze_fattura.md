## 📘 Documentazione Concettuale – Funzione `vendite.fn_genera_scadenze_fattura`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_scadenze](/dbzero/vendite/tabelle/fatture_scadenze) — le rate che scrive
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — da cui **legge** il termine, e dove scrive la fotografia
> * [config.termini_pagamento](/dbzero/config/tabelle/termini_pagamento) — la regola applicata
> * [vendite.fatture_log](/dbzero/vendite/tabelle/fatture_log) — dove va l'avviso sul totale negativo
>
> Approfondimento funzioni:
>
> * [vendite.fn_resolve_termini_pagamento](/dbzero/vendite/funzioni/fn_resolve_termini_pagamento) — chi **risolve** il termine (non è questa)
> * [vendite.fn_genera_scadenze_lotto](/dbzero/vendite/funzioni/fn_genera_scadenze_lotto) — la stessa cosa per un lotto
> * [script.fn_arrotonda_importo](/dbzero/script/funzioni/fn_arrotonda_importo) — l'unico arrotondatore del modello
>
> Guide:
>
> * [Termini di pagamento](/guide/termini-di-pagamento) — quando e in quante volte si paga

---

### 🎯 Scopo Principale

Genera, o rigenera, il **piano rate** di una fattura in `vendite.fatture_scadenze`, a partire dal termine di pagamento che la
testata porta già.

È il **produttore unico** di quella tabella: le rate non si scrivono a mano. Risponde con quante rate ha tolto e quante ne ha
scritte.

---

### ⭐ Legge il termine, non lo risolve

Prende `termine_pagamento_id` **dalla testata**, dove è arrivato passando dalla chiave di aggregazione. Non risale a nessuna
anagrafica.

Se lo facesse, esisterebbero **due risolutori** delle condizioni di pagamento, e due risolutori divergono in silenzio. La catena
è una sola e vive in `vendite.fn_resolve_termini_pagamento`. Qui un termine mancante è un **difetto a monte**, non un caso da
compensare: per questo solleva.

---

### La formula ha un ramo solo, in giorni

```text
data della rata n = data della fattura + giorni della prima rata + (n − 1) × intervallo
se il termine è «fine mese» → la data slitta all'ultimo giorno del proprio mese

importo = totale a pagare ÷ numero delle rate, arrotondato
importo dell'ULTIMA rata = totale a pagare − somma delle precedenti
```

Tutto è in giorni: «due mesi» si scrive come un intervallo di 60. Una formula sola non può divergere da sé stessa.

**Il cavallo d'anno non ha codice dedicato**: 20/12/2026 più 30 giorni dà 19/01/2027, perché il calendario lo fa PostgreSQL.

**L'arrotondamento passa da `script.fn_arrotonda_importo`**, il building block unico, coi decimali e il metodo del termine.

⚠️ **La quadratura sull'ultima rata non significa «l'ultima è la più alta».** La direzione dipende da come arrotonda la
divisione. Con due rate la metà della base finisce sempre per 0 o 5 al terzo decimale: con l'arrotondamento `HALF_UP` al
centesimo la prima rata è per eccesso e **l'ultima riceve meno** (10,03 dà 5,02 e 5,01). Il verso opposto si vede da tre rate in
su. L'unico invariante sempre vero è che **la somma delle rate è il totale a pagare, al centesimo**.

---

### I casi della base: solo l'assenza è un errore

| Totale a pagare | Esito | Perché |
| --- | --- | --- |
| assente | errore `E_SCADENZE_BASE_NON_PRONTA` | sono passi eseguiti fuori ordine: i totali si calcolano prima |
| zero | nessuna rata, nessun avviso | documento interamente coperto da acconti: è normale |
| negativo | **una rata sola**, con l'importo **col segno** del documento, alla **prima data** del termine; un avviso non critico nel registro della fattura | saldo a favore del cliente, tipicamente una nota di credito |
| positivo | il piano del termine | — |

**Una fattura senza rate non è una fattura difettosa.** Sul totale a zero non va costruito nessun allarme.

⭐ **Una rata di credito, qualunque cosa dica il termine.** Un termine a più rate su un totale negativo produce comunque una rata
sola, coi giorni e il fine mese della prima: non c'è una seconda regola per la data. La rata e la fotografia in testata portano
`rata_unica_credito`.

⚠️ L'avviso `W_SCADENZE_TOTALE_NEGATIVO` si registra e il giro prosegue. C'è perché a volte un totale negativo è corretto, a volte
è un fondo configurato male, e **la differenza la vede una persona**.

Il segno di una rata non lo vincola la tabella: lo presidia la numerazione, che pretende che la somma delle rate sia il totale a
pagare, col segno.

---

### Rieseguire ricostruisce, non somma

La funzione cancella le rate della fattura e riscrive il piano: rieseguirla dà lo stesso piano.

La cancellazione viene **prima** dei casi a base zero o negativa, ed è voluto: una fattura diventata interamente coperta da
acconti deve *perdere* le rate che aveva, non tenersele senza che nessuno lo dica.

⛔ **Una rata a cui punta un incasso non si toglie**, che sia registrato o ancora in una distinta: il piano non si rifà
(`E_SCADENZE_RATE_IMPEGNATE`). Lo dicono le chiavi esterne, e la funzione ascolta il vincolo invece di cercare le righe: gira sotto
la row security di chi chiama, e una riga che non si vede tratterrebbe la rata lo stesso.

---

### Oltre la soglia del congelamento il piano è quello

Una fattura il cui stato ha `config.stati_doc_fiscale.congela_fiscale` è una fotografia fiscale, e il suo piano rate non si
rigenera (`E_SCADENZE_FATTURA_BLOCCATA`). Il guard dei satelliti fermerebbe comunque la cancellazione, ma con un messaggio sui
satelliti invece che sul piano rate: la funzione lo dice prima, col codice giusto.

---

### La fotografia del termine in testata

Insieme alle rate scrive `fatture.termine_pagamento_snapshot`: i **valori** del termine (rate, giorni, intervallo, fine mese,
arrotondamento) e la modalità di pagamento, con gli id accanto come sola provenienza.

Una fotografia di soli id non è una fotografia: se domani il catalogo cambia, la fattura emessa deve continuare a spiegare le
rate che ha. Sulla rata di credito dice una rata, perché descrive il piano **applicato**.

⚠️ Col totale a zero la funzione esce prima: le rate spariscono, e la fotografia resta quella che c'era.

---

### ⚠️ Che cosa oggi non copre

* **La fattura che non si trova.** Per una fattura inesistente, o fuori dal perimetro di chi chiama, il controllo «fattura non
  trovata» non scatta: la funzione prosegue e risponde `E_SCADENZE_TERMINE_MANCANTE`. Chi legge cerca un termine di pagamento che
  non c'entra (FA-3).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — id della fattura mancante o non positivo.
* `E_SCADENZE_FATTURA_BLOCCATA` — la fattura ha superato la soglia del congelamento.
* `E_SCADENZE_TERMINE_MANCANTE` — la testata non ha un termine: la catena ha un default, quindi è un difetto a monte.
* `E_CONFIG_MANCANTE` — il termine della testata non è a catalogo.
* `E_SCADENZE_TERMINE_INVALIDO` — è il **termine** a non conciliarsi con la base, non la fattura. Due casi: una ripartizione
  non gestita, che il catalogo già non ammette; oppure l'ultima rata negativa su una base positiva, quando l'arrotondamento delle
  prime rate supera la base (possibile col metodo `UP` su basi minuscole).
* `E_SCADENZE_BASE_NON_PRONTA` — il totale a pagare non è ancora calcolato.
* `E_SCADENZE_RATE_IMPEGNATE` — una rata ha già un incasso.

I rifiuti su termine mancante, base non pronta e rate impegnate portano il bersaglio sulla fattura: si arriva qui dentro il giro
di un lotto, e la fattura da sistemare non è quella che l'operatore ha davanti.

---

### Test

* `db/pgtap/vendite/test-genera-scadenze-fattura-v1.sql` — date, quadratura, casi della base, riesecuzione, fotografia, rifiuti.
* `db/pgtap/vendite/test-nc-rata-unica-v1.sql` — la rata unica di credito.
* `db/pgtap/config/test-soglia-congelamento-sede-unica.sql` — la soglia letta dal vocabolario.

---

### Note di migrazione

* 2026-07-31 — la formula passa a un ramo solo, in giorni: prima il catalogo dei termini aveva unità diverse.
* 2026-08-30 — la soglia si legge da `congela_fiscale`; prima era una lista di stati scritta nella funzione.
* 2026-09-17 — la base negativa ha una rata; prima ne aveva zero, e un `CHECK` sulla tabella vietava l'importo negativo.

---

{% include-markdown "signature-core.md" %}
