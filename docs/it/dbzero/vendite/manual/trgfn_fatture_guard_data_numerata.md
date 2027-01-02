## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_fatture_guard_data_numerata`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la tabella su cui è montato
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_fatture_guard_numero_fiscale](/dbzero/vendite/funzioni/trgfn_fatture_guard_numero_fiscale) — il fratello che ferma numero, serie, anno e registro
> * [vendite.trgfn_fatture_numerata_non_annulabile](/dbzero/vendite/funzioni/trgfn_fatture_numerata_non_annulabile) — il fratello che ferma l'annullamento
> * [vendite.fn_imposta_data_documento_lotto](/dbzero/vendite/funzioni/fn_imposta_data_documento_lotto) — la strada per cambiare la data di un lotto
> * [vendite.fn_get_next_progressivo](/dbzero/vendite/funzioni/fn_get_next_progressivo) — il cancello sulla data, prima del numero
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — la data e il numero di una fattura

---

### 🎯 Scopo Principale

Rende immutabile la data di una fattura da quando ha un numero.

Dalla data dipendono l'anno del sezionale, il contatore che ha dato il numero e il piano delle rate. Il motore controlla
la data **prima** di dare il numero; questo guard impedisce di cambiarla **dopo**.

---

### ⛔ Conta il numero, non lo stato

La fattura prende il numero mentre è ancora emessa, e diventa definitiva dopo. Una soglia scritta sugli stati lascerebbe
una finestra in cui il documento ha già un numero fiscale e la data è ancora modificabile. La domanda giusta non è «a che
punto è il documento», ma «ha già un numero?».

Si confrontano i valori: riscrivere la stessa data passa.

⚠️ Il congelamento delle fatture definitive **non** basta: sulla testata quel controllo ferma solo le fotografie di
azienda e cliente, non la data.

---

### Perché un codice suo

Esiste già un errore generico per le colonne che non si modificano, ma dice **che cosa** e non **perché**. Qui il perché è
tutto: il documento è già uscito con un numero.

* Nella frase va il **numero**, non l'id: è quello che l'operatore ha sotto gli occhi.
* Il contesto porta il bersaglio, cioè la fattura, e **nessun campo da accendere**: a non consentirlo è la situazione, non
  un valore da correggere.

---

### Come si cambia allora una data

Prima del numero, dichiarandola sul lotto: quel verbo salta apposta le fatture già numerate, invece di sbattere qui. Dopo
il numero non si cambia. Anche la correzione di una fattura numerata tiene la data.

---

### Codici errore

* `E_FATTURA_DATA_NON_MODIFICABILE` — cambio della data di una fattura numerata.

---

### Test

* `db/pgtap/vendite/test-data-documento-v1.sql` — la data si cambia prima del numero, non dopo, e la frase nomina il
  numero.
* `db/pgtap/dbops/test-immutabilita-parla-per-prima-v1.sql` — il guard parla prima degli altri controlli della tabella.

---

{% include-markdown "signature-core.md" %}
