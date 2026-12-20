## 📘 Documentazione Concettuale – Funzione `script.fn_fuso_operativo`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.parameters](/dbzero/config/tabelle/parameters) — il parametro `SYSTEM_FUSO_ORARIO`, che vale per tutti
> * [config.parameter_fk_surrogate](/dbzero/config/tabelle/parameter_fk_surrogate) — la regola che valida il nome del fuso quando lo si scrive
>
> Approfondimento funzioni:
>
> * [script.fn_data_operativa](/dbzero/script/funzioni/fn_data_operativa) — che giorno è oggi per l'azienda
> * [script.fn_giorno_operativo](/dbzero/script/funzioni/fn_giorno_operativo) — in che giorno aziendale cade un istante
> * [script.fn_inizio_giorno_operativo](/dbzero/script/funzioni/fn_inizio_giorno_operativo) — quando comincia un giorno aziendale
> * [script.fn_ambiente_installazione](/dbzero/script/funzioni/fn_ambiente_installazione) — un altro dato dell'installazione senza override né ripiego
>
> Guide:
>
> * [Configurazione e gestione parametri](/guide/configurazione-e-gestione-parametri) — i parametri che valgono per tutti
> * [Linee guida SQL, §11.10](/linee-guida-sql#1110-timestamp-nudo-e-senza-fuso-si-scrive-timestamptz-sempre) — il fuso della sessione e il giorno di un istante

---

### 🎯 Scopo Principale

Restituisce il nome del fuso orario dell'azienda, letto dal parametro `SYSTEM_FUSO_ORARIO`: è la sede unica della lettura e della validazione del fuso.

Chi deve passare da un istante al calendario dell'azienda, o dal calendario a un istante, lo chiede qui; nessun altro legge il parametro.

---

### Il fuso è un dato, uguale per tutti

Il fuso sta nella configurazione, non è una costante nel codice. La funzione legge il **valore di default** e non passa dalla cascata degli override: il parametro vale per tutti (`ammette_override = false`), perché un fuso per utente o per gruppo darebbe allo stesso fatto giorni diversi secondo chi lo guarda.

---

### ⛔ Fail-loud su tre guasti, nessun ripiego

La funzione si ferma con `E_CONFIG_MANCANTE` in tre casi:

1. il parametro non c'è;
2. il parametro c'è ma è vuoto o di soli spazi: il registro che valida il nome ammette il vuoto, come per ogni parametro, e il vuoto si ferma qui;
3. il nome c'è, ma il sistema non lo riconosce come fuso.

Non c'è mai un ripiego a UTC: sarebbe la scelta all'apparenza prudente, ed è invece il difetto che la funzione chiude, una data plausibile e sbagliata.

---

### ⭐ Il nome si valida quando lo si scrive

Che il nome sia un fuso valido lo decide il registro dei parametri che puntano a una riga, alla scrittura: il valore deve stare fra i fusi che il sistema conosce. Rileggerlo a ogni chiamata costerebbe una lettura dell'intero archivio dei fusi, e i lettori stanno dentro viste lette riga per riga.

Il terzo controllo qui sopra resta come rete di sicurezza: scatta solo per un nome sparito dall'archivio dei fusi del sistema operativo, o scritto mentre la regola del registro era spenta. Senza, la conversione solleverebbe un errore grezzo e il guasto arriverebbe al backend come errore non tradotto. La validazione non può stare **solo** nella rete: la conversione accetta anche forme che non sono fusi geografici (un «UTC+1» col segno rovesciato), che darebbero un giorno plausibile e sbagliato.

---

### Chi la usa

* le tre funzioni del giorno aziendale: `script.fn_data_operativa`, `script.fn_giorno_operativo`, `script.fn_inizio_giorno_operativo`;
* il backend, che lo passa anche al frontend: un solo fuso in tutta l'applicazione, per l'«oggi» e per le ore a video.

---

### ⚠️ Che cosa oggi non copre

* `vendite.fn_sync_contabili_fondo_fattura` chiede il fuso e calcola da sé il giorno di un istante: è il calcolo di `script.fn_giorno_operativo` ricopiato, fuori dalla sede che lo possiede.

---

### Codici errore

* `E_CONFIG_MANCANTE` — il fuso è assente, vuoto o non riconosciuto dal sistema; nel terzo caso il messaggio nomina il valore.

---

### Test

* `db/pgtap/script/test-fuso-operativo-v1.sql` — il fuso restituito, nessun'altra funzione che legge il parametro, il parametro vuoto, assente o non riconosciuto.

---

### Note di migrazione

* 2026-10-09 — nasce come sede unica del fuso: prima lo leggeva e lo validava `script.fn_data_operativa` da sola, e nascevano le funzioni del giorno di un istante.

---

{% include-markdown "signature-core.md" %}
