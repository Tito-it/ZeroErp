## 📘 Documentazione Concettuale – Tabella `vendite.fatture_scadenze`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la testata, che porta il termine e la sua fotografia
> * [config.termini_pagamento](/dbzero/config/tabelle/termini_pagamento) — la regola da cui nascono le rate
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — le righe d'incasso che si agganciano alla rata
> * [pagamenti.vendite_movimenti](/dbzero/pagamenti/tabelle/vendite_movimenti) — i movimenti registrati, che portano la rata
>
> Approfondimento viste:
>
> * [vendite.vw_fatture_scadenze_lista](/dbzero/vendite/views/vw_fatture_scadenze_lista) — una riga per rata col suo documento, senza saldi
> * [pagamenti.vw_saldi_rate](/dbzero/pagamenti/views/vw_saldi_rate) — il saldo di ogni rata visibile
>
> Approfondimento funzioni:
>
> * [vendite.fn_genera_scadenze_fattura](/dbzero/vendite/funzioni/fn_genera_scadenze_fattura) — l'unico scrittore, per una fattura
> * [vendite.fn_genera_scadenze_lotto](/dbzero/vendite/funzioni/fn_genera_scadenze_lotto) — lo stesso, per un lotto
> * [vendite.fn_assign_numero_fattura](/dbzero/vendite/funzioni/fn_assign_numero_fattura) — la numerazione, che pretende la quadratura delle rate col segno
> * [vendite.trgfn_fattura_satellite_guard_congelamento](/dbzero/vendite/funzioni/trgfn_fattura_satellite_guard_congelamento) — il piano si congela col documento
> * [pagamenti.fn_get_saldi_rate](/dbzero/pagamenti/funzioni/fn_get_saldi_rate) — il nucleo dei saldi, con l'imputazione degli incassi senza rata
>
> Guide:
>
> * [Termini di pagamento](/guide/termini-di-pagamento) — quando e in quante volte si paga
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — l'incasso della rata

---

### 🎯 Scopo Principale

`vendite.fatture_scadenze` contiene il **piano rate** di una fattura: una riga per rata, con la sua data e il suo
importo. È una fotografia, non un calcolo vivo: una volta scritto non si ricalcola da solo se il catalogo dei
termini cambia.

Serve a tre cose: rendere deterministiche stampe e flussi contabili, reggere sia la rata unica sia i piani rateali,
e conservare la storicità del documento emesso.

---

### 🔁 Chi la scrive, e quando

Le rate **non** si scrivono a mano né con una `INSERT` di dominio. L'unico scrittore è
`vendite.fn_genera_scadenze_fattura`, invocata per lotto dal task `genera_scadenze_lotto` nello step **EMESSA** della
pipeline, in coda a `ricalcola_iva_lotto`.

L'ordine conta e non è negoziabile: la base di ripartizione è `fatture.totale_a_pagare`, che prima del ricalcolo IVA
non esiste.

**La generazione è idempotente per costruzione**: cancella tutte le rate della fattura, poi scrive il piano
ricalcolato. Rieseguire ricostruisce lo stesso piano invece di sommarcisi. La cancellazione precede i casi a base
zero, e questo è voluto: una fattura diventata **interamente coperta da acconti** deve *perdere* le rate che aveva,
non tenersele senza che nessuno lo dica.

⛔ Una rata a cui punta un incasso non si toglie: il piano di quella fattura non si rifà.

---

### 🧮 Come nascono le righe

```text
data della rata n = data della fattura + giorni della prima rata + (n − 1) × intervallo
se il termine è «fine mese» → la data slitta all'ultimo giorno del proprio mese

importo = totale da pagare ÷ numero delle rate, arrotondato
importo dell'ULTIMA rata = totale da pagare − somma delle precedenti
```

La quadratura sull'ultima rata è ciò che rende la somma delle rate **esattamente** uguale al totale da pagare, e non
una sua approssimazione.

