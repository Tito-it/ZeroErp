## 📘 Documentazione Concettuale – Funzione `script.fn_login_parametri`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.parameters](/dbzero/config/tabelle/parameters) — dove stanno i cinque numeri
>
> Approfondimento funzioni:
>
> * [script.fn_check_blocco_login](/dbzero/script/funzioni/fn_check_blocco_login) — la legge prima della password
> * [script.fn_registra_tentativo_login](/dbzero/script/funzioni/fn_registra_tentativo_login) — la legge dopo la password
> * [script.fn_login_attesa_secondi](/dbzero/script/funzioni/fn_login_attesa_secondi) — la formula dell'attesa
> * [script.fn_intero_positivo_da_testo](/dbzero/script/funzioni/fn_intero_positivo_da_testo) — la conversione che si ferma su un valore sbagliato
>
> Guide:
>
> * [Configurazione e gestione dei parametri](/guide/configurazione-e-gestione-parametri) — default e override

---

### 🎯 Scopo Principale

Legge in una volta sola i cinque numeri della protezione del login, dal valore di default dei parametri di sistema.

| Parametro | Che cosa decide |
| --- | --- |
| `login_max_tentativi_falliti` | quanti errori di fila da una macchina prima del freno |
| `login_blocco_minuti` | quanto dura il freno su quella macchina |
| `login_tetto_credenziale` | dopo quanti errori di fila, da qualunque macchina, parte l'attesa |
| `login_attesa_base_secondi` | l'attesa al primo passo; poi raddoppia |
| `login_attesa_max_secondi` | l'attesa massima |

---

### Valori globali, senza override

Legge il default nudo del parametro, non la cascata degli override: la protezione del login non si personalizza, e prima
del login l'utente non è noto.

---

### ⛔ Nessun ripiego

Se un parametro manca, è vuoto o non è un numero intero positivo, la funzione si ferma con `E_CONFIG_MANCANTE`, sul primo
sbagliato nell'ordine della tabella: meglio un login che dice perché di una protezione tarata a caso.

L'iscrizione ha i suoi parametri, letti da `fn_iscrizione_parametri`: il login conta fallimenti, l'iscrizione conta
domande.

---

### Codici errore

* `E_CONFIG_MANCANTE` — un parametro assente, vuoto o non intero positivo.

---

### Test

* `test-credenziale-login-v1.sql`, `test-credenziale-login-tempo-v1.sql`, `test-login-nome-inesistente-v1.sql` — i
  numeri si leggono da qui, non si ricopiano.
* `test-intero-positivo-da-testo-v1.sql` — la conversione fail-loud.

---

### Note di migrazione

* 2026-09-25 — nasce con i due parametri del freno; i tre dell'attesa arrivano lo stesso giorno.

---

{% include-markdown "signature-core.md" %}
