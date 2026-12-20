## 📘 Documentazione Concettuale – Funzione `script.fn_check_commessa_chiudibile`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — le righe, con i loro due stati di approvazione e di emissione
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_commesse_guard_transizione](/dbzero/vendite/funzioni/trgfn_commesse_guard_transizione) — il guard che, entrando nella chiusa, solleva il primo motivo
> * [script.fn_available_actions_commessa](/dbzero/script/funzioni/fn_available_actions_commessa) — la capability che spegne «Chiudi» e mostra il motivo
> * [script.fn_check_commessa_pronta_fatturazione](/dbzero/script/funzioni/fn_check_commessa_pronta_fatturazione) — il guard d'ingresso speculare
> * [script.fn_check_commessa_annullabile](/dbzero/script/funzioni/fn_check_commessa_annullabile) — la sorella dell'annullo
>
> Guide:
>
> * [Gestione commesse](/guide/gestione-commesse) — stati della commessa e delle sue righe

---

### 🎯 Scopo Principale

Elenca i motivi che impediscono di chiudere una commessa; se si può chiudere, risponde con un elenco vuoto.

La leggono il guard di transizione, che entrando nella chiusa solleva il primo motivo, e la capability della commessa,
che spegne «Chiudi» e mostra lo stesso motivo.

---

### Il motivo: righe approvate e non ancora emesse

Il motivo è uno solo, `E_COMMESSA_CHIUSURA_CON_RIGHE_PENDENTI`: esiste almeno una riga approvata e non ancora emessa.
Il dettaglio porta quante sono, e i `valori` il codice della commessa e lo stesso conteggio, gli argomenti della frase
del messaggio.

Sono le righe che il motore di emissione raccoglierebbe: chiudere sopra di esse le perde, e la chiusa è irreversibile.
Lavoro approvato che nessuno fatturerà più.

⚠️ La congiunzione è su **due assi distinti**: approvazione ed emissione sono colonne separate, non due valori dello
stesso stato. Una riga approvata e già emessa non blocca; una non approvata nemmeno.

---

### ⭐ È il guard speculare di quello d'ingresso

| Verso | Chi | Regola |
| --- | --- | --- |
| **ingresso** nella pronta per la fatturazione | `script.fn_check_commessa_pronta_fatturazione` | *deve* esserci almeno una riga pronta |
| **uscita** nella chiusa | questa | **non deve** restarne nessuna |

La stessa domanda, letta nei due versi: è ciò che rende sicuro il passaggio diretto dall'esecuzione alla chiusura. Le
due regole non sono una copia l'una dell'altra: l'annullo guarda le righe già emesse, questa quelle approvate e non
ancora emesse.

---

### Elenca, non rifiuta

La funzione non scrive e non solleva errori di dominio: a rifiutare è il guard. Un identificativo nullo o non positivo
è un errore di programmazione e solleva. Una commessa che non esiste non ha righe, e quindi non ha motivi: decide il
chiamante.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — identificativo della commessa nullo o non positivo (sollevato).
* `E_COMMESSA_CHIUSURA_CON_RIGHE_PENDENTI` — non lo solleva: è il codice che porta nel motivo.

---

### Test

* `db/pgtap/vendite/test-guard-uscita-commessa-v1.sql` — la funzione, il guard e la capability sulla chiusura e
  sull'annullo, e il passaggio diretto dall'esecuzione alla chiusura.

---

### Note di migrazione

* 2026-07-24 — nasce, insieme alla sorella dell'annullo.
* 2026-09-09 — il motivo porta i `valori` della frase: prima li componeva il guard.

---

{% include-markdown "signature-core.md" %}
