## 📘 Documentazione Concettuale – Funzione `script.fn_prima_chiave_estranea`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_guard_campi_ammessi](/dbzero/script/funzioni/fn_guard_campi_ammessi) — il guard dei verbi di creazione e modifica, che la chiama
> * [config.fn_pannello_scrivi](/dbzero/config/funzioni/fn_pannello_scrivi) — il pannello di configurazione, che la chiama
> * [script.fn_scrivi_riga_da_jsonb](/dbzero/script/funzioni/fn_scrivi_riga_da_jsonb) — la scrittura che viene dopo il filtro

---

### 🎯 Scopo Principale

Dato un payload JSON e l'elenco delle chiavi ammesse, restituisce la prima chiave fuori elenco, in ordine alfabetico,
oppure nessun valore se sono tutte ammesse.

---

### Un campo che non si scrive si rifiuta col suo nome

È la regola «un campo che non si scrive si rifiuta col suo nome, non si scarta in silenzio». La funzione trova il nome;
il codice d'errore e il contesto li sceglie chi rifiuta:

* `script.fn_guard_campi_ammessi`, il guard dei verbi di creazione e modifica, solleva `E_CAMPO_NON_AMMESSO`;
* `config.fn_pannello_scrivi`, il pannello di configurazione, solleva `E_PANNELLO_CAMPO_NON_AMMESSO`.

L'ordine alfabetico rende la risposta stabile: lo stesso payload sbagliato nomina sempre lo stesso campo.

---

### Che cosa vuole in ingresso

* Un elenco delle chiavi ammesse **vuoto o assente non ammette niente**: ogni chiave del payload è estranea.
* Il payload dev'essere un **oggetto** JSON. Un array o un valore semplice fanno fallire la lettura delle chiavi con un
  errore di PostgreSQL: lo controlla chi chiama, prima.

È pura e immutabile: non legge tabelle e non scrive.

---

### Test

* `db/pgtap/script/test-fn-scrivi-riga-da-jsonb-v1.sql`: la forma (immutabile, SQL) e i casi della prima chiave
  estranea (tutte ammesse, la prima in ordine alfabetico, elenco assente, payload vuoto).

---

### Note di migrazione

* 2026-10-17 — nasce per il pannello di configurazione e i verbi di creazione, come sede unica della ricerca della chiave
  non ammessa.

---

{% include-markdown "signature-core.md" %}
