## 📘 Documentazione Concettuale – Funzione `script.fn_inizio_giorno_operativo`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_fuso_operativo](/dbzero/script/funzioni/fn_fuso_operativo) — il fuso dell'azienda, letto e validato in un posto solo
> * [script.fn_giorno_operativo](/dbzero/script/funzioni/fn_giorno_operativo) — la gemella che va dall'istante al giorno
>
> Guide:
>
> * [Linee guida SQL, §11.10](/linee-guida-sql#1110-timestamp-nudo-e-senza-fuso-si-scrive-timestamptz-sempre) — il fuso della sessione e il giorno di un istante

---

### 🎯 Scopo Principale

Restituisce l'istante in cui comincia un giorno nel fuso dell'azienda: è il confine dei filtri per giorno sulle colonne `timestamptz`.

---

### Un giorno è un intervallo di istanti

«Le righe del giorno D» sono quelle che cadono dall'inizio del giorno D, incluso, all'inizio del giorno dopo, escluso; «dal giorno A al giorno B» va dall'inizio di A all'inizio del giorno dopo B. La funzione si applica ai **confini**, non alla colonna: il filtro resta un confronto diretto sulla colonna, e l'indice lavora.

⛔ Confrontare un `timestamptz` con una data dà la mezzanotte nel fuso della **sessione** (dal backend, UTC), e mette nel giorno sbagliato ciò che succede fra la mezzanotte dell'azienda e quella della sessione.

Ai cambi d'ora il giorno aziendale dura 23 o 25 ore, e i confini lo seguono.

---

### Un giorno nullo dà nullo

Su un giorno nullo la funzione restituisce nullo, senza leggere il fuso: un confine assente non è un errore, perché i filtri per data sono facoltativi. Un fuso assente, vuoto o non riconosciuto ferma la chiamata, come in `script.fn_fuso_operativo`.

---

### Chi la usa

Le registrazioni e i piani di magazzino che lavorano «alla data» (inventario, rettifiche, trasferimenti, documenti di trasporto, resi), la potatura del giornale dei lavori, e il backend per i filtri per data delle liste.

---

### Codici errore

* `E_CONFIG_MANCANTE` — il fuso dell'azienda è assente, vuoto o non riconosciuto (lo solleva `script.fn_fuso_operativo`).

---

### Test

* `db/pgtap/script/test-fuso-operativo-v1.sql` — l'inizio del giorno d'estate e d'inverno, i giorni di 23 e di 25 ore, l'andata e ritorno col giorno di un istante, un altro fuso aziendale, il nullo.
* `db/pgtap/magazzino/test-inventario-alla-data-v1.sql` — l'inventario a una data, coi confini del giorno aziendale.

---

### Note di migrazione

* 2026-10-09 — nasce, con `script.fn_giorno_operativo`, al posto dei confronti fra istanti e date che usavano la mezzanotte della sessione.

---

{% include-markdown "signature-core.md" %}
