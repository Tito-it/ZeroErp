## 📘 Documentazione Concettuale – Funzione `dbops.fn_pgtap_crea_cliente_ba`

> **Ultimo aggiornamento**: 28 novembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il conto di fatturazione, in fondo alla catena
> * [anagrafiche.istanze_utilities](/dbzero/anagrafiche/tabelle/istanze_utilities) — l'istanza, che porta lo stesso codice del conto
> * [anagrafiche.emittenti_fiscali_billing_account](/dbzero/anagrafiche/tabelle/emittenti_fiscali_billing_account) — il legame del conto all'azienda
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_crea_billing_account](/dbzero/anagrafiche/funzioni/fn_crea_billing_account) — il building block di dominio che scrive istanza, conto e legame
> * [dbops.fn_pgtap_crea_soggetto_pg](/dbzero/dbops/funzioni/fn_pgtap_crea_soggetto_pg) — il soggetto del cliente
> * [dbops.fn_pgtap_crea_soggetto_ruolo](/dbzero/dbops/funzioni/fn_pgtap_crea_soggetto_ruolo) — il ruolo CL
> * [dbops.fn_pgtap_crea_mondo_cliente](/dbzero/dbops/funzioni/fn_pgtap_crea_mondo_cliente) — il mondo, che la compone dopo aver aperto il contesto
> * [dbops.fn_pgtap_crea_cliente](/dbzero/dbops/funzioni/fn_pgtap_crea_cliente) — la stessa catena più la riga del cliente
> * [dbops.fn_pgtap_valuta](/dbzero/dbops/funzioni/fn_pgtap_valuta) — la valuta delle radici della catena, per le fixture
> * [script.fn_get_ba_nuovo_emittente_sr_id](/dbzero/script/manual/fn_get_ba_nuovo_emittente_sr_id) — l'azienda a cui il conto nascerà legato, letta prima di sceglierne l'utility
> * [anagrafiche.fn_utilities_emittente](/dbzero/anagrafiche/funzioni/fn_utilities_emittente) — le utility che quell'azienda gestisce
>
> Guide:
>
> * [Come si scrive un test pgTAP](/guide/pgtap-come-si-scrive-un-test) — l'ordine fra il cliente e il contesto

---

### 🎯 Scopo Principale

Un cliente fatturabile per un test: la catena minima che i documenti pretendono, cioè
soggetto, ruolo CL, istanza utility e billing account. Torna le chiavi del conto,
dell'istanza, del ruolo, del soggetto e l'utility.

Non scrive la riga di `anagrafiche.clienti`: per quella c'è
[fn_pgtap_crea_cliente](/dbzero/dbops/funzioni/fn_pgtap_crea_cliente).

---

### ⭐ Istanza, conto e legame li scrive il dominio

Soggetto e ruolo li costruiscono le fixture di base; istanza, billing account e legame
all'azienda li scrive
[anagrafiche.fn_crea_billing_account](/dbzero/anagrafiche/funzioni/fn_crea_billing_account),
lo stesso building block dell'applicazione. Alla fixture restano le scelte del test:

* un **codice libero** `PGTAPBA` più cinque cifre, uguale per istanza e conto, perché il
  codice è unico e una sigla fissa farebbe collidere la seconda chiamata con la prima. Il
  massimo si legge dalle **istanze**, che non sono sotto la sicurezza per riga: i conti lo
  sono, e un operatore vedrebbe solo quelli della sua azienda;
* la prima categoria cliente, per id, e la **valuta** di
  [dbops.fn_pgtap_valuta](/dbzero/dbops/funzioni/fn_pgtap_valuta), la sede delle fixture per la
  prima valuta del catalogo. La valuta di un documento si risolve lungo la catena «conto →
  azienda → gestore», e su un database ricostruito nessuno dei tre la porta: il conto è una
  radice della catena, e valorizzandolo la fixture non dipende da com'è configurata la
  macchina;
* l'utility: quella chiesta, oppure la prima, in ordine di catalogo, fra quelle che l'azienda del conto
  gestisce ed è ammessa per il cliente.

---

### ⭐ Senza utility, una che l'azienda gestisce

