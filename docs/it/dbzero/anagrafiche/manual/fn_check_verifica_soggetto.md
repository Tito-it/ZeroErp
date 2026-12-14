## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_check_verifica_soggetto`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali_billing_account](/dbzero/anagrafiche/tabelle/emittenti_fiscali_billing_account) — l'azienda di ogni billing account
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_verifica_soggetto](/dbzero/anagrafiche/funzioni/fn_verifica_soggetto) — il verbo che solleva il primo motivo
> * [anagrafiche.fn_aziende_dei_conti_del_soggetto](/dbzero/anagrafiche/funzioni/fn_aziende_dei_conti_del_soggetto) — i billing account del soggetto con la loro azienda
> * [script.fn_scope_ef_whitelist_via_sr](/dbzero/script/funzioni/fn_scope_ef_whitelist_via_sr) — l'azienda è nel perimetro di chi agisce?
> * [script.fn_is_super_admin](/dbzero/script/funzioni/fn_is_super_admin) — chi verifica il soggetto che nessuna azienda serve
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — «Il soggetto da verificare»

---

### 🎯 Scopo Principale

`anagrafiche.fn_check_verifica_soggetto` dice perché l'utente di sessione non può verificare un soggetto: un
elenco vuoto vuol dire che può. È la regola «lo verifica l'azienda che lo serve»; quando nessuna azienda lo
serve, lo verifica il SUPER_ADMIN.

---

### Basta un billing account dell'azienda di chi agisce

Il motivo è uno solo: nessun billing account del soggetto, di qualunque suo ruolo, ha un'azienda nel perimetro di
chi agisce (`E_SOGGETTO_VERIFICA_FUORI_AZIENDA`, reason `SENZA_CONTO_DELL_AZIENDA`, col nome del soggetto nei
valori). I billing account e le loro aziende li dà `anagrafiche.fn_aziende_dei_conti_del_soggetto`, lo stesso
percorso che legge la finestra di correzione dell'identificativo fiscale; un billing account senza azienda vale
come fuori.

Basta **uno**: un soggetto servito da due aziende lo può verificare l'una o l'altra. La finestra di correzione
chiede il contrario, che **tutti** i conti siano dell'azienda di chi corregge, perché correggere tocca anche
l'altra.

---

### Il soggetto che nessuna azienda serve

Un soggetto senza billing account (un'iscrizione confermata, nessun cliente ancora), o i cui billing account non
hanno un'azienda, non ha un'azienda che lo serva. Lo verifica il **SUPER_ADMIN** (`script.fn_is_super_admin`, la
veste `OPERATORE` col suo binding), come per la finestra di correzione dell'identificativo fiscale. Un operatore
riceve il motivo di sempre.

Quando un'azienda serve il soggetto, l'eccezione non vale: anche per il SUPER_ADMIN risponde il perimetro (per lui
tutte le aziende, o quella di lavoro se ne ha scelta una). Il SUPER_ADMIN che lavora su un'altra azienda riceve il
motivo, come ogni operatore.

---

### Che cosa non giudica

* Il **livello** `TUTTO` sul cliente: lo giudica il verbo, `anagrafiche.fn_verifica_soggetto`.
* Se il soggetto è **già verificato**: la check risponde anche su un soggetto verificato, e il verbo non scrive.

Il backend la legge per proporre o nascondere la verifica.

---

### Perché `SECURITY DEFINER`

I billing account sono sotto row level security: letti coi diritti di chi chiede, un conto di un'altra azienda
sparirebbe, e la risposta sarebbe la stessa per ragioni diverse. La funzione li vede tutti, e risponde solo
sull'azienda di chi chiama, senza dire quale altra azienda serve il soggetto.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — il soggetto non è passato.
* Un soggetto che non esiste dà un elenco vuoto: decide il chiamante (il verbo risponde `E_SOGGETTO_NOT_FOUND`).

---

### Test

* `db/pgtap/anagrafiche/test-soggetto-da-verificare-v1.sql` (12) — per l'operatore dell'altra azienda, senza conti
  del soggetto, il motivo coi valori.
* `db/pgtap/anagrafiche/test-soggetti-finestra-id-fiscale-v1.sql` (20, 21) — la check legge i conti dal building
  block comune: per l'operatore dell'azienda nessun motivo, per l'altra il suo.
* `db/pgtap/anagrafiche/test-verifica-soggetto-senza-aziende-v1.sql` — il soggetto senza conti: l'operatore
  riceve il motivo, il SUPER_ADMIN lo verifica; il SUPER_ADMIN che lavora su un'altra azienda non verifica il
  cliente servito da una.

---

{% include-markdown "it/dbzero/anagrafiche/_soggetto-da-verificare.md" %}

---

{% include-markdown "signature-core.md" %}
