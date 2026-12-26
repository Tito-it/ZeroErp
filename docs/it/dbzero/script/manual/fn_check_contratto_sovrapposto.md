## 📘 Documentazione Concettuale – Funzione `script.fn_check_contratto_sovrapposto`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — il vincolo di esclusione `ex_contratti_no_overlap`, che la regola anticipa
>
> Approfondimento funzioni:
>
> * [vendite.fn_contratto_sovrapposto](/dbzero/vendite/funzioni/fn_contratto_sovrapposto) — il predicato, che questa funzione chiama
> * [vendite.trgfn_contratti_guard_transizione_stato](/dbzero/vendite/funzioni/trgfn_contratti_guard_transizione_stato) — il guard che, entrando nello stato di attivazione, solleva il motivo
> * [script.fn_available_actions_contratto](/dbzero/script/funzioni/fn_available_actions_contratto) — la capability che spegne «Attiva» e dice perché
> * [script.fn_check_listino_congelabile](/dbzero/script/funzioni/fn_check_listino_congelabile) — il gemello per forma, coi valori come parametri
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — ciclo di vita del contratto e sovrapposizione dei periodi

---

### 🎯 Scopo Principale

Dice se il periodo di un contratto si sovrappone a un contratto vincolante dello stesso cliente, punto di fornitura,
utility e ambito; se il periodo è libero, risponde con un elenco vuoto.

È la regola all'attivazione. La legge il guard di transizione, che entrando nello stato di attivazione solleva il
motivo, e la legge la capability del contratto, che spegne «Attiva» e dice perché, invece di far scoprire il vincolo
alla conferma.

---

### Perché esiste

La regola c'era, ma solo nel vincolo di esclusione della tabella, che risponde con un errore generico alla scrittura, e
in una copia nel backend, alla conferma. Né il pulsante né il guard di transizione la conoscevano: su una seconda bozza
sovrapposta «Attiva» era acceso, si apriva la stampa e solo alla conferma arrivava il rifiuto.

---

### Che cosa vuol dire «vincolante»

Un contratto è vincolante quando **non è in bozza e non è annullato**: attivo, e anche **cessato**. È lo stesso
criterio del vincolo di esclusione. Quindi:

* una bozza non blocca nessuno: due bozze sovrapposte sono ammesse, e servono a preparare una successione;
* un contratto cessato blocca ancora il periodo che ha coperto.

---

### Il motivo

| Campo | Valore |
| --- | --- |
| `codice` | `E_CONTRATTO_OVERLAP_ESISTENTE`, lo stesso del passaggio dall'offerta al contratto |
| `reason` | `CONTRATTO_SOVRAPPOSTO` |
| `reason_key` | `vendite.contratti.azione_reason.contratto_sovrapposto` |
| `dettaglio` | l'identificativo e il numero del contratto in conflitto |
| `valori` | il numero del contratto in conflitto, l'argomento della frase del messaggio e del testo del pulsante |

---

### ⭐ Riceve i valori, non l'id

La funzione riceve le chiavi del vincolo (billing account, istanza utility, utility, ambito) e il periodo, non l'id del
contratto. Il guard che la chiama gira **prima** della scrittura: riletta dal database, la riga avrebbe ancora le date
di prima, e chi attiva spostando le date nella stessa scrittura verrebbe giudicato sul periodo vecchio. Il guard passa
i valori nuovi, il pulsante quelli salvati.

La fine del periodo vuota è un contratto senza scadenza: è un valore, non «nessun controllo».

Non serve escludere il contratto stesso: la funzione si chiama per un contratto che va verso l'attivazione, e ci si
arriva solo dalla bozza, che non è vincolante.

---

### ⚠️ Vede solo i contratti del perimetro di chi attiva

La funzione legge i contratti con i permessi di chi attiva. Un contratto vincolante che l'operatore non vede non dà
motivo: il pulsante resta acceso e alla conferma risponde il vincolo di esclusione. È voluto: il motivo nominerebbe un
contratto fuori dal perimetro dell'operatore.

---

### Codici errore

Non solleva. `E_CONTRATTO_OVERLAP_ESISTENTE` è il codice che porta nel motivo.

---

### Test

* `db/pgtap/vendite/test-contratto-attiva-spento-se-sovrapposto-v1.sql` — «Attiva» spento col motivo e guard che
  rifiuta col codice registrato, sopra un attivo, un cessato e un contratto senza scadenza; acceso e ammesso su periodo,
  ambito o istanza diversi e sopra una sola bozza.

---

### Note di migrazione

* 2026-10-20 — nasce su richiesta del backend, per portare la regola del vincolo di esclusione al pulsante e al guard
  di transizione; con la stessa decisione, un contratto fuori perimetro non dà motivo.

---

{% include-markdown "signature-core.md" %}
