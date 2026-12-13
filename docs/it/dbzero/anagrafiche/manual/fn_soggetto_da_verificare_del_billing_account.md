## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_soggetto_da_verificare_del_billing_account`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il conto da cui si parte
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — il segno `da_verificare`
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_soggetto_da_verificare_del_billing_account_visibile](/dbzero/anagrafiche/funzioni/fn_soggetto_da_verificare_del_billing_account_visibile) — il corpo della regola
> * [script.fn_check_fattura_emettibile](/dbzero/script/funzioni/fn_check_fattura_emettibile) — il freno della fattura
> * [shop.trgfn_ricevute_guard_soggetto_da_verificare](/dbzero/shop/funzioni/trgfn_ricevute_guard_soggetto_da_verificare) — il freno della ricevuta
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — «Il soggetto da verificare»

---

### 🎯 Scopo Principale

`anagrafiche.fn_soggetto_da_verificare_del_billing_account` risponde il soggetto di un billing account se porta il
segno `da_verificare`, `NULL` altrimenti. È la porta della regola per i freni dei documenti fiscali.

---

### La porta del nucleo

La funzione non ha una regola sua: chiama il nucleo,
`anagrafiche.fn_soggetto_da_verificare_del_billing_account_visibile`, e da `SECURITY DEFINER` lo fa leggere come
il proprietario. Un freno deve vedere anche il billing account che chi scrive non ha nel perimetro: se non lo
vedesse risponderebbe `NULL`, e il documento passerebbe. Risponde solo l'id del soggetto, e niente del conto.

Il nome del soggetto, per la frase dell'errore, lo legge il freno.

`NULL` vuol dire niente da fermare: il soggetto è verificato, il billing account non c'è, o l'id è `NULL`. La
funzione non solleva.

---

### Chi la chiama

* `script.fn_check_fattura_emettibile`, primo motivo della fattura che non si emette;
* `shop.trgfn_ricevute_guard_soggetto_da_verificare`, alla nascita della ricevuta.

Il cruscotto dell'emissione non passa di qui: chiama il nucleo, e resta nella catena della row level security.

---

### Codici errore

Nessuno: risponde un id o `NULL`.

---

### Test

* `db/pgtap/anagrafiche/test-soggetto-da-verificare-v1.sql` (3, 3-bis, 6, 12-bis, 16) — la porta è `STABLE` e
  `SECURITY DEFINER` e chiama il nucleo; col segno acceso rende il soggetto; per l'operatore dell'altra azienda
  il nucleo tace e la porta no; dopo la verifica non frena.

---

### Note di migrazione

* 2026-12-08 — il corpo passa al nucleo `SECURITY INVOKER`, e questa funzione ne diventa la porta.

---

{% include-markdown "it/dbzero/anagrafiche/_soggetto-da-verificare.md" %}

---

{% include-markdown "signature-core.md" %}
