## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_emittenti_fiscali_utilities_guard_negozio_senza_email`

> **Ultimo aggiornamento**: 31 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali_utilities](/dbzero/anagrafiche/tabelle/emittenti_fiscali_utilities) — la tabella su cui è montato, con `aperta_negozio`
> * [anagrafiche.contatti](/dbzero/anagrafiche/tabelle/contatti) — dove sta l'email dell'azienda
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_email_azienda](/dbzero/anagrafiche/funzioni/fn_email_azienda) — l'indirizzo che chiede
> * [anagrafiche.trgfn_contatti_guard_email_azienda_negozio](/dbzero/anagrafiche/funzioni/trgfn_contatti_guard_email_azienda_negozio) — il verso opposto: l'email tolta a negozio aperto
> * [script.fn_bersaglio_di_riga](/dbzero/script/funzioni/fn_bersaglio_di_riga) — il bersaglio del rifiuto
>
> Guide:
>
> * [Negozio dell'area clienti](/guide/negozio-area-clienti) — «Chi entra, e quando il negozio è aperto»

---

### 🎯 Scopo Principale

Il negozio dell'area clienti si accende (`aperta_negozio`) solo se l'azienda ha un indirizzo di posta: le mail del
negozio partono a suo nome, e il cliente che risponde scrive lì.

---

### Quando giudica

Su ogni scrittura che lascia il negozio **acceso**: la riga che nasce accesa, il segno che si accende, e la modifica
di una riga già accesa. Spegnere il negozio passa sempre, e una riga col negozio spento non si giudica.

---

### Il lucchetto sul soggetto dell'azienda

Prima di leggere l'indirizzo il guard prende la riga del soggetto dell'azienda (`FOR NO KEY UPDATE`). La stessa riga
la prende il guard dei contatti, che ferma il verso opposto. Chi apre il negozio e chi toglie l'email nello stesso
momento si mettono in fila: il secondo vede ciò che ha fatto il primo, ed è rifiutato.

---

### Codici errore

* `E_SHOP_NEGOZIO_SENZA_EMAIL_AZIENDA` — l'azienda non ha un'email fra i suoi contatti predefiniti. Campo:
  `aperta_negozio`. Bersaglio: il soggetto dell'azienda (`SOGGETTO`), dove si aggiunge l'email.

---

### Test

* `db/pgtap/shop/test-negozio-email-azienda-v1.sql` (1, 21-26, 39) — la forma del trigger; il negozio non riapre senza l'email, né alla nascita di una riga; la riga
  spenta passa; con l'email riapre; il lucchetto sul soggetto.

---

{% include-markdown "signature-core.md" %}
