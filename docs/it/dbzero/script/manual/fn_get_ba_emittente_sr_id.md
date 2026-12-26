## 📘 Documentazione Concettuale – Funzione `script.fn_get_ba_emittente_sr_id`

> **Ultimo aggiornamento**: 24 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali_billing_account](/dbzero/anagrafiche/tabelle/emittenti_fiscali_billing_account) — il collegamento del billing account alla sua azienda
>
> Approfondimento funzioni:
>
> * [script.fn_get_ba_nuovo_emittente_sr_id](/dbzero/script/funzioni/fn_get_ba_nuovo_emittente_sr_id) — l'azienda a cui un billing account nasce legato, la stessa del trigger di nascita
> * [script.fn_get_ba_emittente_sr_id_installazione](/dbzero/script/funzioni/fn_get_ba_emittente_sr_id_installazione) — la stessa domanda senza guardare chi agisce
> * [script.fn_scope_ef_perimetro](/dbzero/script/funzioni/fn_scope_ef_perimetro) — il confronto col perimetro, che riceve la sua risposta
> * [script.fn_search_soggetti_universale](/dbzero/script/funzioni/fn_search_soggetti_universale) — mostra l'azienda nella riga della ricerca
> * [anagrafiche.trgfn_billing_account_link_ef](/dbzero/anagrafiche/funzioni/trgfn_billing_account_link_ef) — scrive il collegamento alla nascita
> * [anagrafiche.fn_get_emittente_fiscale_id](/dbzero/anagrafiche/funzioni/fn_get_emittente_fiscale_id) — l'involucro per chi scrive, che rifiuta un id che non è un billing account
> * [anagrafiche.fn_get_emittente_fiscale_pk](/dbzero/anagrafiche/funzioni/fn_get_emittente_fiscale_pk) — lo stesso, con la chiave dell'azienda
> * [anagrafiche.fn_guard_albero_ba_emittente](/dbzero/anagrafiche/funzioni/fn_guard_albero_ba_emittente) — padre e figli della stessa azienda
>
> Guide:
>
> * [Emittenti fiscali](/guide/emittenti-fiscali) — le aziende e i loro billing account

---

### 🎯 Scopo Principale

`script.fn_get_ba_emittente_sr_id` risponde a «quale azienda fattura questo billing account?»: restituisce il
ruolo dell'azienda (`soggetto_ruolo_id`), oppure niente se non si risolve.

È la sede unica di questa domanda. Il filtro di perimetro dei billing account e l'etichetta che mostra l'azienda
a video chiedono entrambi qui, e così non possono raccontare due cose diverse sullo stesso billing account.

---

### Due livelli: il collegamento, poi la nascita

1. **Il collegamento del billing account.** Se il billing account ha la sua riga in
   `anagrafiche.emittenti_fiscali_billing_account`, l'azienda è quella. È al massimo una (`uq_emittenti_fiscali_ba`),
   e vince sempre.
2. **L'azienda a cui nasce legato**, se il collegamento non c'è ancora: la risposta di
   `script.fn_get_ba_nuovo_emittente_sr_id`, cioè l'azienda di chi agisce in sessione, oppure, senza sessione,
   l'azienda predefinita. È la stessa funzione con cui `anagrafiche.trgfn_billing_account_link_ef` scrive il
   collegamento.

Ogni billing account nasce collegato, e il collegamento non si toglie. Il secondo livello serve all'istante della
nascita: il collegamento lo scrive un trigger `AFTER`, e un `INSERT … RETURNING` rilegge la riga prima, sotto la
policy di lettura che chiede proprio a questa funzione. Il secondo livello dice in anticipo che cosa il trigger
sta per scrivere, e la riga appena nata è visibile a chi l'ha creata. Fuori da quell'istante, questa funzione e
la sua gemella «per l'installazione» danno la stessa risposta.

⚠️ Il secondo livello risponde anche a un id che **non è un billing account**: riceve l'azienda di chi agisce o la
predefinita. Questa funzione non lo rifiuta, perché la chiamano le policy del billing account e una policy non
solleva. Chi ha bisogno di un'azienda per scrivere passa dagli involucri `anagrafiche.fn_get_emittente_fiscale_id`
e `anagrafiche.fn_get_emittente_fiscale_pk`, che rifiutano con `E_BILLING_ACCOUNT_NOT_FOUND`.

---

### ⚠️ Nessun billing account non è un billing account da collegare

Con un billing account nullo la risposta è niente, prima di ogni livello. Senza questa regola il nullo cadrebbe nel
secondo livello e riceverebbe un'azienda: «questo cliente non ha billing account» diventerebbe «ha un billing
account non ancora collegato», e il cliente risulterebbe visibile a chiunque abbia quell'azienda nel perimetro. Il
nullo chiude, non apre.

---

### ⚠️ Che cosa non fa

* **Non risale l'albero dei billing account.** Un figlio ha il suo collegamento, e la risposta è quello. Che padre e
  figli siano della stessa azienda lo tiene `anagrafiche.fn_guard_albero_ba_emittente`.
* **Non applica il perimetro di chi legge.** Dice chi fattura, non chi può vedere: il filtro è del chiamante. La
  stessa risposta serve a filtrare e a mostrare, e mescolarci il permesso la renderebbe inutile per il secondo uso.
* **Non è `PARALLEL SAFE`**: la funzione del secondo livello non lo è.

---

### Test

* `db/pgtap/script/test-ba-emittente-risoluzione-v1.sql` — il nullo dai due lati (casi 2 e 10); il secondo
  livello in sessione e senza (casi 4 e 5), con due aziende e il contesto sulla seconda, perché si distinguano.
* `db/pgtap/rls/test-rls-billing-account-returning-secondo-emittente.sql` — la nascita di un billing account
  dall'operatore della seconda azienda, riletta col `RETURNING`.

---

### Note di migrazione

* 2026-12-24 — il filtro da cui era nata, `fn_check_ba_visible_for_emittenti`, è ritirato: chi chiede se un conto
  è nel perimetro confronta la risposta di questa funzione con `script.fn_scope_ef_perimetro`.
* 2026-08-18 — estratta da quel filtro, che prima teneva la regola in forma
  di sì o no, quando la ricerca universale ha dovuto mostrare l'azienda: due copie della regola avrebbero diviso
  il filtro e l'etichetta.
* Il secondo livello «in sessione» è nato per il difetto D13: con il solo collegamento e la predefinita, il
  `RETURNING` di un billing account creato dall'operatore di una seconda azienda era rifiutato dalla policy di
  lettura (42501). Poi i due rami di riserva sono passati alla funzione condivisa col trigger di nascita.

---

{% include-markdown "signature-core.md" %}
