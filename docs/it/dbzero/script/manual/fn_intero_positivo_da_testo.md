## 📘 Documentazione Concettuale – Funzione `script.fn_intero_positivo_da_testo`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.parameters](/dbzero/config/tabelle/parameters) — i parametri, scritti come testo
>
> Approfondimento funzioni:
>
> * [script.fn_valore_parametro_non_conforme](/dbzero/script/funzioni/fn_valore_parametro_non_conforme) — la forma ammessa, la stessa usata in scrittura
> * [script.fn_login_parametri](/dbzero/script/funzioni/fn_login_parametri) — i parametri del login
> * [script.fn_iscrizione_parametri](/dbzero/script/funzioni/fn_iscrizione_parametri) — i parametri dell'iscrizione
> * [dbops.fn_idempotency_soglia_secondi](/dbzero/dbops/funzioni/fn_idempotency_soglia_secondi) — la soglia delle richieste ripetute
> * [vendite.fn_listini_in_scadenza_senza_successore](/dbzero/vendite/funzioni/fn_listini_in_scadenza_senza_successore) — i giorni di preavviso dei listini
>
> Guide:
>
> * [Configurazione e Gestione Parametri](/guide/configurazione-e-gestione-parametri) — come si legge e si cambia un parametro

---

### 🎯 Scopo Principale

Trasforma in numero il valore di un parametro che dev'essere un intero positivo, oppure si ferma dicendo quale parametro è sbagliato.

I parametri sono salvati come testo. Chi ne legge uno per contare minuti, tentativi o giorni passa da qui, invece di
convertirlo da sé con una regola un po' diversa.

---

### Che cosa è ammesso

Da 1 a 999999, scritto solo con le cifre: niente zero, zeri iniziali, segno, decimali o spazi. È la stessa forma che i
guard pretendono quando il parametro si scrive, perché la chiedono alla stessa funzione.

---

### ⛔ Niente ripiego

Un valore assente o sbagliato è un'installazione da sistemare. Un numero di ripiego la farebbe sembrare a posto, con un limite che
nessuno ha scelto. Nemmeno gli spazi si tolgono: un valore che li ha non è passato dai guard.

La funzione non legge i parametri: il valore lo passa chi chiama, insieme al nome del parametro, che serve al messaggio.

---

### Codici errore

* `E_CONFIG_MANCANTE`: il valore manca o non è un intero positivo.
* `E_SCRIPT_CHIAMATA_NON_VALIDA`: chi chiama non ha detto il nome del parametro.

---

### Test

* `db/pgtap/script/test-intero-positivo-da-testo-v1.sql` — le forme ammesse e quelle rifiutate, e che la regola non abbia
  una seconda copia.

---

{% include-markdown "signature-core.md" %}
