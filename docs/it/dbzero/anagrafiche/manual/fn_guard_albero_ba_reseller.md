## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_guard_albero_ba_reseller`

> **Ultimo aggiornamento**: 18 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — l'albero che il guard giudica
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_billing_account_guard_albero_reseller](/dbzero/anagrafiche/funzioni/trgfn_billing_account_guard_albero_reseller) — il trigger che la chiama
> * [anagrafiche.trgfn_billing_account_reseller_dal_padre](/dbzero/anagrafiche/funzioni/trgfn_billing_account_reseller_dal_padre) — il figlio nato senza reseller prende quello del padre
> * [anagrafiche.fn_guard_albero_ba_emittente](/dbzero/anagrafiche/funzioni/fn_guard_albero_ba_emittente) — il guard gemello sull'azienda
> * [anagrafiche.fn_assegna_reseller_billing_account](/dbzero/anagrafiche/funzioni/fn_assegna_reseller_billing_account) — il verbo che cambia la famiglia intera
>
> Guide:
>
> * [Generazione di un cliente](/guide/generazione-cliente) — il reseller del cliente

---

### 🎯 Scopo Principale

Rifiuta un albero di billing account con due reseller: padre e figli hanno lo stesso reseller, o nessuno.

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

La funzione è `SECURITY DEFINER`: un figlio o un padre che chi scrive non vede sotto la RLS conta lo stesso.

---

### Codici errore

* `E_ALBERO_RESELLER_MISTO` — padre e figlio con reseller diversi. La frase nomina i due billing account e i due
  reseller, o «nessuno».

---

### Test

* `db/pgtap/anagrafiche/test-reseller-billing-account-v1.sql` — il figlio nuovo con un altro reseller, il figlio e
  il padre che cambiano da soli.

---

{% include-markdown "signature-core.md" %}