Un'azienda tratta solo le utility che gestisce: un conto su un'utility che la sua azienda non gestisce è
rifiutato dalla chiusura dei vincoli (`fk_emittenti_fiscali_ba_utility_gestita`). E l'utility di un conto
non cambia più, quindi la fixture la sceglie **prima** di crearlo, fra quelle dell'azienda a cui il conto
si legherà: il terzo parametro, se c'è, altrimenti l'azienda che sceglierebbe il trigger di nascita
([script.fn_get_ba_nuovo_emittente_sr_id](/dbzero/script/manual/fn_get_ba_nuovo_emittente_sr_id): chi
agisce, poi la predefinita). Le utility gestite le dice
[anagrafiche.fn_utilities_emittente](/dbzero/anagrafiche/funzioni/fn_utilities_emittente), col ruolo CL.

Su un'azienda che gestisce tutto, come quelle di `dbops.fn_pgtap_crea_emittente`, la scelta resta la
prima utility a catalogo. Con l'utility passata decide il chiamante, e la chiave esterna la giudica.

---

### ⛔ Il terzo parametro: legare il conto a un'azienda, solo senza contesto

Il terzo parametro è il soggetto ruolo dell'**emittente** a cui legare il conto. Serve alle
testate col billing account obbligatorio (contratti, offerte commerciali), il cui guard
confronta l'emittente del documento con quello del conto: senza legame il conto ricade
sull'emittente di default.

Con un operatore in sessione il legame lo scrive già il trigger del conto, verso l'azienda
di chi agisce. Allora il parametro si omette: chiedere la stessa azienda non cambia niente,
chiederne un'altra è rifiutato dal building block. L'ordine giusto è uno dei due:

* il cliente si costruisce **prima** di aprire il contesto, col terzo parametro;
* oppure si apre il contesto e si chiama la fixture **senza** terzo parametro.

Usata come `zeroerp_app`, la fixture vuole comunque un operatore in sessione: il conto si
rilegge a istruzione finita, e sotto la sicurezza per riga si vede solo attraverso il legame.

---

### ⚠️ La finestra dei vincoli differiti

L'istanza deve avere un satellite (un conto, un dato precontrattuale o un cliente), e il
controllo scatta a fine transazione. Il preambolo dei pgTAP rende i vincoli immediati, e il
controllo scatterebbe sull'istanza prima che il conto esista. La fixture apre la finestra
differita prima della catena e la **richiude** a catena finita: i controlli scattano lì, su
un mondo completo, e non si perdono nel `ROLLBACK` del test. Esce con i vincoli immediati,
come ogni fixture.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — dal building block del conto: un terzo parametro diverso
  dall'azienda a cui il trigger ha già legato il conto, oppure il conto scritto che non si
  rilegge perché nessun operatore dell'azienda è in sessione.
* Un'azienda che non gestisce nessuna utility ammessa per il cliente, o nessuna azienda a cui legare il
  conto, è un'eccezione senza codice sollevata dalla fixture, prima del conto.
* `23503` su `fk_emittenti_fiscali_ba_utility_gestita` — l'utility passata non è gestita dall'azienda del
  conto.

---

### Test

* `db/pgtap/anagrafiche/test-fn-crea-cliente-v1.sql` — il building block del conto, senza e
  con un operatore in sessione (il legame chiesto, quello scritto dal trigger, l'emittente
  discorde rifiutato), e la fixture che non scrive più a mano le tabelle della catena.
* `db/pgtap/dbops/test-fn-pgtap-crea-mondo-cliente-v1.sql` — attraverso il mondo: il conto
  costruito dopo il contesto è legato all'azienda del mondo.
* `db/pgtap/dbops/test-fn-pgtap-crea-cliente-ba-utility-gestita-v1.sql` — senza utility, l'unica
  che l'azienda gestisce, col terzo parametro e con l'azienda di chi agisce; l'azienda che non ne
  gestisce nessuna; l'utility passata e non gestita.

---

### Note di migrazione

* 2026-09-09 — nasce; lo stesso giorno il terzo parametro, il legame all'emittente.
* 2026-09-12 — col contesto aperto il legame lo lascia al trigger, verso chi agisce.
* 2026-09-23 — il codice libero si legge dalle istanze, fuori dalla sicurezza per riga.
* 2026-10-18 — istanza, conto e legame li scrive `anagrafiche.fn_crea_billing_account`
  (regola del 2, `brief-db-processi-accensione-per-ambiente`, 2b-1 lotto 5).
* 2026-11-08 — la valuta la dà `dbops.fn_pgtap_valuta`, la sede comune delle fixture, invece di
  una copia della scelta.
* 2026-11-28 — senza utility, la prima che l'azienda del conto gestisce (prima: la prima a
  catalogo, rifiutata su un'azienda che non la gestisce).

---

{% include-markdown "it/dbzero/dbops/_fixture-pgtap.md" %}

---

{% include-markdown "signature-core.md" %}
