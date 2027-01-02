## 📘 Documentazione Concettuale – Funzione `vendite.fn_close_commessa_push_run`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse_push_log](/dbzero/vendite/tabelle/commesse_push_log) — il registro dei giri
>
> Approfondimento funzioni:
>
> * [vendite.fn_start_commessa_push_run](/dbzero/vendite/funzioni/fn_start_commessa_push_run) — apre il giro che questa chiude

---

### 🎯 Scopo Principale

`vendite.fn_close_commessa_push_run` **chiude** il giro aperto in testa alla
corsa: gli scrive sopra l'esito, il risultato per handler e la durata.

---

### I due rifiuti, e perché ci sono

Chiudere è l'operazione in cui si può sbagliare, e sono due gli sbagli possibili.

| Cosa si sta facendo | Risposta |
| --- | --- |
| chiudere con `IN_ESECUZIONE` (o con uno stato vuoto o sconosciuto) | ⛔ **rifiutato**: quello non è un esito. Un giro «chiuso in esecuzione» resterebbe aperto per sempre agli occhi di chiunque lo conti, e assomiglierebbe a una corsa interrotta senza esserlo |
| chiudere una riga che non è aperta — perché non esiste, o perché qualcuno l'ha già chiusa | ⛔ **rifiutato**: chi chiama ha perso il filo della propria corsa. Sovrascrivere un esito già registrato farebbe perdere la storia di **due** corse, non di una |

⚠️ Entrambi i rifiuti sono di classe **tecnica**: quei valori non li produce
nessuna persona in un modulo, li produce un programma che sbaglia. Chi legge il
messaggio è chi ha scritto la chiamata, e infatti il messaggio nomina il
parametro.

---

### Regole principali

* `stato` viene normalizzato in maiuscolo e deve essere uno fra `COMPLETATO`,
  `PARZIALE`, `ERRORE`.
* ⭐ **Chi chiude senza ripetere `source_types` o `risultato` non cancella quello
  che l'apertura aveva dichiarato**: si sovrascrive solo ciò che si passa.
* `durata_ms` è facoltativa ma non può essere negativa. È la misura del
  chiamante: il database non la ricalcola, perché il tempo che conta include
  anche ciò che è successo fuori dal database.
* La chiusura è atomica: due chiusure in corsa non possono vincere entrambe, e la
  seconda riceve il rifiuto di riga non aperta.

---

### ⭐ L'elenco degli esiti sta in una sede sola

Lo usa il controllo e lo compone il messaggio d'errore. Il vincolo della tabella
ammette uno stato in più, `IN_ESECUZIONE`, che non è un esito: se i due elenchi
si allontanassero, nessuno dei due se ne accorgerebbe.

Il collegamento lo tiene un test, che rilegge il vincolo dalla tabella: il giorno
in cui qualcuno aggiunge un quinto stato, a dirlo è il test e non la prima
scrittura andata storta.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — manca il giro, o la durata è negativa.
* `E_COMMESSA_PUSH_RUN_STATO_NON_FINALE` — lo stato non è un esito.
* `E_COMMESSA_PUSH_RUN_NON_APERTO` — il giro non esiste o è già chiuso.

---

### Test

* `db/pgtap/vendite/test-commesse-push-log-function-v1.sql` — apertura, chiusura, i due rifiuti, l'accordo
  col vincolo della tabella.

---

{% include-markdown "signature-core.md" %}
