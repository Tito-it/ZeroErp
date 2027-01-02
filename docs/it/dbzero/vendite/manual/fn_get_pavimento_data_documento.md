## 📘 Documentazione Concettuale – Funzione `vendite.fn_get_pavimento_data_documento`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.famiglie_documento](/dbzero/vendite/tabelle/famiglie_documento) — dice quali famiglie presidiano la data
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — il registro, da cui si legge la famiglia
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_pavimento_sequenza](/dbzero/vendite/funzioni/fn_get_pavimento_sequenza) — il primo pavimento: la sequenza già emessa
> * [vendite.fn_get_pavimento_emissione](/dbzero/vendite/funzioni/fn_get_pavimento_emissione) — il secondo pavimento: il limite di emissione
> * [vendite.fn_get_next_progressivo](/dbzero/vendite/funzioni/fn_get_next_progressivo) — il cancello, che la interroga prima di dare un numero
> * [vendite.fn_get_pavimento_lotto](/dbzero/vendite/funzioni/fn_get_pavimento_lotto) — la data minima mostrata all'operatore
> * [vendite.fn_calcola_data_documento](/dbzero/vendite/funzioni/fn_calcola_data_documento) — la nascita del documento, che compone da sé
>
> Guide:
>
> * [Numerazione dei documenti e codici automatici](/guide/numerazione-documenti-e-codici) — il numero che non torna indietro nel tempo

---

### 🎯 Scopo Principale

Dice la prima data ammessa per un documento su un registro e una serie, e quale dei due pavimenti l'ha decisa.

I pavimenti sono due: la **sequenza** dei numeri già emessi e il **limite di emissione**. La data è sempre il maggiore
dei due; l'origine (`SEQUENZA` o `EMISSIONE`) serve a scegliere la frase, non la data.

---

### Su chi vale ciascun pavimento

* Il **limite di emissione** vale solo sulla famiglia `FATTURA`. Risponde a «questo documento si può ancora emettere?»,
  che è una regola della fattura. Non si spegne da solo: la sua funzione risponde sempre una data, e su un documento di
  trasporto sarebbe un rifiuto inventato.
* Il pavimento di **sequenza** vale sulle famiglie che in `vendite.famiglie_documento` dichiarano di presidiare la data.
  Oggi è la sola fattura. Un ordine, per esempio, si numera quando nasce: rifiutarlo perché datato prima dell'ultimo
  creato sarebbe una regola che nessuno ha chiesto.

⚠️ Se la famiglia non si trova nel catalogo si presidia comunque: nel dubbio il verso giusto è quello che rifiuta.

Per ogni famiglia che non ha pavimenti la risposta è vuota, data e origine, e vuol dire «nessun vincolo». È il caso
normale di tutto ciò che non è una fattura.

---

### ⭐ Una sede per il cancello e per la data mostrata

La leggono il **cancello**, che rifiuta il numero, e la **data minima** che l'operatore vede prima di scegliere. Se
ognuno componesse i due pavimenti per conto suo, il giorno in cui una regola cambia il dialogo proporrebbe una data che
il cancello respinge.

⛔ **La nascita del documento non passa di qui.** `vendite.fn_calcola_data_documento` legge le due primitive e le compone
in un altro modo, di proposito: sotto il limite di emissione riparte da oggi, non dal pavimento. Chi aggiunge una regola
qui non l'ha data anche alla nascita, e i due perimetri qui sopra là non ci sono.

---

### ⭐ La data è sempre quella effettiva

È il valore che finisce nella frase dell'errore e nella data minima del dialogo. Nominare il pavimento di sequenza mentre
a mordere è il limite direbbe all'operatore di scegliere una data che verrebbe rifiutata di nuovo.

---

### ⭐ L'origine sceglie il codice errore

| Origine | Che cosa è successo | Come si rimedia |
| --- | --- | --- |
| `SEQUENZA` | la data è anteriore all'ultimo numero emesso | risalendo alla fattura che porta quel numero: il messaggio la può aprire |
| `EMISSIONE` | la data è troppo vecchia perché il documento sia ancora emettibile | avvicinando la data a oggi: non c'è niente da aprire |

⚠️ **Il pareggio va a `SEQUENZA`.** Quando i due pavimenti coincidono la data è la stessa ma le frasi no: si mostra
quella che porta l'operatore da qualche parte.

---

### Chi controlla i parametri

I controlli stanno nelle due primitive. L'errore nomina quindi la primitiva, non questa funzione. Un registro che non
esiste lo ferma il pavimento di sequenza, con `E_CONFIG_MANCANTE`.

---

### Test

* `db/pgtap/vendite/test-limite-emissione-v1.sql` — la sequenza vergine che dà origine `EMISSIONE`, e una sequenza più
  alta che dà origine `SEQUENZA`.

---

{% include-markdown "signature-core.md" %}
