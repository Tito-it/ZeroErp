## 📘 Documentazione Concettuale – Trigger function `script.trgfn_guard_emittente_scope`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [dbops.emittente_modi](/dbzero/dbops/tabelle/emittente_modi) — il registro dei modi con cui si monta il guard
>
> Approfondimento funzioni:
>
> * [script.fn_resolve_emittente_fiscale_id](/dbzero/script/funzioni/fn_resolve_emittente_fiscale_id) — trova l'azienda della riga, fuori dalla row security
> * [script.fn_check_user_emittente_scope](/dbzero/script/funzioni/fn_check_user_emittente_scope) — la domanda «l'utente può scrivere per quest'azienda?»
> * [script.fn_utente_di_sessione](/dbzero/script/funzioni/fn_utente_di_sessione) — l'utente della sessione
> * [script.trgfn_guard_riferimento_stesso_emittente](/dbzero/script/funzioni/trgfn_guard_riferimento_stesso_emittente) — il guard gemello: il riferimento è dell'azienda della riga
>
> Guide:
>
> * [Architettura permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — §7, il perimetro dell'emittente
> * [Processi pgAgent funzionali](/guide/processi-pgagent-funzionali) — chi scrive senza un utente in sessione

---

### 🎯 Scopo Principale

Guard di scrittura del perimetro emittente: una riga entra o cambia solo se l'utente in sessione può lavorare per
l'azienda a cui la riga appartiene. È un building block, montato prima dell'inserimento e della modifica di ogni
tabella che ha un padrone fra le aziende.

Il montaggio dice due cose: il **modo** con cui si risale all'azienda (una riga del registro
`dbops.emittente_modi`: la colonna è già l'azienda, o è un soggetto_ruolo, una fattura, un listino, un magazzino, un
asset…) e la **colonna** della riga da cui partire.

---

### ⭐ La policy nasconde, il guard rifiuta e spiega

Le stesse tabelle hanno una policy di row security sul perimetro. Il guard non è un suo doppione: un controllo della
policy in scrittura direbbe solo «la riga viola la policy», vero e inservibile. Il guard rifiuta con
`E_SCOPE_EMITTENTE`, che dice quale utente, quale azienda e quale tabella.

---

### Come decide

0. Verifica il proprio montaggio: prima della riga, in inserimento o modifica, con due argomenti (modo, colonna) e
   una colonna che la tabella ha. Altrimenti si ferma con `E_TRIGGER_ARGOMENTI_INVALIDI`, come il gemello
   `trgfn_guard_riferimento_stesso_emittente`: con un nome di colonna sbagliato il valore letto sarebbe sempre vuoto,
   e ogni riga passerebbe dal punto 2 senza controllo. Il modo lo verifica il risolutore.
1. Legge l'utente di sessione. Senza utente vale la regola della sezione qui sotto.
2. Legge dalla riga il valore della colonna del montaggio. Vuoto: passa, perché la riga non è ancora collegata a
   un'azienda.
3. In una modifica che non cambia quella colonna: passa, perché il padrone non è cambiato.
4. Trova l'azienda col risolutore `fn_resolve_emittente_fiscale_id`, che è `SECURITY DEFINER` e legge tutto. Nessuna
   azienda: passa, è un dato senza padrone (per esempio una distinta interna, che non è il canale di nessuno).
5. Chiede a `fn_check_user_emittente_scope` se l'utente può lavorare per quell'azienda. No: `E_SCOPE_EMITTENTE`.

⭐ **La risoluzione sta fuori dal guard, ed è voluto.** Il guard gira coi diritti di chi scrive, sotto la row
security. Se leggesse da sé la fattura di un'altra azienda, la lettura darebbe zero righe, l'azienda resterebbe
vuota e la riga passerebbe proprio nel caso che il guard deve fermare. Il risolutore legge fuori dalla row security,
e al guard resta solo la decisione.

---

### ⛔ Senza utente in sessione passa solo chi la row security non filtra

Una sessione dell'applicazione che scrive senza dire chi agisce si ferma con `E_SCOPE_SENZA_UTENTE`: non è un
permesso negato a qualcuno, è un processo configurato senza identità.

