## 📘 Documentazione Concettuale – Funzione `script.fn_check_user_can_create_ba`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.user_emittenti_fiscali](/dbzero/config/tabelle/user_emittenti_fiscali) — le aziende a cui un utente appartiene
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — le aziende accese, contate per il primo impianto
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_billing_account_guard_admin_globale](/dbzero/anagrafiche/funzioni/trgfn_billing_account_guard_admin_globale) — il guard che la chiama e solleva
> * [script.fn_check_user_emittente_scope](/dbzero/script/funzioni/fn_check_user_emittente_scope) — l'azienda di lavoro in sessione è nel perimetro dell'utente
> * [anagrafiche.trgfn_billing_account_link_ef](/dbzero/anagrafiche/funzioni/trgfn_billing_account_link_ef) — il collegamento del billing account a un'azienda, alla nascita
>
> Guide:
>
> * [Emittenti fiscali](/guide/emittenti-fiscali) — le aziende, chi lavora per chi

---

### 🎯 Scopo Principale

`script.fn_check_user_can_create_ba` dice se un utente può creare un billing account: chi lavora per
un'azienda sì, un amministratore globale no, finché nel sistema c'è almeno un'azienda accesa.

È un check: risponde vero o falso e non solleva. Il rifiuto lo dà il guard che la chiama alla nascita del
billing account, `anagrafiche.trgfn_billing_account_guard_admin_globale`; il backend la chiede prima di creare
un cliente, per rifiutare in anticipo.

---

### Chi può creare un billing account

L'utente può, in uno di tre casi, nell'ordine:

* **lavora dentro un'azienda**: in sessione c'è un'azienda di lavoro, e quell'azienda è nel suo perimetro.
  Un'azienda scritta in sessione ma fuori dal perimetro dell'utente non gli dà il diritto;
* **appartiene a un'azienda**: ha una riga in `config.user_emittenti_fiscali`, come un operatore o
  l'amministratore di un'azienda;
* **non c'è nessuna azienda accesa**: è il primo impianto, e nessuno ha ancora un'azienda a cui appartenere.

Negli altri casi, cioè un amministratore globale in un sistema con aziende accese, la risposta è no: un billing
account si crea dentro un'azienda.

Un utente non indicato (nullo, o un identificativo non positivo) riceve no.

---

### ⚠️ «Sì» al primo impianto non fa nascere il billing account da solo

Il sì del terzo caso dice soltanto che questo controllo non rifiuta. Il billing account nasce sempre collegato a
un'azienda (`anagrafiche.trgfn_billing_account_link_ef`): con le aziende tutte spente il collegamento va
all'azienda predefinita, e senza nessuna azienda la nascita la rifiuta il collegamento, con
`E_EMITTENTE_DEFAULT_MISSING`. Un cliente fattura sempre per un'azienda.

---

### Test

* `db/pgtap/script/test-fn-check-user-can-create-ba.sql` — l'utente che appartiene a un'azienda, il no
  dell'amministratore globale con aziende accese, e l'utente non indicato.
* `db/pgtap/script/test-emittente-attivo-impersonazione-scope.sql` — l'azienda di lavoro in sessione dà il sì
  all'amministratore globale.
* `db/pgtap/anagrafiche/test-billing-account-auto-link-ef.sql` — la nascita del billing account, col guard e il
  collegamento all'azienda.

Il primo impianto, senza nessuna azienda accesa, non ha un caso.

---

### Note di migrazione

* 2026-04-08 — nasce la regola: l'amministratore globale non crea billing account quando ci sono aziende.
* 2026-08-04 — il primo caso, l'azienda di lavoro in sessione verificata sul perimetro, si aggiunge ai due di
  prima.

---

{% include-markdown "signature-core.md" %}
