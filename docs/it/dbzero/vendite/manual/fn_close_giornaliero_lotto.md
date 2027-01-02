## 📘 Documentazione Concettuale – Funzione `vendite.fn_close_giornaliero_lotto`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto che si chiude
> * [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture) — le sue fatture
> * [vendite.correzioni_fatture](/dbzero/vendite/tabelle/correzioni_fatture) — chi ha una correzione aperta resta indietro
>
> Approfondimento funzioni:
>
> * [vendite.fn_lotto_proietta_stato_step](/dbzero/vendite/funzioni/fn_lotto_proietta_stato_step) — scrive lo stato del lotto
> * [vendite.fn_fattura_proietta_stato](/dbzero/vendite/funzioni/fn_fattura_proietta_stato) — scrive lo stato di ogni fattura
> * [vendite.fn_sync_lotto_fatture_stato](/dbzero/vendite/funzioni/fn_sync_lotto_fatture_stato) — la strada con cui il giro chiude davvero un lotto giornaliero
> * [vendite.fn_chiudi_correzione_fattura](/dbzero/vendite/funzioni/fn_chiudi_correzione_fattura) — riporta avanti la fattura corretta
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — lo stato operativo del lotto

---

### 🎯 Scopo Principale

Chiude un lotto di tipo **GIORNALIERO** e porta lui e le sue fatture nello stato fiscale indicato, di norma quello di fattura
inviata.

---

### Lo stato lo scrivono i verbi

Di suo scrive solo lo stato operativo del lotto, `CHIUSO`. Lo stato fiscale del lotto lo scrive il verbo di processo del lotto, che
accetta solo lo stato di uno step della sua pipeline; quello delle fatture il verbo della fattura, una per una, in ordine di id.

⭐ La fattura con una **correzione aperta** resta indietro: la riporta avanti la chiusura della correzione. Il lotto si chiude lo
stesso.

---

### I due conteggi

Il primo è il lotto chiuso. Il secondo conta le fatture passate al verbo, comprese quelle che erano già nello stato chiesto; le
fatture in correzione non si contano.

---

### ⚠️ Che cosa oggi non copre

* **Nessun servizio la chiama.** Il giro chiude un lotto giornaliero in altri due modi: con lo step di uno stato che chiude il lotto
  (`chiude_lotto` del vocabolario), e con l'allineamento delle fatture quando il giornaliero arriva in inviata
  (`vendite.fn_sync_lotto_fatture_stato`) (LO-23).
* **Il lotto che non c'è risponde col codice sbagliato**: `E_VALORE_MANCANTE` («indicare un valore») invece di
  `E_LOTTO_NON_TROVATO`. Vale anche per un lotto fuori dal perimetro di chi agisce (LO-3).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — manca il lotto o lo stato, oppure il lotto non è giornaliero.
* `E_VALORE_MANCANTE` — il lotto non si legge (vedi sopra).
* Dai due verbi: lo stato che non è uno step della pipeline, il passaggio fuori matrice, il lotto fermo.

---

### Test

* `db/pgtap/vendite/test-correzione-fattura-v1.sql` — la chiusura salta la fattura in correzione.

---

{% include-markdown "signature-core.md" %}
