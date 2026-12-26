## 📘 Documentazione Concettuale – Funzione `script.fn_check_commessa_pronta_fatturazione`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse](/dbzero/vendite/tabelle/commesse) — la testata, con l'emittente fiscale
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — le righe che il motore di emissione raccoglierebbe
>
> Approfondimento viste:
>
> * [vendite.vw_commesse_attivita_emittibilita](/dbzero/vendite/views/vw_commesse_attivita_emittibilita) — la classe di emittibilità di ogni riga, che il motore legge
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_commesse_guard_transizione](/dbzero/vendite/funzioni/trgfn_commesse_guard_transizione) — il guard che, entrando nella pronta per la fatturazione, solleva il primo motivo
> * [script.fn_available_actions_commessa](/dbzero/script/funzioni/fn_available_actions_commessa) — la capability che spegne l'azione e mostra i motivi
> * [vendite.fn_list_emittibili_lane](/dbzero/vendite/funzioni/fn_list_emittibili_lane) — il motore che raccoglie le righe da emettere
> * [script.fn_check_commessa_chiudibile](/dbzero/script/funzioni/fn_check_commessa_chiudibile) — il guard d'uscita speculare
>
> Guide:
>
> * [Gestione commesse](/guide/gestione-commesse) — stati della commessa e fatturazione delle righe

---

### 🎯 Scopo Principale

Elenca i motivi che impediscono a una commessa di dichiararsi pronta per la fatturazione; se può, risponde con un
elenco vuoto.

La leggono il guard di transizione, che entrando nello stato solleva il primo motivo, e la capability della commessa,
che spegne l'azione e mostra gli stessi motivi. I due motivi non si escludono: possono comparire entrambi.

---

### I motivi, in ordine

| Ordine | Motivo | Codice |
| --- | --- | --- |
| 1 | Nessuna riga approvata, non ancora emessa e col tipo di documento fiscale | `E_COMMESSA_NESSUNA_RIGA_APPROVATA` |
| 2 | La testata non ha l'emittente fiscale | `E_COMMESSA_EMITTENTE_MANCANTE` |

Tutti e due portano nei `valori` il codice della commessa, l'argomento della frase del messaggio.

---

### ⭐ Pronta vuol dire che il motore la raccoglierebbe

Dichiarare pronta una commessa che il motore di emissione non raccoglierebbe significa promettere un lavoro che non
partirà: la commessa resterebbe in attesa di un motore che non la vede, senza errori e senza spiegazioni.

Per questo il primo motivo conta le righe con le condizioni di riga del motore: approvata, non ancora emessa, col tipo
di documento fiscale. Il tipo di documento è già garantito da un vincolo della tabella su ogni riga approvata e non
emessa, quindi la terza condizione non cambia il conteggio: dice per esteso che cosa serve al motore.

Il motore legge le righe dalla vista dell'emittibilità, che guarda anche lo stato della commessa e i lotti che
trattengono le righe: questa check non li guarda, e conta anche le righe che in quel momento un lotto trattiene.

⚠️ Va riletta ogni volta che cambiano le condizioni di riga del motore: se le due si separano, la commessa può
diventare «pronta» per qualcosa che non accadrà.

---

### L'emittente della testata

Il secondo motivo guarda l'emittente fiscale della commessa: fa parte della chiave con cui il motore raggruppa le righe,
e senza di esso il raggruppamento non diventa nessuna fattura. Scatta solo se la commessa esiste.

Oggi l'emittente della commessa è obbligatorio sulla tabella, quindi il motivo non scatta: resta scritto come rete
della regola.

---

### Elenca, non rifiuta

La funzione non scrive e non solleva errori di dominio: a rifiutare è il guard. Un identificativo nullo o non positivo
è un errore di programmazione e solleva.

⚠️ Su una commessa che non esiste compare il solo primo motivo, perché il conteggio è zero: distinguere «commessa
vuota» da «commessa inesistente» è compito del chiamante.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — identificativo della commessa nullo o non positivo (sollevato).
* `E_COMMESSA_NESSUNA_RIGA_APPROVATA`, `E_COMMESSA_EMITTENTE_MANCANTE` — non li solleva: sono i codici che porta nei
  motivi.

---

### Test

* `db/pgtap/vendite/test-commessa-pronta-fatturazione-v1.sql` — l'azione accesa con righe pronte, spenta col motivo
  senza, e guard e capability che danno lo stesso verdetto.
* `db/pgtap/vendite/test-guard-uscita-commessa-v1.sql` — le capability della commessa con i motivi.
* `db/pgtap/vendite/test-vw-commesse-attivita-emittibilita-v1.sql` — la classe di emittibilità delle righe.

---

### Note di migrazione

* 2026-08-04 — nasce, terza sorella delle check della commessa dopo chiusura e annullo.
* 2026-08-26 — l'emittente della commessa diventa obbligatorio sulla tabella: il secondo motivo resta scritto ma non
  scatta più.
* 2026-09-09 — i motivi portano i `valori` della frase: prima li componeva il guard.

---

{% include-markdown "signature-core.md" %}
