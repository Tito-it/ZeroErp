## 📘 Documentazione Concettuale – Funzione `vendite.fn_esito_gruppi_giro`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti_gruppi](/dbzero/vendite/tabelle/fatturazione_lotti_gruppi) — il **richiesto**: il perimetro del giro, già persistito
>
> Approfondimento viste:
>
> * [vendite.vw_lotti_gruppi_serviti](/dbzero/vendite/views/vw_lotti_gruppi_serviti) — il **fatto**: che cosa ciascun lotto ha servito
>
> Approfondimento funzioni:
>
> * [vendite.fn_list_emittibili_lane](/dbzero/vendite/funzioni/fn_list_emittibili_lane) — `gruppi_coperti` resta la diagnosi **prima** dell'esecuzione
> * [vendite.fn_diagnostica_gruppi_fatturabili](/dbzero/vendite/funzioni/fn_diagnostica_gruppi_fatturabili) — il **perché** un gruppo non è candidabile

---

### 🎯 Scopo Principale

Dice che fine ha fatto ogni gruppo di un giro di fatturazione: si passano i lotti del giro e si riceve una riga
per gruppo, con un verdetto fra tre.

| Verdetto | Che cosa vuol dire |
| --- | --- |
| `SERVITO` | almeno un'attività del gruppo è finita su una fattura di questi lotti |
| `NON_SERVITO` | no, e restano righe non emesse: c'è lavoro fermo, si agisce |
| `FATTURATO_ALTROVE` | no, non resta nulla da emettere, e le righe risultano fatturate da lotti **diversi** da questi |

---

### ⭐ Perché prende solo i lotti

Sembrerebbe naturale passarle anche l'elenco dei gruppi richiesti. Non serve, e non doverlo fare **è** il punto.

Chi crea i lotti scrive l'intero elenco richiesto su **ogni** lotto del giro, nella stessa transazione che crea il
lotto. Il richiesto è quindi un dato persistito: dai soli lotti la funzione ricava richiesti **e** serviti, tutti e
due *misurati*, e l'uguaglianza «richiesti = serviti + non serviti» regge **per costruzione**. Un parametro coi
gruppi richiesti riaprirebbe la porta a passare la *previsione* (`gruppi_coperti`) al posto della *misura*, che è
il difetto da cui questa funzione nasce.

E poiché i lotti sopravvivono al giro, la domanda si può rifare il giorno dopo.

---

### 🔒 I lotti devono essere tutti visibili

La funzione legge sotto la row security di chi chiama. Un lotto fuori dal perimetro sparirebbe insieme alle sue
fatture, e un gruppo fatturato benissimo uscirebbe `NON_SERVITO`: un falso allarme con l'aria di un dato. Zero non è
una misura: è ciò che si vede quando non si vede.

Per questo **i lotti si validano prima**. Se anche uno solo non è visibile la funzione **solleva**
`E_LOTTO_NON_TROVATO`, invece di rispondere su un perimetro dimezzato. «Non esiste» e «non lo puoi vedere» danno la
stessa risposta di proposito: distinguerli sarebbe una fuga di informazione.

Anche i lotti nominati nella risposta passano dalla tabella dei lotti: una riga fatturata da un lotto che chi chiede
non vede non ne mostra l'identificativo.

---

### ⚠️ `n_attivita_residue` non è decorativo

Senza, la classificazione sarebbe sbagliata in modo *plausibile*. Un gruppo con delle vecchie righe fatturate da un
altro lotto e delle righe nuove rimaste ferme risulterebbe `FATTURATO_ALTROVE`, mentre le righe nuove sono
esattamente il lavoro perso che si sta cercando.

Il residuo distingue *«non c'è più niente da fare»* da *«c'è ancora da fare»*, e va **misurato**, non dedotto. Per
questo **l'ordine delle domande è la regola**, e non è commutabile:

```text
1. fatturato qui?        → SERVITO
2. resta del non emesso? → NON_SERVITO      ← prima di «altrove», sempre
3. fatturato altrove?    → FATTURATO_ALTROVE
4. altrimenti            → NON_SERVITO
```

Il conteggio guarda le sole righe `NON_EMESSA` e non riapplica i criteri della lane (approvata, tipo documento,
competenza). Non è una semplificazione: il **perché** una riga non sia candidata lo dice
`vendite.fn_diagnostica_gruppi_fatturabili`. Due funzioni per due domande, non due copie della stessa regola.

---

### ℹ️ Il giro di massa

Un lotto massivo non ha perimetro persistito, quindi «richiesti» è vuoto. La funzione non torna a mani vuote:
restituisce i gruppi **serviti**, con `richiesto` falso. La colonna esiste apposta perché la riga sia leggibile da
sola, senza che il chiamante debba sapere in quale modalità girava il giro.

---

### 🧾 È una lettura su richiesta

La chiave di gruppo si calcola una volta per ogni riga di commessa che si esamina: l'esito di un giro si apre, non
si chiama in ciclo.

---

### Codici errore

| Codice | Quando |
| --- | --- |
| `E_PARAMETRO_INVALIDO` | elenco dei lotti nullo o vuoto, o con un id nullo o non positivo |
| `E_LOTTO_NON_TROVATO` | almeno un lotto non esiste o è fuori dal perimetro di chi chiede; il contesto porta quali |

---

### Test

* `db/pgtap/vendite/test-esito-gruppi-giro-v1.sql` — i tre verdetti su un giro costruito, il giro di massa, i lotti
  non visibili.

---

### Note di migrazione

* 2026-08-15 — nasce per dare un consuntivo al giro, che prima leggeva la sola previsione
  (brief-db-emittibilita-visibile-e-sbloccabile §8.2, §9).

---

{% include-markdown "signature-core.md" %}
