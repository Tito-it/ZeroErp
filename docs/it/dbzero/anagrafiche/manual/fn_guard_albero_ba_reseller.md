## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_guard_albero_ba_reseller`

> **Ultimo aggiornamento**: 21 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — l'albero che il guard giudica
> * [anagrafiche.resellers](/dbzero/anagrafiche/tabelle/resellers) — la riga del reseller, una per azienda
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_billing_account_guard_albero_reseller](/dbzero/anagrafiche/funzioni/trgfn_billing_account_guard_albero_reseller) — il trigger che la chiama
> * [anagrafiche.trgfn_billing_account_reseller_dal_padre](/dbzero/anagrafiche/funzioni/trgfn_billing_account_reseller_dal_padre) — il figlio nato senza reseller prende quello del padre
> * [anagrafiche.fn_reseller_del_billing_account](/dbzero/anagrafiche/funzioni/fn_reseller_del_billing_account) — il reseller del padre, anche fuori dal perimetro di chi scrive
> * [anagrafiche.fn_codice_reseller_o_nessuno](/dbzero/anagrafiche/funzioni/fn_codice_reseller_o_nessuno) — il codice del reseller nella frase del rifiuto
> * [anagrafiche.fn_guard_albero_ba_emittente](/dbzero/anagrafiche/funzioni/fn_guard_albero_ba_emittente) — il guard gemello sull'azienda
> * [anagrafiche.fn_assegna_reseller_billing_account](/dbzero/anagrafiche/funzioni/fn_assegna_reseller_billing_account) — il verbo che cambia la famiglia intera
> * [anagrafiche.fn_guard_ba_reseller_azienda](/dbzero/anagrafiche/funzioni/fn_guard_ba_reseller_azienda) — l'altro guard del reseller: della sua azienda
>
> Guide:
>
> * [Generazione di un cliente](/guide/generazione-cliente) — il reseller del cliente

---

### 🎯 Scopo Principale

Rifiuta un albero di billing account con due reseller: padre e figli hanno lo stesso reseller, o nessuno.

Il reseller è la riga di `anagrafiche.resellers` che il billing account nomina con `reseller_id`, cioè il
rivenditore presso un'azienda: «lo stesso reseller» è la stessa riga, non lo stesso soggetto.

---

### ⭐ Perché una famiglia ha un reseller solo

La fattura va al padre, e la chiave della fattura porta il reseller del padre. Un figlio con un altro reseller
finirebbe sulla fattura del padre col reseller sbagliato. Lo stesso cliente portato da un altro reseller ha un
billing account suo, senza padre.

---

### I due versi

Il guard confronta il billing account col suo padre e poi coi suoi figli. Il verso dei figli è quello che si
dimentica: senza, il padre potrebbe cambiare reseller e lasciare i figli col vecchio. «Nessun reseller» è un
valore come gli altri: un padre senza reseller e un figlio con uno sono una famiglia mista.

Il trigger scatta a istruzione finita, sulla nascita e sul cambio del padre o del reseller. Padre e figli
cambiati nella stessa istruzione si giudicano già allineati, ed è così che lavora
`anagrafiche.fn_assegna_reseller_billing_account`.

La funzione è `SECURITY DEFINER`: un figlio o un padre che chi scrive non vede sotto la RLS conta lo stesso, e
così il reseller, che è sotto la row level security della sua azienda.

---

### Le due funzioni di servizio

* `anagrafiche.fn_reseller_del_billing_account` dà il reseller di un billing account, o `NULL` se non ne ha o se il
  billing account non esiste. La chiama il trigger che dà al figlio il reseller del padre. È `SECURITY DEFINER`: il
  figlio eredita il reseller anche da un padre che chi scrive non vede.
* `anagrafiche.fn_codice_reseller_o_nessuno` dà il testo per la frase del rifiuto: il codice del reseller, «nessuno»
  se manca, il suo id se la riga non si vede. Non solleva errori. La chiama questo guard, che è `SECURITY DEFINER` e
  vede tutte le righe; chiamata da altri legge col perimetro di chi chiama.

---

### Codici errore

* `E_ALBERO_RESELLER_MISTO` — padre e figlio con reseller diversi. La frase nomina i due billing account e i due
  reseller, o «nessuno».

---

### Test

* `db/pgtap/anagrafiche/test-reseller-billing-account-v1.sql` — il figlio nuovo con un altro reseller, il figlio e
  il padre che cambiano da soli.

---

### Note di migrazione

* 2026-12-19 — confronta la riga del reseller (`reseller_id`) al posto del ruolo del rivenditore: il reseller
  diventa una riga per azienda.

---

{% include-markdown "signature-core.md" %}
