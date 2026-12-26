## 📘 Documentazione Concettuale – Funzione `script.fn_log_error_only`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [dbops.error_log](/dbzero/dbops/tabelle/error_log) — il registro in cui scrive
> * [config.messaggi_errore](/dbzero/config/tabelle/messaggi_errore) — il catalogo da cui prende l'id del codice
>
> Approfondimento funzioni:
>
> * [script.fn_messaggio_errore_riga](/dbzero/script/funzioni/fn_messaggio_errore_riga) — trova la riga di catalogo del codice
> * [script.fn_messaggio_errore_composto](/dbzero/script/funzioni/fn_messaggio_errore_composto) — ricompone la frase dai valori registrati
> * [script.fn_log_and_raise_error](/dbzero/script/funzioni/fn_log_and_raise_error) — registra e solleva, passando da qui
> * [script.fn_canale_log_stringa](/dbzero/script/funzioni/fn_canale_log_stringa) — la regola unica: se il canale è acceso, e con quale stringa
> * [script.fn_ensure_logconn](/dbzero/script/funzioni/fn_ensure_logconn) — la connessione persistente `logconn`, il secondo tentativo
> * [dbops.fn_get_or_create_session_tx_id](/dbzero/dbops/funzioni/fn_get_or_create_session_tx_id) — il `tx_id` quando il chiamante non lo passa
>
> Guide:
>
> * [Messaggi di Errore e Generazione Log](/guide/Messaggi-di-Errore-e-Generazione-Log) — il modello di errore, il setup del canale
> * [dblink](/postgresql/dblink) — il canale dei registri fuori transazione

---

### 🎯 Scopo Principale

Registra un errore in `dbops.error_log` su una connessione separata, così che la riga sopravviva
all'annullamento della transazione di chi la scrive, e non solleva mai. È il motore di ogni
registrazione d'errore del database e del backend.

---

### ⛔ Non solleva mai

La funzione serve a **riportare** un errore, e non può essere lei a interrompere chi la chiama. Ogni
guasto del canale diventa un `WARNING` nel log del server, e la chiamata ritorna normalmente:

* l'estensione `dblink` non c'è;
* il canale è spento o non configurato (lo dice `script.fn_canale_log_stringa`);
* nessun tentativo di scrittura riesce;
* il codice non è a catalogo, e nemmeno il ripiego `E_MESSAGGIO_NON_DEFINITO`.

In tutti questi casi la riga **non nasce**: il registro non ha un ripiego dentro la transazione.

---

### Che cosa si registra

Una riga di `dbops.error_log` porta l'area, il nome della funzione, l'id della riga di catalogo del
codice, i valori della frase, il contesto e il `tx_id`.

* **Il codice.** Si prende la riga del catalogo nella lingua di sessione (`myapp.user_language`) se
  esiste, altrimenti quella italiana, e se ne registra l'id.
* **Il codice che non è a catalogo** non fa perdere la registrazione: la riga prende l'id di
  `E_MESSAGGIO_NON_DEFINITO`, e il codice originale entra nel contesto sotto la chiave
  `codice_errore_originale`, perché il registro conserva solo l'id. Entra anche **in testa ai valori**: il
  testo di `E_MESSAGGIO_NON_DEFINITO` ha un segnaposto, ed è il codice.
* **I valori, non la frase.** Si registrano i valori dei segnaposto, nell'ordine della frase; un elenco vuoto
  dice che non ce n'erano. La frase si ricompone alla lettura, nella lingua di chi legge e col testo di
  catalogo del momento.
* **Il `tx_id`.** Se il chiamante passa `NULL` — ed è la regola: il `tx_id` di un errore è la
  transazione in cui succede — lo dà `dbops.fn_get_or_create_session_tx_id`. Con il canale spento è
  la sentinella `script.uuid_nil`.

---

### Due tentativi sul canale

1. Si scrive con la stringa di connessione del canale: una connessione nuova a ogni chiamata.
2. Se fallisce, si apre o si ritrova la connessione persistente `logconn` con
   `script.fn_ensure_logconn`, e si riprova lì.

Il primo tentativo è quello di ogni giorno; `logconn` è il ripiego, non la strada principale.

---

### ⚠️ Gira come `postgres`

È `SECURITY DEFINER` con proprietario `postgres`, e il percorso di ricerca è fissato nella
definizione. Non è una scelta: `dblink` rifiuta a chi non è superuser una connessione senza password,
e la stringa del canale è un servizio (`pg_service.conf` e `.pgpass` sul server), non una password in
chiaro. Il setup del canale sta nella guida dei messaggi, §«Setup operativo».

Per lo stesso motivo un `CREATE OR REPLACE` dal ruolo di migrazione fallisce: la funzione si cambia
prendendone in prestito la proprietà nello stesso changeSet.

---

### Chi la chiama

* `script.fn_log_and_raise_error`, per ogni errore che solleva, e per i due avvisi tecnici
  `W_MESSAGGIO_ARITA` e `W_BERSAGLIO_MALFORMATO`, che si registrano e non si sollevano mai;
* le funzioni del database che vogliono lasciare traccia di un fatto senza interrompere niente (i
  codici `W_`);
* il backend, che registra qui i propri errori di servizio.

---

### ⚠️ Che cosa oggi non copre

* **Gli errori del backend arrivano senza valori.** Il gestore degli errori Python passa un elenco vuoto: i
  suoi dati stanno nel contesto.
* **L'esecuzione è concessa a tutti i ruoli** (`PUBLIC`), come per le altre funzioni dello schema;
  qui però la funzione gira come `postgres`, e chiunque possa collegarsi al database può scrivere righe
  nel registro. Se restringerla ai ruoli del progetto è una domanda aperta.

---

### Codici errore

Non ne solleva. Usa per nome il ripiego `E_MESSAGGIO_NON_DEFINITO`, che deve esistere a catalogo.

---

### Test

* `db/pgtap/script/test-canale-log-v1.sql` — test 11: con un canale irraggiungibile non solleva.
  Test 14: con `myapp.log_with_dblink = off` e un canale che funziona non scrive (si salta dove il
  canale non c'è). Test 16: non legge da sé i parametri del canale.
* `db/pgtap/script/test-catalogo-messaggi-errore-completo.sql` — test 1: il ripiego
  `E_MESSAGGIO_NON_DEFINITO` è a catalogo.
* `db/pgtap/dbops/test-security-definer-search-path-v1.sql` — il percorso di ricerca fissato delle
  funzioni `SECURITY DEFINER`.
* `db/pgtap/script/test-registro-errori-conserva-i-valori-v1.sql` — test 19-22: i valori arrivano intatti nel
  registro, l'elenco vuoto, il codice fuori catalogo (si saltano dove il canale non c'è).

---

### Note di migrazione

* 2026-08-03 — la riga di catalogo si cerca nella lingua di sessione con ripiego sull'italiano: prima
  una sessione non italiana non registrava affatto.
* 2026-08-07 — il ripiego si chiama `E_MESSAGGIO_NON_DEFINITO` (prima `MESSAGGIO_NON_DEFINITO`).
* 2026-11-04 — il canale lo dice `script.fn_canale_log_stringa`: prima la funzione ignorava
  l'interruttore `myapp.log_with_dblink`, e con `off` registrava lo stesso.
* 2026-12-26 — registra i valori: prima componeva la frase e la scartava.

---

{% include-markdown "signature-core.md" %}
