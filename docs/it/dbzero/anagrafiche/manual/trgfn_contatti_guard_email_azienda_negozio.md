## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_contatti_guard_email_azienda_negozio`

> **Ultimo aggiornamento**: 31 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.contatti](/dbzero/anagrafiche/tabelle/contatti) — la tabella su cui è montato
> * [anagrafiche.emittenti_fiscali_utilities](/dbzero/anagrafiche/tabelle/emittenti_fiscali_utilities) — `aperta_negozio`, il negozio acceso
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_email_azienda](/dbzero/anagrafiche/funzioni/fn_email_azienda) — l'indirizzo che deve restare
> * [anagrafiche.trgfn_emittenti_fiscali_utilities_guard_negozio_senza_email](/dbzero/anagrafiche/funzioni/trgfn_emittenti_fiscali_utilities_guard_negozio_senza_email) — il verso opposto: il negozio aperto senza email
> * [anagrafiche.trgfn_contatti_guard_soggetto_senza_contatti](/dbzero/anagrafiche/funzioni/trgfn_contatti_guard_soggetto_senza_contatti) — l'altro guard differito dei contatti, con lo stesso lucchetto
> * [script.fn_bersaglio_di_riga](/dbzero/script/funzioni/fn_bersaglio_di_riga) — il bersaglio del rifiuto
>
> Guide:
>
> * [Gestione dei contatti](/guide/gestione-dei-contatti) — «L'email dell'azienda»

---

### 🎯 Scopo Principale

Un'azienda col negozio dell'area clienti aperto non resta senza indirizzo di posta: senza un contatto predefinito con
l'email. Il guard lo controlla al COMMIT.

---

### Che cosa giudica

Il soggetto che il contatto **lascia**, quando cambia qualcosa da cui l'indirizzo dipende: l'email, il segno di
predefinito, il soggetto, il ruolo o l'istanza del contatto, e la sua cancellazione. Una modifica d'altro (il
nominativo, il telefono) non si giudica, e nemmeno la nascita di un contatto.

* Il soggetto che non è un'azienda esce subito.
* L'azienda senza un negozio aperto non si giudica: per togliere l'email si chiude prima il negozio.
* Il soggetto che non c'è più non si giudica: è la sua cancellazione, che porta via i contatti.

È differito: conta lo stato alla fine della transazione. Sostituire l'indirizzo, o passare il segno a un altro
contatto che ha un'email, passa in qualunque ordine.

⚠️ Chi lo fa giudicare a fine istruzione (`SET CONSTRAINTS … IMMEDIATE`, come i pgTAP) vede rifiutato anche il
passaggio del segno a un contatto con l'email: il contatto di prima perde il segno da un trigger, prima che quello
nuovo sia scritto, e in quel momento l'azienda è senza indirizzo. Il passaggio si prova a vincoli differiti.

---

### Il lucchetto sul soggetto

Prima di leggere prende la riga del soggetto (`FOR NO KEY UPDATE`), la stessa del guard che apre il negozio: le due
operazioni, in parallelo, si mettono in fila.

---

### Codici errore

* `E_CONTATTO_EMAIL_AZIENDA_NEGOZIO_APERTO` — l'azienda resterebbe senza email predefinita col negozio aperto. Campo:
  `email`. Bersaglio: il soggetto dell'azienda (`SOGGETTO`).

---

### Test

* `db/pgtap/shop/test-negozio-email-azienda-v1.sql` (2, 12-21, 36-39) — la forma del trigger; cambiare l'indirizzo e togliere quello che non serve passano; togliere
  l'ultimo no; il contatto portato a un altro soggetto no; il non predefinito non basta; tolta e rimessa nella stessa transazione passa; a negozio chiuso si
  toglie; il segno di predefinito passa a un contatto con l'email e non a uno senza; il contatto con l'unica email non si cancella; il lucchetto sul soggetto.

---

{% include-markdown "signature-core.md" %}
