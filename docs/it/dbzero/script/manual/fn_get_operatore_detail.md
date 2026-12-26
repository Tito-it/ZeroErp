## 📘 Documentazione Concettuale – Funzione `script.fn_get_operatore_detail`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — la veste OPERATORE mostrata
> * [anagrafiche.risorse_umane](/dbzero/anagrafiche/tabelle/risorse_umane) — il rapporto, la sua unità organizzativa e la sua data di fine
> * [config.user_emittenti_fiscali](/dbzero/config/tabelle/user_emittenti_fiscali) — le aziende dell'operatore
>
> Approfondimento funzioni:
>
> * [script.fn_veste_di_riferimento](/dbzero/script/funzioni/fn_veste_di_riferimento) — quale veste OPERATORE si mostra
> * [script.fn_check_operatore_invitabile](/dbzero/script/funzioni/fn_check_operatore_invitabile) — se l'invito si può mandare, e il motivo
> * [script.fn_check_ultimo_super_admin_attivo](/dbzero/script/funzioni/fn_check_ultimo_super_admin_attivo) — la condizione che spegne disattivazione, rimozione da super admin e data di fine
> * [script.fn_is_super_admin](/dbzero/script/funzioni/fn_is_super_admin) — se l'operatore è super admin
> * [script.fn_get_deve_cambiare_password](/dbzero/script/funzioni/fn_get_deve_cambiare_password) — il flag della credenziale
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — operatore, veste, rapporto e credenziale
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) — le vesti di una credenziale

---

### 🎯 Scopo Principale

Restituisce la riga di dettaglio di un operatore per il drawer dell'amministrazione: credenziale, soggetto, rapporto,
aziende e override, più le azioni che il drawer può offrire, ciascuna col suo motivo quando è spenta.

---

### Una veste OPERATORE, non una per riga

Una credenziale può portare più vesti OPERATORE spente accanto all'accesa. La riga ne mostra una sola, quella scelta
da `script.fn_veste_di_riferimento`: l'accesa, altrimenti la spenta più recente. Un operatore spento
dall'amministratore resta OPERATORE e compare per intero.

`veste_attiva` è lo stato di quella veste: non lo dicono né `attivo` (del rapporto) né `is_active` (della credenziale,
che dipende da tutte le vesti). Senza veste OPERATORE la riga c'è lo stesso, con i campi del soggetto e del rapporto
vuoti e `veste_attiva` NULL; nome e cognome ricadono su quelli della credenziale.

Una credenziale che non esiste dà zero righe, senza errore.

---

### Le azioni del drawer: concessa, vietata o non applicabile

Ogni azione ha una terna: se è concessa, il codice del motivo quando non lo è, la chiave i18n della frase.

* **Invito** — inoltra esito, motivo e chiave di `script.fn_check_operatore_invitabile`, che è la sede della regola.
* **Disattivazione** e **data di fine del rapporto** — spente quando l'operatore è l'ultimo super admin senza data di
  fine (`script.fn_check_ultimo_super_admin_attivo`), con motivo `ULTIMO_SUPER_ADMIN`. Chi ha già una data di fine
  non è «senza scadenza»: la data resta modificabile, anche per toglierla.
* **Rimozione da super admin** — stessa condizione; per chi non è super admin l'azione non si applica, e la terna
  è NULL. Il frontend nasconde il pulsante con NULL e lo spegne col motivo con `false`.

Il motivo è un codice, non una frase: il testo sta nei `locales` sotto la chiave. Le tre azioni spente dallo stesso
motivo hanno chiavi diverse, perché la frase dice quale gesto non si può fare. La condizione è quella dei guard che
rifiutano la scrittura con `E_PROFILO_ULTIMO_SUPER_ADMIN`: il drawer spegne il gesto prima, il rifiuto resta la rete
per due sessioni che scrivono insieme.

---

### Aziende e override

Le aziende dell'operatore si contano e si elencano per ragione sociale del soggetto emittente; gli override sulle aree
e sulle azioni si contano.

---

### Chi può vedere che cosa

La funzione è INVOKER e legge `django.auth_user` da plpgsql, che si risolve alla prima esecuzione. `is_super_admin`
viene da `script.fn_is_super_admin`, che risponde `false` fuori dalla veste OPERATORE: chiamata da una sessione di
portale o di shop, le azioni legate al super admin si comporterebbero come per un operatore qualunque. Il drawer è
dell'amministrazione, quindi gira sempre con la veste OPERATORE.

---

### Chi la usa

* Il backend, per il dettaglio operatore dell'amministrazione (repository di `amm_software`).

---

### Test

* `db/pgtap/script/test-fn-get-operatore-detail.sql` — la riga del dettaglio e le terne delle azioni.

---

### Note di migrazione

* 2026-04-29 — nasce al posto della query scritta nel backend, con le azioni del drawer; esce la colonna del vecchio
  ruolo di sistema.
* 2026-08-02 — l'elenco delle aziende usa solo la ragione sociale del soggetto, non più la descrizione dell'emittente.
* 2026-09-25 — una sola veste OPERATORE per riga e la colonna `veste_attiva`; `deve_cambiare_password` diventa il
  flag della credenziale.
* 2026-09-27 — i motivi diventano codici con la loro chiave i18n.
* 2026-10-02 — la scelta della veste passa a `script.fn_veste_di_riferimento`.
* 2026-10-07 — la terna della data di fine del rapporto.

---

{% include-markdown "signature-core.md" %}
