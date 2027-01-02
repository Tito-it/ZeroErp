## 📘 Documentazione Concettuale – Funzione `vendite.fn_ricalcola_fattura`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [vendite.fn_ricalcola_riepilogo_iva_fattura](/dbzero/vendite/funzioni/fn_ricalcola_riepilogo_iva_fattura) — il primo passo
> * [vendite.fn_ricalcola_totali_fattura](/dbzero/vendite/funzioni/fn_ricalcola_totali_fattura) — il secondo passo
> * [vendite.fn_ricalcola_riepiloghi_iva_lotto](/dbzero/vendite/funzioni/fn_ricalcola_riepiloghi_iva_lotto) — gli stessi due passi per un lotto
> * [vendite.fn_genera_scadenze_fattura](/dbzero/vendite/funzioni/fn_genera_scadenze_fattura) — il piano rate, che qui non si rifà

---

### 🎯 Scopo Principale

Rifà i conti di **una** fattura dalle sue righe: prima i riepiloghi IVA, poi i totali di testata.

Serve a chi ha cambiato le righe o il trattamento IVA di una fattura sola; il giro del lotto fa gli stessi due passi su tutte.

---

### L'ordine è la regola

I totali si leggono dai riepiloghi: rifarli prima darebbe i totali di ieri. La funzione esiste perché chi ricalcola non debba
ricordarsi l'ordine, né possa fare un passo solo.

---

### Solo prima del congelamento

La soglia la tiene il primo passo: il ricalcolo dei riepiloghi rifiuta una fattura congelata, e i totali non si toccano.

---

### ⚠️ Il piano rate resta quello di prima

Se la fattura ha già le rate, chi chiama rigenera anche quelle: altrimenti la loro somma non è più il totale a pagare, e la
numerazione si ferma.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — id della fattura mancante o non positivo.
* Quelli dei due passi, che passano di qui.

---

### Test

* `db/pgtap/vendite/test-correzione-fattura-v1.sql` — il ricalcolo dentro la correzione di una fattura.

---

{% include-markdown "signature-core.md" %}
