## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_soggetti_guard_soggetto_contatti`

> **Ultimo aggiornamento**: 13 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — la tabella su cui è montata
> * [anagrafiche.contatti](/dbzero/anagrafiche/tabelle/contatti) — i contatti che conta
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_crea_soggetto_pf](/dbzero/anagrafiche/funzioni/fn_crea_soggetto_pf) — la nascita di una persona fisica, col suo primo contatto
> * [anagrafiche.fn_crea_soggetto_pg](/dbzero/anagrafiche/funzioni/fn_crea_soggetto_pg) — la nascita di una società o di un ente, col suo primo contatto
> * [anagrafiche.trgfn_contatti_guard_soggetto_senza_contatti](/dbzero/anagrafiche/funzioni/trgfn_contatti_guard_soggetto_senza_contatti) — la stessa regola dopo la nascita, sul contatto che se ne va
> * [script.fn_bersaglio_di_riga](/dbzero/script/funzioni/fn_bersaglio_di_riga) — il bersaglio del rifiuto, dal vocabolario dei tipi
>
> Guide:
>
> * [Gestione dei Contatti](/guide/gestione-dei-contatti) — il contatto obbligatorio nel modello dei contatti

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_soggetti_guard_soggetto_contatti` pretende che un soggetto **nasca** con almeno un contatto,
di qualunque contesto: del soggetto, di un ruolo o di un'istanza. Un contatto vale anche senza recapiti: il
processo automatico nasce con un contatto di riferimento senza canali.

---

### Al COMMIT, perché il contatto arriva dopo

È montata su `anagrafiche.soggetti` come constraint trigger differito, sulla sola nascita. Il soggetto si scrive
per primo, perché il contatto lo riferisce; il contatto arriva dopo, nella stessa transazione, e il controllo
aspetta la fine. I verbi di nascita del soggetto creano il suo primo contatto nella stessa chiamata, e il
controllo li trova sempre in regola.

Dopo la nascita la regola la tiene
[trgfn_contatti_guard_soggetto_senza_contatti](/dbzero/anagrafiche/funzioni/trgfn_contatti_guard_soggetto_senza_contatti),
dove un contatto se ne va: una modifica del soggetto non paga un contatto cancellato altrove.

---

### Il rifiuto porta il soggetto

Il rifiuto porta il **bersaglio** `SOGGETTO`, il soggetto che nasce: chi lo vede a video apre il soggetto e ne
corregge i contatti. Il tipo lo dà il vocabolario dei tipi
([script.fn_bersaglio_di_riga](/dbzero/script/funzioni/fn_bersaglio_di_riga) sulla tabella dei soggetti), non il
corpo del guard.

---

### Codici errore

* `E_SOGGETTO_NO_CONTATTI` — al COMMIT, il soggetto che nasce non ha nessun contatto. Bersaglio: il soggetto.

---

### Test

* `db/pgtap/anagrafiche/test-soggetto-no-contatti-bersaglio-v1.sql` (1, 2, 5) — il soggetto senza contatto, col
  suo bersaglio: il solo vincolo dei contatti si rende immediato, e la madre del soggetto lo fa parlare.
* `db/pgtap/anagrafiche/test-identita-tecnica.sql` e `db/pgtap/script/test-fn-crea-utente-tecnico.sql`
  dichiarano differiti i vincoli, perché con i vincoli immediati il soggetto che costruiscono è rifiutato prima
  che il suo contatto sia scritto.

---

### Note di migrazione

* 2026-12-01 — il controllo si giudica alla sola nascita, e un contatto vale anche senza recapiti; dopo la nascita
  la regola passa al guard dei contatti (`brief-db-spegnimento-del-soggetto`, D-SP-2).
* 2026-12-13 — il rifiuto porta il bersaglio `SOGGETTO` (`brief-db-accessi-area-clienti-residui`, D-RS-3).

---

{% include-markdown "signature-core.md" %}
