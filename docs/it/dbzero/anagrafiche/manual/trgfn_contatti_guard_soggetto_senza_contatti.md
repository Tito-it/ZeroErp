## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_contatti_guard_soggetto_senza_contatti`

> **Ultimo aggiornamento**: 13 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.contatti](/dbzero/anagrafiche/tabelle/contatti) — la tabella su cui è montato
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — il soggetto che il contatto lascia
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_soggetti_guard_soggetto_contatti](/dbzero/anagrafiche/funzioni/trgfn_soggetti_guard_soggetto_contatti) — la stessa regola alla nascita del soggetto
> * [anagrafiche.trgfn_contatti_guard_predefinito](/dbzero/anagrafiche/funzioni/trgfn_contatti_guard_predefinito) — chi giudica il predefinito che se ne va
> * [script.fn_bersaglio_di_riga](/dbzero/script/funzioni/fn_bersaglio_di_riga) — il bersaglio del rifiuto, dal vocabolario dei tipi
>
> Guide:
>
> * [Gestione dei contatti](/guide/gestione-dei-contatti) — «Il soggetto ha almeno un contatto»

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_contatti_guard_soggetto_senza_contatti` è il guard di `anagrafiche.contatti` che, al COMMIT,
rifiuta di lasciare un soggetto senza nessun contatto: un soggetto ha sempre almeno un contatto, di qualunque
contesto.

---

### Si giudica dove un contatto se ne va

Il guard guarda il soggetto che il contatto **lascia**: alla cancellazione del contatto, o quando il contatto
passa a un altro soggetto. Una modifica che lascia il contatto sul suo soggetto non si giudica, e nemmeno la
nascita di un contatto, che non toglie niente a nessuno.

È un trigger differito: si giudica al COMMIT, sui contatti che restano. Chi sostituisce l'ultimo contatto ne crea
uno nuovo e cancella il vecchio nella stessa transazione, in qualunque ordine.

Un soggetto che non c'è più non si giudica: è la cancellazione del soggetto, che porta via i suoi contatti in
cascata.

---

### Il lucchetto sul soggetto

Prima di contare, il guard prende la riga del soggetto (`FOR NO KEY UPDATE`). Due transazioni che tolgono
ciascuna l'ultimo contatto di un contesto diverso, viste da sole, lascerebbero ognuna un contatto all'altra; in
fila, la seconda vede la cancellazione della prima e trova il soggetto senza contatti. Lo stesso lucchetto lo
prende chi fa nascere il predefinito di un contesto.

---

### Codici errore

* `E_SOGGETTO_NO_CONTATTI` — il soggetto che il contatto lascia resta senza contatti. Bersaglio: quel soggetto
  (`SOGGETTO`, da [script.fn_bersaglio_di_riga](/dbzero/script/funzioni/fn_bersaglio_di_riga)), perché chi vede
  il rifiuto apre il soggetto e ne corregge i contatti.

---

### Test

* `db/pgtap/anagrafiche/test-spegnimento-soggetto-v1.sql` (5, 11, 14-17) — il lucchetto sul soggetto; il contatto
  del soggetto spento resta modificabile; l'ultimo contatto del contesto del soggetto si cancella se il soggetto
  ne ha altrove; l'ultimo contatto del soggetto non si cancella; si sostituisce nella stessa transazione.
* `db/pgtap/anagrafiche/test-soggetto-no-contatti-bersaglio-v1.sql` (3-5) — l'ultimo contatto cancellato, col
  bersaglio del soggetto che lascia.

---

### Note di migrazione

* 2026-12-01 — nasce con le regole dello spegnimento del soggetto, quando il soggetto smette di puntare il suo
  contatto predefinito (`default_contatto_id`).
* 2026-12-13 — il rifiuto porta il bersaglio `SOGGETTO` (`brief-db-accessi-area-clienti-residui`, D-RS-3).

---

{% include-markdown "it/dbzero/anagrafiche/_soggetto-acceso.md" %}

---

{% include-markdown "it/dbzero/anagrafiche/_contatto-predefinito.md" %}

---

{% include-markdown "signature-core.md" %}
