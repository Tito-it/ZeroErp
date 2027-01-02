## 📘 Documentazione Concettuale – Funzione `vendite.fn_get_data_minima_numerabile_lotto`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto di cui si chiede la data
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_pavimento_lotto](/dbzero/vendite/funzioni/fn_get_pavimento_lotto) — la funzione vera: la data e quale regola l'ha decisa
> * [vendite.fn_get_pavimento_sequenza](/dbzero/vendite/funzioni/fn_get_pavimento_sequenza) — uno dei due pavimenti, per registro
> * [vendite.fn_imposta_data_documento_lotto](/dbzero/vendite/funzioni/fn_imposta_data_documento_lotto) — dichiara la data del lotto
> * [vendite.fn_get_next_progressivo](/dbzero/vendite/funzioni/fn_get_next_progressivo) — il cancello vero, quando si numera
>
> Guide:
>
> * [Numerazione dei documenti e codici](/guide/numerazione-documenti-e-codici) — perché una data non può tornare indietro

---

### 🎯 Scopo Principale

Dice da quale data in poi **tutte** le fatture non ancora numerate di un lotto possono prendere un numero. È la data minima del
dialogo con cui l'operatore rende definitivo il lotto.

L'operatore dichiara **una** data per l'intero atto, quindi ha bisogno di **una** soglia. Una risposta vuota vuol dire che non c'è
nessun vincolo.

---

### ⭐ Una lettura sottile, e perché resta

Non decide niente: legge `vendite.fn_get_pavimento_lotto` e ne butta via l'origine, cioè quale regola ha deciso la data. Come si compone
la soglia, e perché è la più restrittiva fra i registri del lotto, sta nella pagina di quella funzione.

La firma è un **contratto**: chi la chiama si aspetta una data sola. Cambiarla per aggiungere un'informazione che serve a un solo
chiamante avrebbe fatto pagare a tutti il bisogno di uno. ⛔ Chi ha bisogno anche dell'origine chiama direttamente l'altra.

---

### ⚠️ È un cartello, non un lucchetto

Serve ad aprire il calendario già sulla data giusta, così il rifiuto diventa l'eccezione. Una fattura del lotto che chi opera non vede
non entra nel conto, e la data può uscire **più bassa del vero**. Se il cartello e il cancello divergono comanda il cancello, che
legge il contatore del registro.

---

### Codici errore

Arrivano dalla funzione letta: `E_VENDITE_CHIAMATA_NON_VALIDA` se il lotto manca, `E_LOTTO_NON_TROVATO` se non esiste o non si vede.

---

### Note di migrazione

* 2026-08-26 — il calcolo passa a `vendite.fn_get_pavimento_lotto`, che compone due pavimenti. Prima questa funzione guardava
  solo l'ultima data del contatore, e ignorava il limite di emissione.

---

{% include-markdown "signature-core.md" %}
