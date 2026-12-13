## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_verifica_soggetto`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — la riga che porta il segno `da_verificare`
> * [storico.soggetti](/dbzero/storico/tabelle/soggetti) — chi ha verificato il soggetto, e quando
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_check_verifica_soggetto](/dbzero/anagrafiche/funzioni/fn_check_verifica_soggetto) — i motivi per cui chi agisce non può verificare
> * [script.fn_guard_livello](/dbzero/script/funzioni/fn_guard_livello) — il livello `TUTTO` sul cliente
> * [anagrafiche.trgfn_soggetti_guard_da_verificare](/dbzero/anagrafiche/funzioni/trgfn_soggetti_guard_da_verificare) — il guard che lascia scrivere il segno solo ai verbi
> * [script.fn_check_fattura_emettibile](/dbzero/script/funzioni/fn_check_fattura_emettibile) — la fattura che la verifica sblocca
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — «Il soggetto da verificare»

---

### 🎯 Scopo Principale

`anagrafiche.fn_verifica_soggetto` è il verbo con cui un operatore verifica un soggetto nato da un'iscrizione e ne
spegne il segno `da_verificare`: da lì il soggetto riceve fatture e ricevute. Risponde se il soggetto era da
verificare.

---

### Chi può verificare

Servono due cose, giudicate in quest'ordine dopo aver preso la riga del soggetto:

1. il livello `TUTTO` sul cliente (`script.fn_guard_livello`), altrimenti `E_PERMESSO_NEGATO`;
2. nessun motivo da `anagrafiche.fn_check_verifica_soggetto`: la sua azienda ha un billing account del soggetto.
   Altrimenti il verbo solleva il primo motivo, `E_SOGGETTO_VERIFICA_FUORI_AZIENDA`.

Il gestionale legge la stessa check per proporre o nascondere il gesto: chi vede il pulsante è chi il verbo lascia
passare, livello a parte.

---

### Verificare due volte non cambia niente

Su un soggetto già verificato il verbo non scrive e risponde falso; i controlli di chi agisce valgono comunque.
Il ritorno vero dice che il segno è stato spento ora.

La riga del soggetto si prende in scrittura (`FOR UPDATE`) prima dei controlli: due verifiche dello stesso
soggetto si mettono in fila, e la seconda trova il segno già spento.

---

### Perché `SECURITY DEFINER`

Il segno lo scrive solo il proprietario della tabella: il guard `anagrafiche.trgfn_soggetti_guard_da_verificare`
rifiuta ogni altra strada. Il verbo gira da proprietario, col `search_path` fissato, e prima di scrivere fa i
controlli di chi agisce, letto con `script.fn_utente_di_sessione`.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — il soggetto non è passato.
* `E_SOGGETTO_NOT_FOUND` — il soggetto non esiste.
* `E_PERMESSO_NEGATO` — chi agisce non ha il livello `TUTTO` sul cliente.
* `E_SOGGETTO_VERIFICA_FUORI_AZIENDA` — nessun billing account del soggetto è dell'azienda di chi agisce.

---

### Test

* `db/pgtap/anagrafiche/test-soggetto-da-verificare-v1.sql` (11-18) — senza livello rifiutato; l'operatore
  dell'altra azienda rifiutato col motivo; l'operatore dell'azienda verifica, e il segno si spegne; di nuovo
  risponde falso; dopo la verifica fattura e ricevuta passano; soggetto `NULL` e inesistente.
* `db/pgtap/vendite/test-vw-dash-competenza-gruppi-soggetto-da-verificare-v1.sql` — dopo la verifica la riga del
  cruscotto non è più bloccata.

---

### Note di migrazione

* 2026-12-04 — nasce col segno `da_verificare` e coi freni della fattura e della ricevuta.

---

{% include-markdown "it/dbzero/anagrafiche/_soggetto-da-verificare.md" %}

---

{% include-markdown "signature-core.md" %}