⚠️ **«L'ultima assorbe la differenza» non significa «l'ultima è la più alta».** La direzione dipende da come
arrotonda la divisione:

| Base | Rate | Piano | L'ultima riceve |
| --- | ---: | --- | --- |
| 10,03 | 2 | 5,02 · **5,01** | **meno** — 5,015 arrotonda per eccesso |
| 0,03 | 2 | 0,02 · **0,01** | **meno** |
| 100,00 | 3 | 33,33 · 33,33 · **33,34** | più — 33,3333 arrotonda per difetto |

Con **2 rate** la metà della base finisce sempre per 0 o 5 al terzo decimale: l'arrotondamento è quindi sempre per
eccesso e la prima rata è **sempre ≥** dell'ultima. Il verso opposto si vede solo da 3 rate in su; il catalogo dei
termini di sistema arriva a 2, quindi la riga con 100,00 illustra la formula ma chiede un termine a tre rate.

Un solo invariante vale in ogni caso: **la somma delle rate è il totale da pagare, al centesimo.** Un test asserisce
quello e i **valori attesi rata per rata**: «le prime uguali fra loro e l'ultima diversa», con due rate, è una frase
vuota (un insieme di un elemento è sempre omogeneo) e non distingue «resto sull'ultima» da «resto sulla prima».

La formula ha **un ramo solo**, tutto in giorni.

---

### ⚖️ I tre casi della base, e la nota di credito ha una rata

Una fattura **senza rate non è una fattura difettosa**. Su questi casi non va costruito nessun allarme:

| Base (`totale_a_pagare`) | Esito | Perché |
| --- | --- | --- |
| zero | nessuna rata, **nessun log** | documento interamente coperto da acconti: è normale |
| negativa | **una rata**, importo = la base **col segno**, alla **prima data del termine**; un avviso non critico nel registro della fattura | è la **nota di credito**. L'avviso resta perché a volte un totale negativo è un fondo configurato male, e la differenza la vede una persona |
| assente | **errore** `E_SCADENZE_BASE_NON_PRONTA` | non è un documento particolare: sono i passi eseguiti fuori ordine |

⭐ **Perché la nota di credito ha una rata.** Il controllo di capienza degli incassi si fa sulla rata, quando la riga
la indica, e altrimenti sul documento. Con la sua rata, la nota di credito passa dal controllo come ogni altro
documento: il verso giusto entra, quello sbagliato (il cliente che «paga» la nota) si **segnala** e si forza.

⚠️ **Una rata, qualunque cosa dica il termine.** Un termine a due rate su una nota di credito produce comunque una
rata sola, alla data della *prima* (giorni e fine mese compresi): il legame con la fattura rettificata è provenienza,
non piano rate. La fotografia in testata e il `meta` della rata portano `rata_unica_credito = true`; nella fotografia
il numero delle rate vale 1, perché descrive il piano **applicato**, e il termine d'origine resta leggibile dalla
testata.

---

### Il significato delle colonne

* `numero_rata` → progressivo da 1, **univoco per fattura**.
* `data_scadenza` → la data in cui la rata è esigibile.
* `importo` → quanto si regola a quella data, **col segno del documento**: positivo su una fattura, negativo sulla
  rata unica di una nota di credito. Lo zero è ammesso (raggiungibile per arrotondamento su un micro-documento a più
  rate). Il segno non lo vincola la tabella: lo danno l'unico scrittore, che lo prende dalla base, e la numerazione,
  che pretende la quadratura col segno.
* `meta` → con che cosa e in base a quale regola la rata è nata: `modalita_codice` e `termine_codice_interno`.

---

### 🔒 Il piano si congela col documento

Un trigger di guard impedisce di inserire, modificare o cancellare le rate di una fattura congelata
(`config.stati_doc_fiscale.congela_fiscale`): da lì in poi il documento è una fotografia fiscale e il suo piano rate è quello. La cancellazione in cascata
dalla testata resta ammessa: senza quel ramo una fattura congelata non sarebbe più cancellabile. Il generatore
intercetta il caso prima, con `E_SCADENZE_FATTURA_BLOCCATA`, così l'errore dice la ragione invece di presentarsi
come una violazione di trigger a metà giro.

