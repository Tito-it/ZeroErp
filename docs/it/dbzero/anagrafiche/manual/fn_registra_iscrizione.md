## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_registra_iscrizione`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.iscrizioni](/dbzero/anagrafiche/tabelle/iscrizioni) — la domanda che scrive
> * [config.token_monouso](/dbzero/config/tabelle/token_monouso) — il token della conferma
> * [config.iscrizioni_provenienze](/dbzero/config/tabelle/iscrizioni_provenienze) — il freno per provenienza
>
> Approfondimento funzioni:
>
> * [script.fn_porta_dell_indirizzo](/dbzero/script/funzioni/fn_porta_dell_indirizzo) — l'azienda dalla porta
> * [anagrafiche.fn_utility_aperte_iscrizione](/dbzero/anagrafiche/funzioni/fn_utility_aperte_iscrizione) — le utility fra cui si sceglie
> * [anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo](/dbzero/anagrafiche/funzioni/fn_nature_dettaglio_ammesse_per_ruolo) — la natura che il ruolo cliente ammette: la matrice e il privato
> * [anagrafiche.fn_crea_soggetto_da_iscrizione](/dbzero/anagrafiche/funzioni/fn_crea_soggetto_da_iscrizione) — la prova della nascita
> * [script.fn_login_freno_passo](/dbzero/script/funzioni/fn_login_freno_passo) — il passo del freno
> * [script.fn_iscrizione_parametri](/dbzero/script/funzioni/fn_iscrizione_parametri) — i parametri del freno e del token
>
> Guide:
>
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) — l'iscrizione da sé del cliente, e il freno
> * [Automazione DB](/guide/automazione-db) — il registro di freno che scade quando smette di contare

---

### 🎯 Scopo Principale

`anagrafiche.fn_registra_iscrizione` è il verbo anonimo della domanda d'iscrizione: scrive la domanda arrivata da
una porta, col token della conferma, e rende la domanda e la scadenza del token.

---

### Anonima davvero

Il verbo si chiama senza utente in sessione: un utente in sessione vuol dire un backend che ha sbagliato strada, e
risponde `E_SCRIPT_CHIAMATA_NON_VALIDA`. Lo stesso per email, natura, hash del token o provenienza mancanti: è il
backend a essere rotto, non chi compila.

---

### Il freno conta, e scade, nello stesso verbo

Il passo del freno si scrive in fondo, dopo la domanda: una domanda che si ferma prima non conta. La riga della
provenienza riparte da zero quando la finestra è passata dall'ultima domanda, e il verbo le dà la scadenza più
lontana fra quella della pulizia, la fine della finestra e la fine del blocco, anche alla riga appena nata, a cui la
pulizia avrebbe dato soltanto la sua.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — un utente in sessione, o un argomento obbligatorio mancante.
* `E_ISCRIZIONE_FRENATA` — la provenienza è frenata; il messaggio dice fra quanti minuti si riprova.
* `E_PORTA_NON_TROVATA` — l'indirizzo non è una porta accesa.
* `E_ISCRIZIONE_CHIUSA`, `E_ISCRIZIONE_UTILITY_NON_APERTA`, `E_ISCRIZIONE_UTILITY_DA_SCEGLIERE` — l'utility.
* I codici dello stato dichiarato, di `script.fn_stato_id_dichiarato`.
* `E_RUOLO_NATURA_NON_AMMESSA` — la natura dichiarata, sul campo `tipo_soggetto_dettaglio_id`; nella frase il ruolo e
  la natura di dettaglio, come nel guard del ruolo.
* I codici della creazione del soggetto e dei suoi indirizzi, col loro campo, dalla prova della nascita.

---

### Test

* `db/pgtap/anagrafiche/test-iscrizione-v1.sql` (4-12, 35-44, 50-52) — i rifiuti della chiamata, della porta e
  dell'utility; la prova della nascita senza indirizzi; la domanda in attesa col token e senza soggetto; la stessa
  domanda che sostituisce la prima; il freno, la sua finestra e la scadenza della sua riga; un'email di 254
  caratteri; domanda e conferma nella stessa transazione; un controllo differito di chi chiama che resta suo; la
  natura dichiarata giudicata anche quando il soggetto c'è già.
* `db/pgtap/anagrafiche/test-iscrizione-percorsi-v1.sql` (1-3, 10) — il codice fiscale incoerente col cognome
  dalla prova della nascita, e la domanda che non resta; il privato estero; la società coi dati societari e il
  referente.
* `db/pgtap/anagrafiche/test-iscrizione-conferme-insieme-v1.sql` (1) — due domande dello stesso codice fiscale da
  due email nascono tutte e due.
* `db/pgtap/anagrafiche/test-nature-ammesse-per-ruolo-v1.sql` (9) — il verbo chiede la natura al building block,
  come il guard del ruolo, e non la rilegge da sé.
* `db/pgtap/dbops/test-character-n-v1.sql` — il verbo è nel registro dichiarato delle funzioni con un argomento
  `character`: lo stato ISO2, un codice a lunghezza esatta.

---

### Note di migrazione

* 2026-12-20 — la natura dichiarata si giudica con `anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo`, la
  funzione del guard del ruolo (`20261219-71`): oggi il cliente ammette il privato, e l'esito non cambia.
* 2026-12-09 — la natura dichiarata si giudica per il ruolo cliente; la prova della nascita fa scattare i soli
  vincoli delle tabelle che scrive.
* 2026-12-07 — nasce.

---

{% include-markdown "it/dbzero/anagrafiche/_iscrizione.md" %}

---

{% include-markdown "signature-core.md" %}
