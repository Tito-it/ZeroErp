## 📘 Documentazione Concettuale – Funzione `script.fn_current_identita_context`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — la veste a cui punta `app.current_identita_id`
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

Un valore presente ma non convertibile (un id non numerico, un ruolo applicativo fuori dal tipo) fa fallire la
chiamata col normale errore di conversione: la correttezza dei valori è responsabilità di chi scrive le GUC.

---

### Chi la usa oggi

L'unico chiamante è `script.fn_get_user_profile`, che ne prende la veste e il ruolo applicativo per costruire il
profilo dell'utente, e li usa solo se l'utente di sessione è quello di cui chiede il profilo.

Non è la strada comune per leggere la veste di sessione: le policy RLS leggono `app.ruolo_applicativo` e
`app.current_identita_id` direttamente nella propria espressione, e lo stesso fanno diverse funzioni (fra cui
`fn_is_super_admin`, `fn_resolve_livello_area`, le mappe dei permessi effettivi e `dbops.fn_accoda_lavoro`). Il
backend non la chiama.

---

### ⚠️ Che cosa oggi non copre

* La veste di sessione non ha una sede unica: la lettura delle tre GUC è ripetuta nelle policy e nelle funzioni
  che le usano, e non tutte danno lo stesso significato a una GUC assente (per alcune vuol dire «non operatore»,
  per altre «nessun vincolo di veste»). Questa funzione non lo uniforma, perché quasi nessuno la chiama.

---

### Test

* `db/pgtap/script/test-fn-current-identita-context.sql` — nessuna GUC: tre NULL; tutte e tre: valori tipati;
  una sola GUC: solo quel campo valorizzato; stringa vuota: NULL.

---

### Note di migrazione

* 2026-04-19 — nata per raccogliere in un punto la lettura della tripla, con l'idea che la usassero policy e
  funzioni di perimetro; le policy e le funzioni scritte dopo hanno continuato a leggere le GUC direttamente.

---

{% include-markdown "signature-core.md" %}
