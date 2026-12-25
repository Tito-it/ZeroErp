## 📘 Documentazione Concettuale – Funzione `script.fn_ruolo_applicativo_di_sessione`

> **Ultimo aggiornamento**: 24 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_utente_di_sessione](/dbzero/script/funzioni/fn_utente_di_sessione) · [script.fn_identita_di_sessione](/dbzero/script/funzioni/fn_identita_di_sessione) — le sedi sorelle: l'utente e l'identità
> * [script.fn_sessione_di_altra_veste](/dbzero/script/funzioni/fn_sessione_di_altra_veste) — la domanda «la sessione è di un'altra veste?»
> * [script.fn_operatore_nel_contesto](/dbzero/script/funzioni/fn_operatore_nel_contesto) — la premessa delle catene dei permessi
> * [script.fn_veste_della_sessione](/dbzero/script/funzioni/fn_veste_della_sessione) — un'altra domanda: la veste è della credenziale ed è utilizzabile oggi? La fa il backend **prima** di scrivere la sessione
> * [ui.fn_veste_corrente](/dbzero/ui/funzioni/fn_veste_corrente) — la stessa veste, per le schermate
> * [script.fn_log_and_raise_error](/dbzero/script/funzioni/fn_log_and_raise_error) — il rifiuto, a nome di chi legge
>
> Guide:
>
> * [Contratto GUC `app.*`](/guide/contratto-guc-app) — chi scrive e chi legge i valori di sessione
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) — le vesti

---

### 🎯 Scopo Principale

Dà la veste con cui la sessione sta lavorando: operatore, cliente, fornitore del portale. È il valore
che il backend scrive nella sessione (`app.ruolo_applicativo`) a ogni chiamata autenticata. Ogni
funzione e ogni policy RLS che ha bisogno di sapere **in che veste** si sta agendo lo legge da qui,
invece di leggere il valore da sé.

---

### Che cosa risponde

* **La veste**, come valore dell'elenco delle vesti (`config.ruolo_applicativo`), se la sessione ne
  porta una.
* **Niente** (`NULL`) se la sessione non ha una veste: un comando, un job, una corsa senza
  autenticazione. Che cosa voglia dire lo decide chi legge, e non è lo stesso per tutti: per i
  permessi è una chiamata fuori da una richiesta, per il cancello di una policy è una sessione che
  non è della veste attesa.
* **Un errore** se la sessione porta un valore che non è nell'elenco delle vesti: un refuso, le
  minuscole, uno spazio in coda. Nessuna interfaccia lo scrive così: è rotto chi ha aperto la
  sessione, e l'operatore non ha niente da correggere.

---

### Perché un valore rotto è un errore

Prima ogni lettore confrontava il testo per conto suo, e a un valore rotto ciascuno dava la sua
risposta: la policy chiudeva in silenzio, il controllo del super admin rispondeva no, le catene dei
permessi davano un errore grezzo di conversione, le liste lo leggevano come «tutte le vesti». Quattro
risposte per lo stesso difetto, e nessuna diceva che il difetto c'era. Ora è una: la chiamata si
ferma, e il messaggio nomina chi stava leggendo.

Il confronto fra valori dell'elenco protegge anche dall'altro lato: una policy che scrive male il
nome della veste a cui si apre è rifiutata quando nasce, invece di restare chiusa per sempre senza
che nessuno se ne accorga.

---

### Il rifiuto nomina chi leggeva

Chi la chiama passa il proprio nome: la funzione, oppure la policy con la sua tabella
(`schema.tabella.policy`). Il messaggio e il log dicono chi ha trovato il valore sbagliato, e il
contesto del log riporta il valore com'era scritto.

---

### Nelle policy, una volta per istruzione

Una policy la chiama dentro una sottoquery non correlata, `(SELECT … = 'OPERATORE')`: il database la
valuta una volta per istruzione, non per ogni riga della tabella. Costa meno di un millesimo di
millisecondo (misurato), e in quella forma il pianificatore la tratta come un valore già noto. La
forma è nel [contratto delle GUC](/guide/contratto-guc-app).

---

### Che cosa non fa

* Non dice se la veste è **valida oggi** (accesa, nelle sue date, della credenziale giusta): quello
  lo controlla il backend prima di scriverla, con
  [fn_veste_della_sessione](/dbzero/script/funzioni/fn_veste_della_sessione).
* Non decide che cosa significa l'assenza della veste: restituisce `NULL` e lascia la scelta a chi
  legge.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — la sessione porta un valore che non è una veste.

---

### Test

`db/pgtap/script/test-sedi-veste-e-identita-di-sessione-v1.sql`: la forma, le risposte (sessione
senza veste, ogni veste dell'elenco), i valori rifiutati, il nome di chi legge nel messaggio, il
cancello di una policy costruita (chi vede, chi no, il valore rotto, la veste scritta male nella
policy) e il presidio del catalogo: nessuna funzione, vista o policy legge il valore da sé, salvo un
elenco chiuso di eccezioni, ciascuna col suo motivo.
`db/pgtap/script/test-scope-ef-perimetro-una-volta-per-istruzione-v1.sql`: in ogni policy la
lettura sta in una sottoquery.

---

### Note di migrazione

* 2026-12-24 — nasce dalle letture dirette di `app.ruolo_applicativo` nelle policy RLS, nel
  generatore delle policy dello storico e in sette funzioni di `script`, `dbops` e `ui`, che passano
  qui nello stesso giro (`20261224-22 … -42`).

---

{% include-markdown "signature-core.md" %}
