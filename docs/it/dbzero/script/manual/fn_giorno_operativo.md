## 📘 Documentazione Concettuale – Funzione `script.fn_giorno_operativo`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_fuso_operativo](/dbzero/script/funzioni/fn_fuso_operativo) — il fuso dell'azienda, letto e validato in un posto solo
> * [script.fn_inizio_giorno_operativo](/dbzero/script/funzioni/fn_inizio_giorno_operativo) — la gemella per filtrare per giorno
> * [script.fn_data_operativa](/dbzero/script/funzioni/fn_data_operativa) — il giorno aziendale di adesso
> * [script.fn_mese_di](/dbzero/script/funzioni/fn_mese_di) — il mese, che si ricava dal giorno restituito qui
>
> Guide:
>
> * [Linee guida SQL, §11.10](/linee-guida-sql#1110-timestamp-nudo-e-senza-fuso-si-scrive-timestamptz-sempre) — il fuso della sessione e il giorno di un istante

---

### 🎯 Scopo Principale

Restituisce il giorno, nel fuso dell'azienda, in cui cade un istante: è il modo di **proiettare** un `timestamptz` sul calendario dell'azienda.

---

### ⛔ Il cast a data calcola nel fuso della sessione

Convertire un istante in data, o troncarlo al mese, calcola nel fuso della **sessione**: lo stesso istante cadeva in due giorni secondo chi lo leggeva (il backend in UTC, una console o un processo pianificato nel fuso del server). Questa funzione prende il fuso da `script.fn_fuso_operativo` e dà lo stesso giorno a chiunque.

Il mese di un istante si ricava dal giorno restituito qui, non dall'istante: prima il giorno aziendale, poi il mese.

---

### ⚠️ Proiettare, non filtrare

Applicata a una colonna dentro un filtro («le righe del giorno D»), la funzione impedisce all'indice della colonna di lavorare. Per filtrare per giorno si usano i confini di `script.fn_inizio_giorno_operativo` (dall'inizio del giorno D all'inizio del giorno dopo): la funzione sta sui confini, non sulla colonna. Questa serve a calcolare il giorno di una riga già scelta, o a mostrarlo.

---

### Un istante nullo dà nullo

Su un istante nullo la funzione restituisce nullo senza leggere il fuso. Un fuso assente, vuoto o non riconosciuto ferma la chiamata, come in `script.fn_fuso_operativo`.

---

### Chi la usa

I guard e le funzioni che devono sapere in che giorno è successa una cosa (la validità di un titolo IVA o di una forma giuridica, un movimento di magazzino, la potatura del giornale dei lavori), le viste della dashboard per la competenza, il backend. Anche `script.fn_data_operativa` è lo stesso calcolo, applicato all'istante di adesso.

---

### ⚠️ Che cosa oggi non copre

* `vendite.fn_sync_contabili_fondo_fattura` non la chiama: chiede il fuso e ricopia lo stesso calcolo per il giorno di assegnazione. Il risultato coincide, ma la regola vive in due posti.

---

### Codici errore

* `E_CONFIG_MANCANTE` — il fuso dell'azienda è assente, vuoto o non riconosciuto (lo solleva `script.fn_fuso_operativo`).

---

### Test

* `db/pgtap/script/test-fuso-operativo-v1.sql` — un istante poco prima della mezzanotte UTC che è già il giorno dopo per l'azienda, l'andata e ritorno con l'inizio del giorno, l'indipendenza dal fuso della sessione, un altro fuso aziendale, il nullo.
* `db/pgtap/script/test-mese-di-un-giorno-v1.sql` — il mese ricavato dal giorno aziendale.

---

### Note di migrazione

* 2026-10-09 — nasce, con `script.fn_inizio_giorno_operativo`, al posto dei cast a data e dei troncamenti al mese che calcolavano nel fuso della sessione.

---

{% include-markdown "signature-core.md" %}
