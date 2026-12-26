## 📘 Documentazione Concettuale – Funzione `script.fn_check_almeno_un_super_admin_attivo`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.profili_accesso_bindings](/dbzero/config/tabelle/profili_accesso_bindings) — i legami da cui parte la ricerca
>
> Approfondimento funzioni:
>
> * [script.fn_identita_super_admin_senza_scadenza](/dbzero/script/funzioni/fn_identita_super_admin_senza_scadenza) — la regola per una veste
> * [script.fn_check_ultimo_super_admin_attivo](/dbzero/script/funzioni/fn_check_ultimo_super_admin_attivo) — la stessa domanda vista da un utente, per il drawer
> * [config.trgfn_profili_accesso_bindings_guard_ultimo_super_admin](/dbzero/config/funzioni/trgfn_profili_accesso_bindings_guard_ultimo_super_admin) — il guard sui legami
> * [anagrafiche.trgfn_identita_digitali_guard_ultimo_super_admin](/dbzero/anagrafiche/funzioni/trgfn_identita_digitali_guard_ultimo_super_admin) — il guard sulla veste
> * [anagrafiche.trgfn_risorse_umane_guard_ultimo_super_admin](/dbzero/anagrafiche/funzioni/trgfn_risorse_umane_guard_ultimo_super_admin) — il guard sul rapporto di lavoro
> * [config.trgfn_credenziali_guard_ultimo_super_admin](/dbzero/config/funzioni/trgfn_credenziali_guard_ultimo_super_admin) — il guard sulla credenziale
>
> Guide:
>
> * [Architettura dei permessi e delle autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — l'anti-lockout del super admin

---

### 🎯 Scopo Principale

Dice se il sistema ha ancora **almeno un SUPER_ADMIN senza scadenza**: un amministratore che può entrare oggi e potrà entrare domani.

È la condizione che i guard dell'anti-lockout chiedono dopo ogni scrittura che potrebbe togliere l'ultimo amministratore: se la risposta è no, la scrittura si annulla.

---

### ⭐ «Senza scadenza», non «attivo»

La regola per una veste la scrive [fn_identita_super_admin_senza_scadenza](/dbzero/script/funzioni/fn_identita_super_admin_senza_scadenza): legame e profilo `SUPER_ADMIN` attivi, veste OPERATORE utilizzabile oggi, nessuna data di fine né sulla veste né sul rapporto di lavoro, credenziale non bloccata. Questa funzione chiede se almeno una veste del sistema la soddisfa.

Non basta «attivo» perché i guard scattano su una **scrittura**, e una data che passa non scrive niente: se tutti gli amministratori avessero una data di fine, il calendario lascerebbe il sistema senza, e nessun guard lo vedrebbe. La garanzia si chiede quindi alla scrittura che **mette** la data di fine.

La ricerca parte dai legami che portano un'identità: è solo una scorciatoia, la regola intera resta nel building block.

---

### Chi la chiede

I guard dell'anti-lockout, uno per ogni tabella la cui scrittura può togliere la garanzia: i legami ai profili, la veste, il rapporto di lavoro e la credenziale. Ognuno la chiede **dopo** la propria modifica, e se la risposta è no rifiuta con `E_PROFILO_ULTIMO_SUPER_ADMIN`.

Il modello completo, con le scritture che lo attraversano e la via d'uscita da un sistema scoperto, sta nel blocco comune [Resta sempre almeno un SUPER_ADMIN che non scade](/dbzero/anagrafiche/_ultimo-super-admin).

---

### Che cosa non fa

* Non solleva errori: è un predicato, il rifiuto è dei guard che la chiamano.
* Non riguarda un utente: lo stato è del sistema. La domanda «questo utente è l'ultimo?», per il drawer, è [fn_check_ultimo_super_admin_attivo](/dbzero/script/funzioni/fn_check_ultimo_super_admin_attivo).
* Non dice se una persona ha il bypass dei permessi: quella è [fn_is_super_admin](/dbzero/script/funzioni/fn_is_super_admin).

---

### Test

`db/pgtap/config/test-profili-accesso-guard-ultimo-super-admin.sql` (legami e veste), `db/pgtap/config/test-credenziale-blocco-admin-v1.sql` (la credenziale bloccata) e `db/pgtap/anagrafiche/test-crea-primo-amministratore-v1.sql` (il sistema scoperto).

---

### Note di migrazione

* 2026-04-19 — nasce come fonte unica della condizione «il sistema ha un amministratore raggiungibile» per i guard sui legami e sulla veste.
* 2026-09-25 — la credenziale bloccata non conta più come amministratore raggiungibile.
* 2026-10-07 — la condizione diventa «senza scadenza», letta da `fn_identita_super_admin_senza_scadenza`; prima bastava il flag `attivo` della veste, e un amministratore già scaduto contava come raggiungibile.

---

{% include-markdown "signature-core.md" %}
