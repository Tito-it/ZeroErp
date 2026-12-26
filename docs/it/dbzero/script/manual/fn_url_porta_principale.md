## 📘 Documentazione Concettuale – Funzione `script.fn_url_porta_principale`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali_porte](/dbzero/anagrafiche/tabelle/emittenti_fiscali_porte) — le porte, una sola principale per azienda
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_invita_veste](/dbzero/anagrafiche/funzioni/fn_invita_veste) — l'invito, che senza porta principale non parte
> * [anagrafiche.fn_togli_revoca_veste](/dbzero/anagrafiche/funzioni/fn_togli_revoca_veste) — il nuovo invito dopo una revoca
> * [script.fn_porta_dell_indirizzo](/dbzero/script/funzioni/fn_porta_dell_indirizzo) — la porta di una richiesta, per i link che nascono da lì
>
> Guide:
>
> * [Gli Emittenti Fiscali](/guide/emittenti-fiscali) — le porte: da dove entrano i clienti dell'azienda

---

### 🎯 Scopo Principale

Rende l'url pubblico della porta principale di un'azienda: da lì partono i link ai clienti che non nascono da una
richiesta, come l'invito di una veste `CLIENTE`.

---

### ⛔ Senza porta principale, nessun link

Un link altrove porterebbe il cliente dove la sua veste non si apre. Un'azienda senza porta principale riceve
`E_AZIENDA_SENZA_PORTA`, col codice dell'azienda nel messaggio. La principale è sempre accesa: un controllo della
tabella lo pretende, e spegnerla le toglie il titolo.

---

### Chi la chiama

Il backend, per comporre il link, e i verbi dell'invito (`anagrafiche.fn_invita_veste`,
`anagrafiche.fn_togli_revoca_veste`), che senza porta principale non partono. I link che nascono da una richiesta,
come il reset della password, partono invece dalla porta della richiesta (`script.fn_porta_dell_indirizzo`).

---

### Codici errore

* `E_AZIENDA_SENZA_PORTA` — l'azienda non ha una porta principale.
* `E_SCRIPT_CHIAMATA_NON_VALIDA` — azienda non indicata.

---

### Test

* `db/pgtap/anagrafiche/test-porte-url-principale-v1.sql` — il link è l'url della principale, e segue il titolo
  quando si sposta; spenta la principale il link manca; un'azienda senza porte e l'azienda non indicata; l'invito di
  una veste `CLIENTE` su un'azienda senza principale non parte, quello del fornitore sì.

---

{% include-markdown "it/dbzero/anagrafiche/_porte-azienda.md" %}

---

{% include-markdown "signature-core.md" %}
