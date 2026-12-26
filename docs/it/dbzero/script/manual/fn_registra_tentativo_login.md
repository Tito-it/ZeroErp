## 📘 Documentazione Concettuale – Funzione `script.fn_registra_tentativo_login`

> **Ultimo aggiornamento**: 25 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.credenziali](/dbzero/config/tabelle/credenziali) — i fallimenti di fila della credenziale
> * [config.credenziali_provenienze](/dbzero/config/tabelle/credenziali_provenienze) — il freno della coppia credenziale e macchina
> * [config.nomi_tentati](/dbzero/config/tabelle/nomi_tentati) — lo stesso conto per un nome che non esiste
> * [config.credenziali_provenienze_note](/dbzero/config/tabelle/credenziali_provenienze_note) — da dove la credenziale è già entrata
>
> Approfondimento funzioni:
>
> * [script.fn_check_blocco_login](/dbzero/script/funzioni/fn_check_blocco_login) — la gemella, prima della password
> * [script.fn_azzera_tentativi_credenziale](/dbzero/script/funzioni/fn_azzera_tentativi_credenziale) — l'azzeramento dopo un accesso riuscito
> * [script.fn_login_freno_passo](/dbzero/script/funzioni/fn_login_freno_passo) — il passo del freno sulla coppia
> * [script.fn_login_attesa_secondi](/dbzero/script/funzioni/fn_login_attesa_secondi) — l'attesa del prossimo tentativo
> * [dbops.fn_cleanup_at_regola](/dbzero/dbops/funzioni/fn_cleanup_at_regola) — la scadenza delle righe
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — il login e la credenziale

---

### 🎯 Scopo Principale

Registra com'è andato un tentativo di accesso, dopo la verifica della password: azzera dopo un successo, conta e frena dopo un errore.

Riceve la credenziale (se il nome la trova), l'impronta del nome tentato, la provenienza (l'indirizzo IP di chi chiama)
e l'esito. Il nome in chiaro non arriva mai: solo la sua impronta, calcolata dal backend.

---

### ⭐ Anche un nome che non esiste conta

Se il nome non trova una credenziale, la credenziale arriva vuota e si conta sul nome tentato, con la stessa regola e la
stessa risposta: chi prova non capisce se il nome esiste. Ogni credenziale conta, anche una che non ha nessuna porta
attiva: la password c'è.

---

### Accesso riuscito: si azzera sulla sola macchina

Azzera i fallimenti di fila della credenziale e toglie il freno sulla **sola macchina** da cui si è entrati, con
`fn_azzera_tentativi_credenziale`. Il freno sulle altre macchine resta. Un accesso riuscito senza credenziale è un errore
di chi chiama.

Ricorda anche la macchina, in `config.credenziali_provenienze_note`: da lì, per 30 giorni dall'ultimo accesso, il login
non applica l'attesa crescente.

---

### Password sbagliata: due conti nello stesso giro

1. la **chiave** (la credenziale, o il nome tentato): un fallimento di fila in più, e l'orario. Serve all'attesa
   crescente, che guarda gli errori da qualunque macchina;
2. la **coppia chiave e macchina**: un tentativo in più col passo di `fn_login_freno_passo`; alla soglia la macchina è
   frenata per la durata stabilita dai parametri del login. Se il freno era già scaduto, la coppia riparte da uno.

---

### La scadenza si sposta a ogni fallimento

Le righe dei tentativi che scadono (le coppie credenziale e macchina, i nomi tentati e le coppie nome e macchina)
scadono contando dall'ultimo fallimento. A ogni fallimento la funzione riscrive la scadenza della riga che tocca:
l'istante della chiamata più il termine della regola della tabella, letta da `dbops.fn_cleanup_at_regola`, la stessa del
trigger alla nascita e del giro di pulizia. Se per la tabella non c'è una regola che si applica, la riga non scade.

---

### Che cosa risponde

| Campo | Significato |
| --- | --- |
| `bloccato` | la macchina è appena stata frenata |
| `minuti_rimanenti` | la durata del freno, se `bloccato` |
| `tentativi` | gli errori di fila **da questa macchina** |
| `attesa_secondi` | quanto dovrà aspettare il prossimo tentativo da questa macchina: zero se è nota |

---

### Codici errore

* `E_CREDENZIALE_NON_TROVATA` — la credenziale è data ma non esiste.
* `E_AUTH_CHIAMATA_NON_VALIDA` — provenienza, esito o impronta mancanti, impronta che non è di 32 byte, credenziale non
  positiva, accesso riuscito senza credenziale.

---

### Test

* `test-credenziale-login-v1.sql` — freno, attesa crescente, azzeramento.
* `test-login-provenienza-nota-v1.sql` — l'accesso riuscito si ricorda.
* `test-credenziale-login-tempo-v1.sql` — freno scaduto e scadenza ricalcolata.
* `test-login-nome-inesistente-v1.sql` — il nome che non esiste conta allo stesso modo.
* `test-cleanup-at-regola-unica-v1.sql` — la scadenza viene dalla regola unica.

---

### Note di migrazione

* 2026-09-25 — lo stato passa alla credenziale, arrivano la provenienza e l'attesa: prima, senza una veste `OPERATORE`,
  il tentativo non contava.
* 2026-09-25 — conta anche un nome che non esiste, per impronta.
* 2026-11-08 — il termine della scadenza viene da `dbops.fn_cleanup_at_regola`; prima lo leggeva da una funzione ritirata,
  senza guardare le esclusioni.
* 2026-12-25 — un accesso riuscito ricorda la macchina, e la riga di `config.credenziali` nasce anche allora.

---

{% include-markdown "signature-core.md" %}
