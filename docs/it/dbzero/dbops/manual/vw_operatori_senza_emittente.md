## 📘 Documentazione Concettuale – Vista `dbops.vw_operatori_senza_emittente`

> **Ultimo aggiornamento**: 21 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — l'identità dell'operatore e il suo ruolo applicativo
> * [config.user_emittenti_fiscali](/dbzero/config/tabelle/user_emittenti_fiscali) — l'emittente assegnato all'utente
> * [dbops.presidi](/dbzero/dbops/tabelle/presidi) — il catalogo che la iscrive
>
> Approfondimento funzioni:
>
> * [script.fn_change_user_emittenti_scope](/dbzero/script/funzioni/fn_change_user_emittenti_scope) — la sede unica che assegna l'emittente
> * [script.fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile) — quando una veste conta
> * [script.fn_is_super_admin](/dbzero/script/funzioni/fn_is_super_admin) — chi è escluso, e perché
>
> Guide:
>
> * [Architettura di permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — il perimetro dell'emittente
> * [Presidi e registri del debito](/guide/presidi-e-registri-del-debito) — come si legge un presidio che deve restare vuoto

---

### 🎯 Scopo Principale

Gli operatori **configurati a metà**: persone con la veste `OPERATORE` utilizzabile oggi e l'account
acceso, che non sono super admin e non hanno l'emittente fiscale assegnato. Deve restare vuota: una riga è una
persona che apre l'applicazione e non trova niente.

---

### ⭐ È la sede della regola

Il banner di setup degli operatori conta le persone di questa vista
([script.fn_get_setup_status](/dbzero/script/funzioni/fn_get_setup_status)): il numero che vede l'amministratore e le
righe di questo controllo non possono divergere.

---

### Perché esiste: un perimetro vuoto non si annuncia

L'assegnazione dell'emittente è obbligatoria, e chi non ce l'ha **non vede nulla**. È il
comportamento corretto: senza, vedrebbe gli emittenti di chiunque, indistinguibile da un
amministratore. Ma ha una proprietà sgradevole: **non si annuncia**.

Non c'è un errore, non c'è un messaggio: c'è una schermata vuota. A differenza di un controllo
che blocca e spiega, questo difetto è silenzioso per costruzione: lo scopre l'interessato, e lo
segnala come un guasto. Questa vista lo trasforma in una cosa che **si guarda** invece che in una
cosa che si subisce.

---

### Chi è escluso, e perché

Il **super admin** è legittimamente senza assegnazione: il suo perimetro passa da
`script.fn_is_super_admin`, non dall'emittente. Comparirebbe come falso allarme, e un cruscotto
con dentro un falso allarme fisso è un cruscotto che si smette di guardare.

Chi non può entrare non trova nemmeno la schermata vuota, quindi non compare: né chi ha una veste spenta, revocata o
fuori dalle sue date (`script.fn_veste_utilizzabile`), né chi ha l'account spento.

Gli **utenti tecnici** dei processi automatici non sono persone da assegnare: se a un processo manca l'utente di
un'azienda lo dice `dbops.vw_emittenti_non_serviti`.

---

### Come si sistema una riga

Con `script.fn_change_user_emittenti_scope`, la funzione di dominio che assegna l'emittente a un
utente, **non** con una scrittura diretta: è lì che stanno i controlli del modello «un operatore,
un emittente».

---

### Chi la può vedere

È `security_invoker`: mostra le vesti che chi la legge può vedere. A catalogo è `ZERO`, `GIORNALIERA`, perimetro `LIBERO`, e
chi deve agire è l'amministratore.

---

### Test

* `db/pgtap/script/test-fn-get-setup-status.sql` — l'operatore senza azienda compare e, quando la riceve, esce; il super
  admin, la veste scaduta e l'account spento non compaiono; il banner dà lo stesso numero.
* `db/pgtap/script/test-fn-riattiva-utente-tecnico.sql` — un utente tecnico acceso senza azienda non compare.
* `db/pgtap/dbops/test-catalogo-presidi-v1.sql` — la sua riga a catalogo.

---

### Note di migrazione

* 2026-08-18 — nasce col fail-closed del perimetro dell'emittente, come diagnostica P-2a
  (`brief perimetro-emittente`).
* 2026-12-21 — guarda la veste utilizzabile e l'account, non la sola veste accesa; escono gli utenti tecnici; il banner
  di setup la legge.

---

{% include-markdown "signature-core.md" %}
