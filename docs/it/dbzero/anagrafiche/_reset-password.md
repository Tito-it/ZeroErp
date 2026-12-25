### 🧩 Il reset della password

> **Ultimo aggiornamento**: 14 dicembre 2026

Chi ha dimenticato la password se ne sceglie una nuova da solo, con un link che riceve per email. Il flusso è uno
per tutte le vesti, perché la password è della credenziale e non della porta. Nel database sono tre verbi, uno
per passo:

| Passo | Verbo | Che cosa fa |
| --- | --- | --- |
| La richiesta | `anagrafiche.fn_emetti_reset_password` | registra il link di una credenziale accesa |
| La pagina del link | `anagrafiche.fn_reset_del_token` | dice di quale credenziale è il link, senza consumarlo |
| La password nuova | `anagrafiche.fn_conferma_reset_password` | consuma il link e scrive la password |

I tre verbi sono **anonimi**: chi chiede il reset non è entrato, e il permesso è il link. Il token è un token
monouso di `config.token_monouso`, di tipo `RESET_PASSWORD` e senza veste; il database riceve solo il suo hash,
mai il token in chiaro, e non lo restituisce: il link va solo all'email della credenziale.

#### ⭐ La stessa risposta per tutti

La richiesta non dice se l'email esiste. Per una credenziale **accesa** il verbo registra il link e risponde sì;
per una credenziale spenta, o che non c'è, non scrive niente e risponde no, e chi chiama dà alla persona la
stessa risposta di sempre. Una credenziale spenta non si resetta: non entrerebbe da nessuna porta.

Un link nuovo **spegne i link di reset ancora pendenti** della stessa credenziale: vale l'ultimo. Spegne i token
dei tipi che `config.tipi_token_monouso` dice spenti dal reset (`spento_dal_reset`), e fra quelli del seed lo è solo
il reset. Non tocca gli inviti delle sue vesti, né il token di un tipo che non lo dice, e un invito nuovo non tocca
il reset. Il lucchetto sulla credenziale viene prima dei
token: due richieste insieme lasciano un link solo.

#### Il link si legge prima di consumarlo

La pagina del link chiede di quale credenziale è (`anagrafiche.fn_reset_del_token`) **senza consumarlo**: così
la password nuova si giudica prima di confermare, e una password troppo debole non brucia il link, che la
persona può riprovare subito.

Un link che non vale (scaduto, usato, inesistente, di un altro tipo) e il link di una credenziale **spenta dopo
la richiesta** hanno una risposta sola, `E_TOKEN`, sia alla lettura sia alla conferma. Se la credenziale torna
accesa prima della scadenza, il link vale ancora.

#### La conferma fa tutto o niente

`anagrafiche.fn_conferma_reset_password` riceve la password **già cifrata** e, in una transazione sola:

* consuma il link;
* scrive la password della credenziale;
* spegne l'obbligo di cambiarla (`script.fn_imposta_deve_cambiare_password`);
* azzera i tentativi falliti e i freni di tutte le provenienze (`script.fn_azzera_tentativi_credenziale`); le
  provenienze da cui la credenziale è già entrata (`config.credenziali_provenienze_note`) restano note.

Il **blocco messo dall'amministratore resta**: il reset sblocca chi ha sbagliato la password, non chi è stato
fermato. Se la conferma viene rifiutata, si annulla anche il consumo. Prende il lucchetto sulla credenziale prima
del link, e sotto il lucchetto rilegge il link: uno spento nel frattempo risponde `E_TOKEN`.

Restano al backend, nella stessa transazione, la chiusura delle sessioni aperte e la mail di conferma: il verbo
gli rende la credenziale. Dal backend vengono anche la scelta della porta da cui parte il link e il giudizio
sulla password.
