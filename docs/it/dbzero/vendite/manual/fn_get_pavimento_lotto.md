## 📘 Documentazione Concettuale – Funzione `vendite.fn_get_pavimento_lotto`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — le fatture non ancora numerate, coi loro registri
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_pavimento_data_documento](/dbzero/vendite/funzioni/fn_get_pavimento_data_documento) — la soglia di un registro: sequenza e limite di emissione insieme
> * [vendite.fn_get_data_minima_numerabile_lotto](/dbzero/vendite/funzioni/fn_get_data_minima_numerabile_lotto) — la sola data, per il calendario
> * [vendite.fn_imposta_data_documento_lotto](/dbzero/vendite/funzioni/fn_imposta_data_documento_lotto) — la porta di dichiarazione, che legge anche l'origine
> * [vendite.fn_get_next_progressivo](/dbzero/vendite/funzioni/fn_get_next_progressivo) — il cancello vero
>
> Guide:
>
> * [Numerazione dei documenti e codici](/guide/numerazione-documenti-e-codici) — i due pavimenti della data

---

### 🎯 Scopo Principale

Dice da quale data in poi **tutte** le fatture non ancora numerate di un lotto possono prendere un numero, e **quale regola** ha deciso
quella data.

Guarda solo le fatture **senza numero**: quelle già numerate non hanno più niente da chiedere.

---

### ⭐ Il più restrittivo, non il più comodo

Un lotto può contenere documenti di **registri diversi**: la natura instrada la nota di credito su un registro suo. Ogni registro ha la
sua soglia, e una data sola deve andare bene per tutti. Si prende quindi la data **più avanti**.

L'origine dice quale regola l'ha prodotta: la sequenza dei numeri già dati (`SEQUENZA`) o il limite di emissione (`EMISSIONE`). ⚠️ A
parità di data vince `SEQUENZA`, perché la sua frase può portare a una fattura da aprire, l'altra no.

---

### ⛔ Non basta l'ultima data del contatore

La soglia si compone per registro, serie e competenza del documento, perché i registri hanno **limiti di emissione diversi**: la sola
ultima data li ignorerebbe.

* La serie si risolve come la risolve chi numera: quella della fattura, o quella predefinita del registro.
* ⚠️ La competenza è quella della **fattura**; se manca, quella del lotto.
* ⭐ Il conto gira una volta per ogni combinazione **distinta**, non per fattura: un lotto massivo ha molte fatture e pochi
  registri.

---

### ⭐ Perché due funzioni

La porta di dichiarazione ha bisogno di sapere **quale** pavimento ha morso, per scegliere fra due errori. Ma la firma di
`vendite.fn_get_data_minima_numerabile_lotto` è un contratto: chi la chiama si aspetta una data sola. La funzione **vera** quindi
restituisce la coppia, e quella col nome in servizio resta come lettura sottile.

---

### ⚠️ È un cartello, non un lucchetto

Gira coi permessi di chi la chiama: una fattura del lotto che chi opera **non vede** non entra nel conto, e la soglia esce **più bassa
del vero**. È accettabile solo perché il cancello vero, in `vendite.fn_get_next_progressivo`, legge il contatore, che la row security
non ha.

⛔ Chi volesse usarla al posto del cancello sappia che sta sostituendo un presidio con un suggerimento.

---

### Una risposta c'è sempre

Se nessun registro ha una soglia, torna una riga vuota: «nessun vincolo». Chi chiama non deve distinguere «nessun vincolo» da «nessuna
risposta».

Il lotto **inesistente** e quello **non visibile** danno invece lo stesso errore. Il controllo c'è per distinguerli dal lotto senza
vincoli, che altrimenti risponderebbe allo stesso modo.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — lotto mancante o non positivo.
* `E_LOTTO_NON_TROVATO` — il lotto non esiste o non si vede.

---

### Note di migrazione

* 2026-08-26 — nasce accanto alla funzione della sola data, per portare anche l'origine e il limite di emissione.

---

{% include-markdown "signature-core.md" %}