---

### 📸 Il piano si spiega da sé

Insieme alle rate, la generazione scrive in testata `vendite.fatture.termine_pagamento_snapshot`: i **valori** del
termine usato (rate, giorni, intervallo, fine mese, arrotondamento), con l'`id` accanto come sola provenienza. Sulla
nota di credito la fotografia dice una rata e `rata_unica_credito = true`: descrive il piano **applicato**, e spiega
perché differisce dal termine.

È la ragione per cui non serve risalire al catalogo per capire un documento emesso: se domani il termine cambia,
quella fattura continua a spiegare le rate che ha.

---

### ⚠️ Quello che questa tabella NON è

**Non è uno scadenzario, e non ha uno stato di pagamento.** Il piano è congelato insieme al documento, e lo stato
della rata si **deriva**. Gli incassi si agganciano alla rata dalla riga d'incasso e dal movimento, che portano
`scadenza_id` con la loro chiave esterna verso questa tabella; i movimenti e le righe senza rata si imputano alle
rate del documento in ordine di scadenza. Il saldo di ogni rata (da registrare, in lavorazione, incassato) lo calcola
`pagamenti.fn_get_saldi_rate`, e `pagamenti.vw_saldi_rate` lo dà per tutte le rate visibili: «aperta», «scaduta» o
«sovra-incassata» si leggono da lì, insieme alla data.

**«Prossima rata» è un concetto temporale, non di pagamento**: la prossima per data, e se sono tutte passate
l'ultima. La regola vive nel frontend ed è una per tutto il prodotto: chi la ricalcolasse per conto proprio farebbe
dire a due schermate cose diverse sullo stesso documento.

---

### Codici errore

Li solleva l'unico scrittore, `vendite.fn_genera_scadenze_fattura`:

* `E_SCADENZE_BASE_NON_PRONTA`: il totale da pagare non è ancora calcolato;
* `E_SCADENZE_TERMINE_MANCANTE`: la fattura non ha un termine di pagamento;
* `E_SCADENZE_TERMINE_INVALIDO`: il termine non descrive un piano generabile;
* `E_SCADENZE_FATTURA_BLOCCATA`: la fattura ha superato la soglia oltre la quale il piano è congelato;
* `E_SCADENZE_RATE_IMPEGNATE`: una rata ha già un incasso, registrato o in distinta, e il piano non si rifà.

L'avviso sul totale negativo, `W_SCADENZE_TOTALE_NEGATIVO`, non è un errore: si scrive nel registro della fattura e
il giro prosegue.

---

### Test

* `vendite/test-genera-scadenze-fattura-v1` e `vendite/test-genera-scadenze-lotto-v1`: la generazione, la
  quadratura, i casi della base.
* `vendite/test-nc-rata-unica-v1`: la rata unica di credito della nota di credito.
* `vendite/test-fattura-satelliti-lock-congelamento-v1` e `vendite/test-guard-congelamento-fusione-v1`: il
  congelamento del piano.
* `vendite/test-numerazione-guard-coerenza-v1`: la quadratura col segno pretesa dalla numerazione.
* `vendite/test-vw-fatture-scadenze-lista-v1`: la lista delle rate.
* `pagamenti/test-abbinamento-rata`: l'aggancio degli incassi alla rata.

---

### Note di migrazione

* 2026-07-31 — la formula passa a un ramo solo, in giorni: documentazione o codice che nomini `tipo_offset`
  (`G`/`M`/`F`/`N`) o `unita_intervallo` è anteriore, e quelle colonne non esistono più.
* 2026-09-17 — la base negativa ha una rata (prima zero rate); tolto il `CHECK` che vietava l'importo negativo.

---

{% include-markdown "signature-core.md" %}
