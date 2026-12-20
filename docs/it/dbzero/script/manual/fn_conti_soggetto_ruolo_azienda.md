## 📘 Documentazione Concettuale – Funzione `script.fn_conti_soggetto_ruolo_azienda`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — i conti del soggetto-ruolo
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — la veste `CLIENTE`, che chiede un conto con la sua azienda
>
> Approfondimento funzioni:
>
> * [script.fn_get_ba_emittente_sr_id_installazione](/dbzero/script/funzioni/fn_get_ba_emittente_sr_id_installazione) — l'azienda di un conto
> * [anagrafiche.trgfn_identita_digitali_guard_conto_azienda](/dbzero/anagrafiche/funzioni/trgfn_identita_digitali_guard_conto_azienda) — la veste `CLIENTE` ha un conto con la sua azienda
> * [anagrafiche.trgfn_efba_guard_vesti_accese_conto](/dbzero/anagrafiche/funzioni/trgfn_efba_guard_vesti_accese_conto) — un conto che cambia azienda non lascia una veste senza conti
> * [script.fn_get_identita_ba_perimetro](/dbzero/script/funzioni/fn_get_identita_ba_perimetro) — il perimetro della veste `CLIENTE`

---

### 🎯 Scopo Principale

Restituisce i conti (billing account) che un soggetto-ruolo ha con un'azienda, in ordine di id. È la sede unica della
domanda «questo cliente ha un conto con questa azienda?».

---

### La risposta

* L'elenco degli id dei conti del soggetto-ruolo la cui azienda è quella passata.
* Un elenco vuoto se non ce ne sono, o se manca uno dei due argomenti: mai un errore.

L'azienda di un conto la dice `script.fn_get_ba_emittente_sr_id_installazione`: il collegamento del conto con la sua
azienda, indipendentemente da chi agisce.

---

### Chi la usa

* il controllo della veste `CLIENTE`: un'identità digitale che entra come cliente di un'azienda deve avere almeno un
  conto con quell'azienda;
* il controllo sul conto che cambia azienda: sull'azienda di prima non resta una veste `CLIENTE` accesa senza conti;
* il perimetro della veste `CLIENTE`, cioè i conti che quel cliente vede.

---

### ⭐ Gira da proprietario e rende solo gli id

I due controlli devono contare i conti anche quando chi scrive non li vede tutti. La funzione gira quindi da
proprietario, senza la row security di chi chiama, e per questo rende soltanto gli id, nessun altro dato del conto.

---

### Test

* `db/pgtap/anagrafiche/test-veste-cliente-conto-che-cambia-v1.sql` — il conto che cambia azienda e la veste che resta
  senza conti.

---

{% include-markdown "signature-core.md" %}
