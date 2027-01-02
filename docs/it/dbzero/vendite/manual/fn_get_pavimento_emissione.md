## 📘 Documentazione Concettuale – Funzione `vendite.fn_get_pavimento_emissione`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — la politica della data, e il limite suo del registro
> * [config.parameters](/dbzero/config/tabelle/parameters) — i limiti generali
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_limite_emissione_default](/dbzero/vendite/funzioni/fn_get_limite_emissione_default) — legge i limiti generali
> * [vendite.fn_get_pavimento_sequenza](/dbzero/vendite/funzioni/fn_get_pavimento_sequenza) — l'altro pavimento
> * [vendite.fn_get_pavimento_data_documento](/dbzero/vendite/funzioni/fn_get_pavimento_data_documento) — la composizione dei due
> * [vendite.fn_calcola_data_documento](/dbzero/vendite/funzioni/fn_calcola_data_documento) — la data di nascita di una fattura
> * [script.fn_data_operativa](/dbzero/script/funzioni/fn_data_operativa) — che giorno è, per l'azienda
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — le fatture immediate e differite

---

### 🎯 Scopo Principale

Dice da quale data in poi una fattura di un registro è ancora emettibile.

Una fattura non può portare una data indietro nel tempo quanto si vuole: fra la sua data e l'invio c'è un termine. Questa
funzione dice dov'è quel pavimento. Non dice niente sulla sequenza dei numeri: quello è l'altro pavimento.

---

### ⭐ Una regola generale, e un permesso che scade

* **La regola**: una fattura non può essere datata più di un certo numero di giorni fa. Vale sempre, per l'immediata e per
  la differita.
* **Il permesso della differita**: una fattura datata l'ultimo giorno di un mese resta emettibile fino a un certo giorno
  del mese dopo. Il giorno della scadenza è compreso.

Finché il permesso è aperto vale la più **permissiva** delle due date, perché sono due ragioni indipendenti per cui una
data è ammessa, e ne basta una. Quando scade resta la regola generale, non una più severa: finisce un permesso in più, e
non nasce un divieto.

⛔ **La forma che sembra giusta e non lo è**: confrontare la scadenza, «il 15 del mese dopo», con la data del documento, e
prendere la maggiore. Una scadenza dice **quando stai lavorando**, un pavimento dice **che data porta il documento**:
messe insieme farebbero nascere ogni fattura differita datata il 15 del mese dopo.

---

### ⭐ Il giorno di scadenza si calcola sul mese

Con 31 configurato, su un febbraio la scadenza è il 28, o il 29, non il 2 marzo. Il vincolo della colonna ammette da 1 a
31 apposta: a fare i conti col mese è questa funzione, perché un vincolo non sa su quale mese cadrà il valore.

La competenza si porta al suo mese anche se per abitudine è già il primo: nessun vincolo lo impone.

---

### Dove vive il valore

I due limiti generali, i giorni e il giorno del mese, stanno nel catalogo dei parametri. Ogni registro può dichiararne uno
suo; vuoto vuol dire «vale quello generale», non «nessun limite». Il giorno del mese si può dichiarare solo su un registro
della differita.

* ⛔ **Il limite generale si legge nudo**, senza le personalizzazioni per utente o gruppo: lo stesso documento avrebbe
  limiti diversi secondo chi lo genera. L'unico posto in cui si cambia è il registro.
* ⛔ **Il valore è un dato, non una costante di legge.** Se la norma cambia, cambia il dato.

---

### Risponde sempre una data

Un pavimento generale c'è sempre. Chi vuole un registro senza un limite pratico configura un numero grande di giorni.

⚠️ La funzione non guarda la famiglia di documento: interrogata su un registro di bolle risponderebbe lo stesso. Che il
limite valga solo per le fatture lo decide `vendite.fn_get_pavimento_data_documento`.

---

### ⛔ Nessun ramo che ingoia

* Con la politica di fine mese la **competenza è obbligatoria**: senza, il pavimento sarebbe più severo del vero senza
  dirlo.
* Una **politica non riconosciuta** ferma, invece di comportarsi come «oggi».

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — registro assente o non positivo, oppure competenza assente con la politica di fine
  mese.
* `E_CONFIG_MANCANTE` — registro inesistente, politica non gestita, oppure limite generale assente o non numerico.

---

### Test

* `db/pgtap/vendite/test-limite-emissione-v1.sql` — la regola generale, il limite del registro che vince, il permesso
  aperto e scaduto, e i due giorni di confine.
* `db/pgtap/script/test-mese-di-un-giorno-v1.sql` — il mese di un giorno, da cui vengono i confini.

---

{% include-markdown "signature-core.md" %}
