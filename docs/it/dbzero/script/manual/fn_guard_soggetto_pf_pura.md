## 📘 Documentazione Concettuale – Funzione `script.fn_guard_soggetto_pf_pura`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — i dati fiscali che il guard guarda
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — la veste operatore, che chiede una persona fisica pura
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_identita_digitali_guard_coerenza](/dbzero/anagrafiche/funzioni/trgfn_identita_digitali_guard_coerenza) — il guard della veste che lo chiama
> * [script.fn_guard_soggetto_ruolo](/dbzero/script/funzioni/fn_guard_soggetto_ruolo) — il controllo del ruolo che la veste chiede prima di questo
> * [anagrafiche.fn_natura_e_privato](/dbzero/anagrafiche/funzioni/fn_natura_e_privato) — la natura «privato» del soggetto, giudicata sul tipo e non sui dati
>
> Guide:
>
> * [Risorse umane e accessi — R4](/guide/risorse-umane-e-accessi#r4--collegamento-a-django-solo-persona-fisica-pura) — la veste operatore di una persona solo per una persona fisica pura

---

### 🎯 Scopo Principale

Verifica che un soggetto sia una persona fisica pura, cioè che possa avere la veste di operatore interno: deve avere il codice fiscale e non deve avere la partita IVA.

---

### La regola

* Un soggetto con la partita IVA è un professionista o una ditta individuale: non diventa operatore, entra in un'altra veste.
* Un soggetto senza codice fiscale non è identificato come persona: non diventa operatore.
* Il controllo della partita IVA viene prima: al primo difetto il guard si ferma.

Se il soggetto passa, il guard restituisce l'id che ha ricevuto.

---

### Chi lo chiama

Il guard di coerenza della veste, quando una persona riceve la veste operatore, dopo aver verificato che il legame sia di risorsa umana. Non lo chiama per l'utente tecnico: un processo non è una persona, e la sua veste chiede il ruolo del processo.

---

### ⚠️ Che cosa oggi non copre

**La regola guarda i dati del soggetto, non la sua natura.** Per il guard «persona fisica pura» vuol dire «partita IVA vuota e codice fiscale presente». La natura del soggetto ha invece una sua regola di «privato», sul tipo di soggetto. Un soggetto persona fisica di una natura con partita IVA, che la partita IVA non l'ha ancora compilata, passa il guard dell'operatore.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — il soggetto non è stato passato.
* `E_SOGGETTO_NOT_FOUND` — il soggetto non esiste.
* `E_AUTH_USER_SOGGETTO_CON_PIVA` — il soggetto ha la partita IVA.
* `E_AUTH_USER_SOGGETTO_SENZA_CF` — il soggetto non ha il codice fiscale.

---

### Test

`db/pgtap/script/test-fn-guard-soggetto-pf-pura.sql` — il soggetto mancante o inesistente, la persona fisica pura che passa, la partita IVA che la ferma. Il caso «senza codice fiscale» non si prova: per una persona privata il codice fiscale è già obbligatorio a monte.

---

### Note di migrazione

* 2026-04 — nasce dalla regola scritta nel guard del vecchio collegamento fra risorsa umana e utente, ritirato: da allora la chiede la veste operatore.

---

{% include-markdown "signature-core.md" %}
