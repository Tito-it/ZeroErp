## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_guard_gestione_veste`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — le vesti che protegge
>
> Approfondimento funzioni:
>
> * [script.fn_guard_livello](/dbzero/script/funzioni/fn_guard_livello) — il livello sull'oggetto
> * [script.fn_scope_ef_whitelist_via_sr](/dbzero/script/funzioni/fn_scope_ef_whitelist_via_sr) — l'azienda nel perimetro
> * [script.fn_guard_super_admin](/dbzero/script/funzioni/fn_guard_super_admin) — la veste dell'operatore
> * [anagrafiche.fn_invita_veste](/dbzero/anagrafiche/funzioni/fn_invita_veste) — l'invito
> * [anagrafiche.fn_revoca_veste](/dbzero/anagrafiche/funzioni/fn_revoca_veste) — la revoca
> * [anagrafiche.fn_togli_revoca_veste](/dbzero/anagrafiche/funzioni/fn_togli_revoca_veste) — il nuovo invito
> * [anagrafiche.fn_segna_invito_inviato](/dbzero/anagrafiche/funzioni/fn_segna_invito_inviato) — l'invito spedito
>
> Guide:
>
> * [Architettura permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — il permesso sulla veste guarda l'azienda
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — la revoca

---

### 🎯 Scopo Principale

`anagrafiche.fn_guard_gestione_veste` dice se chi agisce può gestire una veste di un certo tipo su una certa
azienda: invitarla, emetterne il link, segnarne l'invito spedito, revocarla, toglierne la revoca. Se non può,
solleva l'errore; se può, non dice niente.

È **riservata al proprietario**: l'applicazione non la esegue per nome, e ci arriva solo attraverso i verbi della veste: l'invito, la revoca, il segno dell'invito inviato e la revoca tolta.

---

### Un guard per tutti i verbi della veste

I verbi che gestiscono la veste di un'altra persona chiedono il permesso qui, e non ciascuno a modo suo: la regola
per tipo di veste e per azienda sta in un posto solo. L'utente lo legge dalla sessione chi chiama; il guard gira
coi suoi diritti, dentro verbi che girano come proprietario.

---

### Codici errore

* `E_PERMESSO_NEGATO` — manca il livello, manca il SUPER_ADMIN, o manca l'utente.
* `E_SCOPE_EMITTENTE` — l'azienda della veste `CLIENTE` è fuori dal perimetro di chi agisce; il messaggio nomina il
  codice dell'azienda.
* `E_SCRIPT_CHIAMATA_NON_VALIDA` — manca il tipo di veste, o l'azienda di una veste `CLIENTE`.

---

### Test

* `db/pgtap/anagrafiche/test-veste-guard-per-azienda-v1.sql` — l'azienda della veste nei tre verbi (revoca, invito
  spedito, nuovo invito), la quaterna, il SUPER_ADMIN con e senza azienda di lavoro, il livello, il fornitore senza
  azienda, l'utente mancante.
* `db/pgtap/anagrafiche/test-veste-accensione-invito-fixture-v1.sql` (11-14) — il permesso sull'invito spedito.
* `db/pgtap/rls/test-rls-vesti-scope-emittente-v1.sql` (14, 15) — l'operatore di un'azienda revoca la veste su
  quell'azienda.
* `db/pgtap/anagrafiche/test-funzioni-interne-riservate-v1.sql` — né l'applicazione né `PUBLIC` la eseguono.

---

{% include-markdown "it/dbzero/anagrafiche/_veste-esterna.md" %}

---

{% include-markdown "signature-core.md" %}
