## 📘 Documentazione Concettuale – Funzione `script.fn_data_operativa`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_fuso_operativo](/dbzero/script/funzioni/fn_fuso_operativo) — il fuso dell'azienda, letto e validato in un posto solo
> * [script.fn_giorno_operativo](/dbzero/script/funzioni/fn_giorno_operativo) — il giorno aziendale di un istante qualunque
> * [script.fn_inizio_giorno_operativo](/dbzero/script/funzioni/fn_inizio_giorno_operativo) — l'istante in cui comincia un giorno, per filtrare
>
> Guide:
>
> * [Linee guida SQL, §11.10](/linee-guida-sql#1110-timestamp-nudo-e-senza-fuso-si-scrive-timestamptz-sempre) — il fuso della sessione e il giorno di un istante

---

### 🎯 Scopo Principale

Restituisce la data di oggi nel fuso dell'azienda, non in quello della sessione che chiama: è l'«oggi» del codice del database, al posto di `current_date`.

---

### ⛔ `current_date` dipende da chi chiama

`current_date` è il giorno nel fuso della **sessione**, e le sessioni che scrivono su questo database non hanno tutte lo stesso fuso: il backend si collega in UTC, una console o un processo pianificato nel fuso del server. Fra la mezzanotte dell'azienda e quella di UTC lo stesso documento, creato nello stesso istante, prendeva un giorno diverso secondo il canale da cui passava. Il danno è insidioso perché la data sbagliata è plausibile: è ieri.

Per questo nel codice del database «oggi» si scrive solo con questa funzione: nessuna funzione, vista o valore di default usa `current_date` o le sue varianti, e un presidio sul catalogo lo verifica.

---

### Il fuso lo chiede a `fn_fuso_operativo`

La funzione non legge il parametro del fuso: lo chiede a `script.fn_fuso_operativo`, la sede unica della lettura e della validazione. Ne eredita il comportamento: il fuso è il valore di default, uguale per tutti, senza override; un fuso assente, vuoto o non riconosciuto ferma la chiamata con `E_CONFIG_MANCANTE`, e non c'è mai un ripiego a UTC o a `current_date`. Qui resta solo la domanda «che giorno è oggi».

È lo stesso calcolo di `script.fn_giorno_operativo` applicato all'istante di adesso.

---

### Dentro una transazione la risposta non cambia

L'istante di adesso è quello d'inizio della transazione: dentro la stessa transazione la risposta è per costruzione sempre la stessa, ed è per questo che la funzione è `STABLE`. Un lavoro che attraversa la mezzanotte dentro una transazione sola porta il giorno in cui è cominciato.

---

### Codici errore

* `E_CONFIG_MANCANTE` — il fuso dell'azienda è assente, vuoto o non riconosciuto (lo solleva `script.fn_fuso_operativo`).

---

### Test

* `db/pgtap/script/test-fuso-operativo-v1.sql` — l'oggi dell'azienda coincide col giorno aziendale di adesso, e non dipende dal fuso della sessione; il fuso vuoto o assente ferma la chiamata.
* `db/pgtap/dbops/test-oggi-dal-fuso-aziendale-v1.sql` — il presidio sul catalogo: nessuna funzione, vista o default prende l'oggi dalla sessione.

---

### Note di migrazione

* 2026-08-25 — nasce per la data dei documenti, quando si scopre che le fatture create fra la mezzanotte e le due di notte portavano la data del giorno prima.
* 2026-10-08 — il fuso si valida quando lo si scrive, col registro dei parametri che puntano a una riga, e non più a ogni lettura.
* 2026-10-09 — la lettura e la validazione del fuso passano a `script.fn_fuso_operativo`; l'oggi dell'azienda diventa la regola per tutto il codice del database.

---

{% include-markdown "signature-core.md" %}