Passa solo chi passerebbe comunque dalle policy: il proprietario delle tabelle (le migrazioni), un superuser, un
ruolo con `BYPASSRLS`. Il guard non li elenca a mano: chiede a PostgreSQL, con `row_security_active` sulla tabella in
gioco, la decisione che il motore sta già applicando alla stessa riga. Una lista scritta qui sarebbe una seconda
scrittura della regola. È una deroga dichiarata al principio che le funzioni di scope non guardano il ruolo del
database: qui il ruolo non identifica l'utente, si rispecchia una decisione del motore.

⚠️ **Dentro una funzione `SECURITY DEFINER` quella risposta riguarda il proprietario, non chi ha chiamato.** Lì
`row_security_active` dice sempre «non attiva». Il guard riconosce il caso confrontando l'utente corrente col ruolo
della sessione (il parametro `role`, o l'utente di login se non è impostato): così chi lavora come proprietario con
`SET role` non viene scambiato per una funzione `SECURITY DEFINER`. Dentro una `SECURITY DEFINER`, senza utente, il
guard risolve comunque l'azienda della riga: se la riga ha un padrone si ferma con `E_SCOPE_SENZA_UTENTE`, se non ce
l'ha passa. È il caso delle email di sistema, che non hanno un'azienda e partono anche senza sessione (il reset della
password); una primitiva di magazzino chiamata senza identità invece si ferma.

---

### ⚠️ Che cosa oggi non copre

* **Il ruolo con `BYPASSRLS` passa.** Il criterio non lo ferma, per costruzione: un ruolo che salta le policy salta
  anche questo guard.

---

### Codici errore

* `E_TRIGGER_ARGOMENTI_INVALIDI` — il guard è montato male: non prima della riga, non in inserimento o modifica,
  senza due argomenti, o su una colonna che la tabella non ha.
* `E_SCOPE_EMITTENTE` — l'utente in sessione non può lavorare per l'azienda della riga.
* `E_SCOPE_SENZA_UTENTE` — una sessione filtrata dalla row security scrive senza utente, o una funzione
  `SECURITY DEFINER` senza utente scrive una riga che ha un padrone.

---

### Test

* `db/pgtap/script/test-guard-emittente-senza-utente.sql` — la scrittura senza utente: si ferma per la sessione
  dell'applicazione, passa per il proprietario, e dentro una `SECURITY DEFINER` si ferma se la riga ha un padrone.
* `db/pgtap/script/test-permessi-trigger-guard-emittente.sql` — la funzione e i montaggi sulle fatture e sui
  movimenti di incasso.
* `db/pgtap/dbops/test-emittente-modi-registro-v1.sql` — ogni modo letterale dei montaggi è nel registro.
* `db/pgtap/script/test-guard-emittente-scope-montaggio-v1.sql` — i montaggi veri rispettano la regola; una colonna
  che non c'è, un argomento solo e un montaggio dopo la riga si fermano.
* `db/pgtap/magazzino/test-porta-ledger-v1.sql` — il guard è montato col modo del magazzino sulle tabelle del
  ledger.
* `db/pgtap/rls/test-rls-pagamenti-perimetro.sql` — un canale di incasso sul conto di un'altra azienda si rifiuta con
  `E_SCOPE_EMITTENTE`.

---

### Note di migrazione

* 2026-06-01 — il modo in cui la colonna è già l'azienda, e la domanda delegata a `fn_check_user_emittente_scope`.
* 2026-08-22 — la risoluzione dell'azienda esce dal guard e passa a una `SECURITY DEFINER`: prima un utente fuori
  perimetro non vedeva la fattura, l'azienda risultava vuota e la riga entrava.
* 2026-09-04 — chiuso il ramo «nessun utente in sessione: passa»; il criterio diventa `row_security_active`.
* 2026-09-15 — la distinta porta la sua azienda in colonna, e il modo dal canale di incasso non ha più montaggi.
* 2026-09-18 — dentro una `SECURITY DEFINER`, senza utente, si guarda il padrone della riga.
* 2026-10-15 — «dentro una `SECURITY DEFINER`» si riconosce col ruolo di sessione, non col solo utente di login.
* 2026-12-20 — il guard verifica il proprio montaggio (`E_TRIGGER_ARGOMENTI_INVALIDI`): prima una colonna sbagliata
  lo spegneva senza dire niente.

---

{% include-markdown "signature-core.md" %}
