## 📘 Documentazione Concettuale – Funzione `ui.fn_veste_corrente`

> **Ultimo aggiornamento**: 24 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [ui.fn_resolve_lista_config](/dbzero/ui/funzioni/fn_resolve_lista_config) — la configurazione di una lista
> * [ui.fn_resolve_dashboard_config](/dbzero/ui/funzioni/fn_resolve_dashboard_config) — la configurazione di una dashboard
> * [ui.fn_lista_colonne_ricerca_full](/dbzero/ui/funzioni/fn_lista_colonne_ricerca_full) — le colonne della ricerca libera
> * [script.fn_ruolo_applicativo_di_sessione](/dbzero/script/funzioni/fn_ruolo_applicativo_di_sessione) — la sede della veste di sessione
> * [script.fn_resolve_livello_area](/dbzero/script/funzioni/fn_resolve_livello_area) — una funzione di permesso, che fuori dalla veste di operatore nega
>
> Guide:
>
> * [Architettura permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — vesti e profili

---

### 🎯 Scopo Principale

La funzione restituisce la veste della sessione (operatore, cliente del portale, …) per le funzioni
che configurano le schermate: liste, dashboard, ricerca libera. È la veste che dà
[script.fn_ruolo_applicativo_di_sessione](/dbzero/script/funzioni/fn_ruolo_applicativo_di_sessione),
la sede da cui la leggono anche i permessi e le policy: le schermate e i dati vedono la stessa veste.

---

### Senza veste, tutte le vesti

* Una veste valida: quella.
* Sessione senza veste (un job, una corsa senza autenticazione): `NULL`.
* Un valore che non è una veste: un errore, `E_SCRIPT_CHIAMATA_NON_VALIDA`.

`NULL` vuol dire «tutte le vesti dell'utente»: chi lo riceve considera i profili d'accesso di tutte
le sue identità. Per questo un valore scritto male non può diventare `NULL`: allargherebbe la
schermata a tutte le vesti proprio quando la sessione è rotta. Nessuna interfaccia scrive un valore
così: è un difetto di chi ha aperto la sessione, e si vede.

---

### ⛔ Regola di presentazione, non di permesso

Le funzioni di `script` che decidono se un accesso è consentito, come
[fn_resolve_livello_area](/dbzero/script/funzioni/fn_resolve_livello_area), senza una veste di
operatore negano. Questa funzione non si usa per decidere un accesso.

---

### Chi la legge come permesso

Il suo `NULL` arriva anche alla regola dei permessi di colonna, che con la veste `NULL` prende il
livello più restrittivo fra le vesti dell'utente
([fn_lista_colonne_livello](/dbzero/ui/funzioni/fn_lista_colonne_livello)): il ripiego di
presentazione non allarga un permesso.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — la sessione porta una veste che non esiste. Lo solleva la sede.

---

### Test

* `db/pgtap/ui/test-fn-lista-colonne-ricerca-full-v1.sql` — la veste valida, un valore fuori dominio
  (rifiutato) e la variabile vuota; sotto la veste di portale il permesso dell'identità operatore non vale.

---

### Note di migrazione

* 2026-09-23 — nasce dalle due copie identiche nella configurazione delle liste e delle dashboard,
  quando la ricerca libera è diventata il terzo lettore.
* 2026-12-24 — legge la veste da `script.fn_ruolo_applicativo_di_sessione`; un valore che non è una
  veste è un errore, prima diventava `NULL`, cioè «tutte le vesti» (`20261224-30`).

---

{% include-markdown "signature-core.md" %}
