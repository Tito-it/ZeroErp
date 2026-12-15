## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_crea_porta_emittente`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali_porte](/dbzero/anagrafiche/tabelle/emittenti_fiscali_porte) — la porta che apre
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — l'azienda, su cui prende il lucchetto
>
> Approfondimento funzioni:
>
> * [script.fn_guard_super_admin](/dbzero/script/funzioni/fn_guard_super_admin) — il permesso
> * [script.fn_porta_url_canonico](/dbzero/script/funzioni/fn_porta_url_canonico) · [script.fn_porta_indirizzo_canonico](/dbzero/script/funzioni/fn_porta_indirizzo_canonico) — le due forme dell'indirizzo
> * [anagrafiche.fn_chiave_lucchetto_porta_indirizzo](/dbzero/anagrafiche/funzioni/fn_chiave_lucchetto_porta_indirizzo) — il lucchetto dell'indirizzo, in comune coi due verbi
> * [anagrafiche.fn_modifica_porta_emittente](/dbzero/anagrafiche/funzioni/fn_modifica_porta_emittente) — l'altro verbo delle porte
>
> Guide:
>
> * [Gli Emittenti Fiscali](/guide/emittenti-fiscali) — le porte: da dove entrano i clienti dell'azienda

---

### 🎯 Scopo Principale

`anagrafiche.fn_crea_porta_emittente` è il verbo con cui il super admin apre una porta di un'azienda: una porta
accesa, con l'indirizzo pubblico nella sua forma e la chiave del confronto che ne deriva. Rende la porta.

---

### Principale se l'azienda non ne ha una

La porta nasce principale quando l'azienda non ha una principale: la prima porta, o una porta nuova di un'azienda
che ha spento la sua. Il lucchetto sull'azienda fa sì che due aperture insieme non diano il titolo a tutte e due.

---

### Due lucchetti prima di guardare

Prima del controllo dell'occupato il verbo prende il lucchetto sulla riga dell'azienda e, dopo, un lucchetto di
transazione sull'indirizzo nella forma della chiave del confronto
(`anagrafiche.fn_chiave_lucchetto_porta_indirizzo`), lo stesso che prende la modifica. Due aziende che aprono insieme
lo stesso indirizzo si mettono in fila: la seconda aspetta il COMMIT della prima, ne vede la porta e riceve
`E_PORTA_INDIRIZZO_OCCUPATO`.

---

### Che cosa dicono gli altri

Un'azienda spenta la rifiuta il framework dei padri attivi, un'azienda che non c'è la chiave esterna: il verbo non
li ripete.

---

### Codici errore

* `E_PERMESSO_NEGATO` — chi agisce non è il super admin, o non c'è nessuno in sessione.
* `E_SCRIPT_CHIAMATA_NON_VALIDA` — azienda o indirizzo mancanti.
* `E_PORTA_INDIRIZZO_NON_VALIDO` — l'indirizzo non ha la forma di un indirizzo web.
* `E_PORTA_INDIRIZZO_OCCUPATO` — l'indirizzo è già di una porta, accesa o spenta.

---

### Test

* `db/pgtap/anagrafiche/test-porte-emittente-v1.sql` (6-12) — `SECURITY DEFINER` e dell'app; un operatore che
  non è super admin, e una sessione vuota, ricevono il rifiuto del permesso; la porta nasce accesa e nella forma
  canonica; l'indirizzo senza forma; lo stesso indirizzo in un'altra forma per un'altra azienda; la porta spenta che
  tiene il suo indirizzo.
* `db/pgtap/anagrafiche/test-porte-url-principale-v1.sql` (6, 7, 10) — la prima porta nasce principale, la seconda
  no; una porta nuova su un'azienda senza principale nasce principale.
* `db/pgtap/anagrafiche/test-porte-lucchetto-indirizzo-v1.sql` (1, 2, 4, 5) — il lucchetto dell'indirizzo viene dopo
  quello dell'azienda e prima del controllo dell'occupato; prima dell'apertura non è preso, l'apertura lo tiene.

---

### Note di migrazione

* 2026-12-15 — prende il lucchetto dell'indirizzo prima del controllo dell'occupato: due aperture concorrenti dello
  stesso indirizzo ricevono `E_PORTA_INDIRIZZO_OCCUPATO`, non più l'errore dell'indice unico (`23505`).
* 2026-12-04 — scrive l'url pubblico e decide la principale.
* 2026-12-03 — nasce.

---

{% include-markdown "it/dbzero/anagrafiche/_porte-azienda.md" %}

---

{% include-markdown "signature-core.md" %}
