## 📘 Documentazione Concettuale – Trigger function `shop.trgfn_ricevute_guard_soggetto_da_verificare`

> **Ultimo aggiornamento**: 28 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [shop.ricevute](/dbzero/shop/tabelle/ricevute) — la tabella su cui è montato
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — il segno `da_verificare`
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_soggetto_da_verificare_del_billing_account](/dbzero/anagrafiche/funzioni/fn_soggetto_da_verificare_del_billing_account) — la regola, dal conto al soggetto
> * [anagrafiche.fn_verifica_soggetto](/dbzero/anagrafiche/funzioni/fn_verifica_soggetto) — il verbo che spegne il segno
> * [script.fn_check_fattura_emettibile](/dbzero/script/funzioni/fn_check_fattura_emettibile) — lo stesso freno, sulla fattura
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — «Il soggetto da verificare»

---

### 🎯 Scopo Principale

Non lascia nascere una ricevuta sul conto di un soggetto **da verificare**, cioè iscritto da sé e non ancora controllato da un operatore.

---

### Perché alla nascita

La fattura si ferma all'emissione, perché prima è una bozza. La ricevuta non ha una bozza: è emessa quando nasce, e
il freno sta lì.

⚠️ Giudica **solo** la nascita. Una modifica che sposta una ricevuta esistente sul conto di un soggetto da verificare
non la ferma nessuno.

---

### La regola non è qui

Il guard chiede il soggetto a `anagrafiche.fn_soggetto_da_verificare_del_billing_account`, la stessa sede del freno della
fattura. Quella funzione legge come il proprietario, quindi il segno si vede anche quando chi scrive non ha il
conto nel perimetro.

Il nome del cliente, per il messaggio, lo legge invece il guard coi permessi di chi scrive: se non lo vede, al suo
posto esce l'identificativo del soggetto.

---

### Codici errore

* `E_RICEVUTA_SOGGETTO_DA_VERIFICARE` — col nome del cliente. Si risolve verificando il soggetto.

---

### Test

* `db/pgtap/anagrafiche/test-soggetto-da-verificare-v1.sql` (2, 10, 10-bis, 16-bis) — il montaggio, l'ordine dopo il guard del
  canale, il rifiuto di una ricevuta vera, il passaggio dopo la verifica.

---

{% include-markdown "it/dbzero/anagrafiche/_soggetto-da-verificare.md" %}

---

{% include-markdown "signature-core.md" %}
