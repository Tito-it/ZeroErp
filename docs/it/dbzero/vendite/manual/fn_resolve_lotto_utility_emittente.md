## 📘 Documentazione Concettuale – Funzione `vendite.fn_resolve_lotto_utility_emittente`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — da cui l'utility
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — l'emittente, e se è attivo
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_get_emittente_fiscale_id](/dbzero/anagrafiche/funzioni/fn_get_emittente_fiscale_id) — l'emittente di un billing account, o il predefinito
> * [vendite.fn_get_or_create_lotto](/dbzero/vendite/funzioni/fn_get_or_create_lotto) — la porta del giro, che la chiama
> * [vendite.fn_create_fatturazione_lotto](/dbzero/vendite/funzioni/fn_create_fatturazione_lotto) — la creazione del lotto

---

### 🎯 Scopo Principale

Decide l'utility e l'emittente di un lotto a partire da ciò che il chiamante ha indicato, e rifiuta le combinazioni che non
tornano.

---

### L'utility

Col billing account è la sua. Se il chiamante ne indica anche una, deve essere la stessa. Senza billing account resta quella indicata, e
può restare vuota: pretenderla non tocca a questa funzione.

---

### L'emittente

* **Col billing account** è il suo. Se il chiamante ne indica anche uno, deve essere lo stesso.
* **Senza billing account** vale quello indicato; se non c'è, quello **predefinito**. Un lotto di norma non ha un billing account, perché
  raccoglie le fatture di molti: il ripiego è ciò che gli dà un'azienda.

⚠️ L'emittente si cerca **sempre**, anche quando il chiamante lo ha già indicato e non c'è un billing account. Se non esiste un
emittente predefinito, la chiamata è rifiutata lo stesso.

Che l'emittente sia attivo si controlla solo se il chiamante lo chiede: su un lotto che esiste già non serve, l'emittente è il
suo.

---

### Gli errori portano il nome di chi chiama

Il nome del chiamante arriva come parametro e finisce nell'errore: chi legge il registro vede il verbo da cui è partito, non questa
funzione. Il parametro dell'ambito, invece, non lo legge nessun ramo.

---

### ⚠️ Che cosa oggi non copre

* **La frase del rifiuto nomina un lotto che non c'è.** Se l'emittente indicato non è quello del billing account,
  `E_LOTTO_PARAMETRO_NON_COERENTE` esce con «(lotto_id BA)»: a questo punto un lotto può non esistere ancora (LO-2).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — un id indicato non è positivo.
* `E_VALORE_MANCANTE` — dal billing account non si ricava un'utility.
* `E_CLIENTE_UTILITY_MISMATCH_BA` — l'utility indicata non è quella del billing account.
* `E_LOTTO_PARAMETRO_NON_COERENTE` — l'emittente indicato non è quello del billing account.
* `E_CODICE` — l'emittente non è attivo, quando il controllo è chiesto.
* Dalla ricerca dell'emittente: `E_BILLING_ACCOUNT_NOT_FOUND` ed `E_EMITTENTE_DEFAULT_MISSING`.

---

### Test

* `db/pgtap/vendite/test-lotti-attivita-stato-esecuzione-v2.sql` — l'utility dal billing account, e il rifiuto di una diversa.
* `db/pgtap/anagrafiche/test-fn-get-emittente-fiscale-id-v1.sql` — il ripiego sul predefinito.

---

{% include-markdown "signature-core.md" %}
