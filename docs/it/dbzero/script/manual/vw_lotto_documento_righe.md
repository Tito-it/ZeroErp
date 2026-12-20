## 📘 Documentazione Concettuale – Vista `script.vw_lotto_documento_righe`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture) — le fatture di un lotto, il perimetro della vista
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — le righe delle bozze
> * [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) — il legame fra una riga di fattura e la riga di commessa
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — la riga di commessa, che porta la sorgente del documento
>
> Approfondimento funzioni:
>
> * [vendite.fn_gruppo_fatturabile_key_di_attivita](/dbzero/vendite/funzioni/fn_gruppo_fatturabile_key_di_attivita) — la chiave del documento, dalla riga di commessa
> * [vendite.fn_escludi_documento_da_giro](/dbzero/vendite/funzioni/fn_escludi_documento_da_giro) — la legge dal documento verso le bozze
> * [script.fn_gruppi_trascinati_da_uscita](/dbzero/script/funzioni/fn_gruppi_trascinati_da_uscita) — la legge dalla bozza verso i documenti

---

### 🎯 Scopo Principale

Dice quale bozza di un lotto contiene righe di quale documento: la terna lotto, fattura, chiave del documento, senza
ripetizioni.

Risponde a una domanda che una fattura da sola non sa risolvere: se tolgo questo documento dal giro, che cosa viene via
insieme a lui?

---

### Una relazione, letta nei due versi

La stessa relazione serve da due punti diversi:

* `vendite.fn_escludi_documento_da_giro` chiede quali bozze tocca un documento, per cancellarle;
* `script.fn_gruppi_trascinati_da_uscita` chiede quali documenti contiene una bozza, per dire chi viene trascinato.

Scritte separatamente sarebbero due catene da tenere allineate a mano. La vista è la catena unica.

---

### ⛔ Il documento si legge dalla riga di commessa

La chiave del documento non si calcola dalla riga di `vendite.attivita_fatturabili`: lì la sorgente è la commessa, da
cui l'attività nasce, e la chiave che ne verrebbe non corrisponde a nessun documento del lotto.

Il legame giusto è diretto: l'attività porta la riga di commessa da cui è nata, e quella riga porta la sorgente del
documento (l'ordine, il preventivo, il DDT…). La chiave la calcola `vendite.fn_gruppo_fatturabile_key_di_attivita` dal
tipo, dalla chiave del push e dalla commessa della riga: è la stessa funzione che usano le viste di emissione e di
competenza, così la chiave è uguale ovunque. Una riga di commessa senza documento (oneri, rettifiche) ha una chiave
propria della commessa.

---

### Due cose sul perimetro

* **Si guarda solo dentro un lotto.** Le fatture arrivano dal legame lotto-fatture: una fattura di un altro lotto che
  contenesse lo stesso documento non viene toccata dall'uscita, e nominarla prometterebbe un effetto che non c'è.
* **La vista rispetta i permessi di chi legge** (`security_invoker`): le righe di commessa hanno il filtro di perimetro
  emittente, e il collegamento alla commessa è il perimetro.

---

### Note di migrazione

* 2026-09-08 — nasce con l'uscita di un documento dal giro di fatturazione.
* La chiave passa poi a `vendite.fn_gruppo_fatturabile_key_di_attivita`, l'ingresso unico della chiave di gruppo a
  partire da una riga di commessa; prima la vista chiamava direttamente il costruttore della chiave.

---

{% include-markdown "signature-core.md" %}
