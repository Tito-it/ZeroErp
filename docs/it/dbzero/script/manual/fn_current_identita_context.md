## 📘 Documentazione Concettuale – Funzione `script.fn_current_identita_context`

> **Ultimo aggiornamento**: 24 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — la veste a cui punta `app.current_identita_id`
> * [script.fn_ruolo_applicativo_di_sessione](/dbzero/script/funzioni/fn_ruolo_applicativo_di_sessione) · [script.fn_identita_di_sessione](/dbzero/script/funzioni/fn_identita_di_sessione) — le sedi della veste e dell'identità
> * [anagrafiche.soggetti_ruoli](/dbzero/anagrafiche/tabelle/soggetti_ruoli) — il ruolo a cui punta `app.soggetto_ruolo_id`
>
> Approfondimento funzioni:
>
> * [script.fn_get_user_profile](/dbzero/script/funzioni/fn_get_user_profile) — l'unico chiamante di oggi
> * [script.fn_utente_di_sessione](/dbzero/script/funzioni/fn_utente_di_sessione) — la sede di `app.current_user_id`, l'altra GUC della richiesta
>
> Guide:
>
> * [Contratto GUC `app.*`](/guide/contratto-guc-app) — chi scrive le GUC della richiesta e con che significato
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) — vesti, porte e tripla d'identità

---

### 🎯 Scopo Principale

Legge in una volta le tre GUC della veste di sessione (`app.current_identita_id`, `app.ruolo_applicativo`,
`app.soggetto_ruolo_id`) e le restituisce come una riga tipata, con NULL dove una GUC manca.

La tripla la scrive il backend all'inizio di ogni richiesta autenticata, insieme a `app.current_user_id`: il
significato di ciascuna GUC è nella guida del contratto GUC.

---

### Legge, non giudica

Ogni campo è indipendente: una GUC assente o vuota diventa NULL, e gli altri campi restano col loro valore. La
funzione non controlla che la tripla sia completa né coerente con l'utente di sessione, e non solleva errori per
una GUC mancante: chi la chiama guarda il campo che gli serve e decide che cosa significa la sua assenza.

La veste e l'identità le chiede alle loro sedi,
[fn_ruolo_applicativo_di_sessione](/dbzero/script/funzioni/fn_ruolo_applicativo_di_sessione) e
[fn_identita_di_sessione](/dbzero/script/funzioni/fn_identita_di_sessione): un valore presente ma fuori dal suo
dominio (un id non numerico, una veste che non esiste) ferma la chiamata con `E_SCRIPT_CHIAMATA_NON_VALIDA`. Il
soggetto della veste (`app.soggetto_ruolo_id`) lo legge questa funzione, la sola a farlo: lì un valore non
numerico dà ancora il normale errore di conversione.

---

### Chi la usa oggi

L'unico chiamante è `script.fn_get_user_profile`, che ne prende la veste e il ruolo applicativo per costruire il
profilo dell'utente, e li usa solo se l'utente di sessione è quello di cui chiede il profilo. Il backend non la
chiama.

Chi ha bisogno di un valore solo (una policy, una funzione di permesso) lo chiede alla sua sede, non a questa
funzione: il record intero serve a chi ne legge più d'uno.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — la sessione porta una veste o un'identità fuori dal suo dominio.

---

### Test

* `db/pgtap/script/test-fn-current-identita-context.sql` — nessuna GUC: tre NULL; tutte e tre: valori tipati;
  una sola GUC: solo quel campo valorizzato; stringa vuota: NULL.
* `db/pgtap/script/test-sedi-veste-e-identita-di-sessione-v1.sql` — la veste o l'identità fuori dominio: il
  codice di dominio.

---

### Note di migrazione

* 2026-04-19 — nata per raccogliere in un punto la lettura della tripla, con l'idea che la usassero policy e
  funzioni di perimetro; le policy e le funzioni scritte dopo hanno continuato a leggere le GUC direttamente.
* 2026-12-24 — la veste e l'identità hanno ciascuna la sua sede, e questa funzione le legge da lì come ogni
  altro lettore (`20261224-28`).

---

{% include-markdown "signature-core.md" %}
