## 📘 Documentazione Concettuale – Funzione `script.fn_check_ultimo_super_admin_attivo`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_identita_super_admin_senza_scadenza](/dbzero/script/funzioni/fn_identita_super_admin_senza_scadenza) — la regola per una veste
> * [script.fn_check_almeno_un_super_admin_attivo](/dbzero/script/funzioni/fn_check_almeno_un_super_admin_attivo) — la stessa domanda per il sistema, chiesta dai guard
> * [script.fn_get_operatore_detail](/dbzero/script/funzioni/fn_get_operatore_detail) — il drawer dell'operatore, che ne ricava le capability
> * [script.fn_check_credenziale_bloccabile](/dbzero/script/funzioni/fn_check_credenziale_bloccabile) — il blocco della credenziale
>
> Guide:
>
> * [Architettura dei permessi e delle autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — l'anti-lockout del super admin

---

### 🎯 Scopo Principale

Dice se un utente è **l'ultimo SUPER_ADMIN senza scadenza** del sistema: togliergli la garanzia lascerebbe il sistema senza un amministratore che entra oggi e domani.

È la stessa domanda dell'anti-lockout, vista da un utente: serve alle schermate per spegnere in anticipo il pulsante che il guard rifiuterebbe.

---

### La stessa regola dei guard, dallo stesso building block

«SUPER_ADMIN» qui vuol dire **senza scadenza**, come per [fn_check_almeno_un_super_admin_attivo](/dbzero/script/funzioni/fn_check_almeno_un_super_admin_attivo): la regola per una veste la scrive [fn_identita_super_admin_senza_scadenza](/dbzero/script/funzioni/fn_identita_super_admin_senza_scadenza), e la funzione la chiede due volte: per l'utente in esame, e per «nessun altro utente».

La risposta è sì solo se l'utente ha una veste che soddisfa la regola e nessun altro utente ne ha una. In ogni altro caso è no: utente nullo, utente che non è SUPER_ADMIN, utente che non è l'unico.

Un amministratore che ha **già** una data di fine non è «senza scadenza»: spegnerlo non riduce la garanzia, e qui la risposta è no, quindi il drawer lo lascia spegnere.

---

### Chi la chiede

* Il drawer dell'operatore, per le capability di disattivazione e di revoca del profilo `SUPER_ADMIN`: un utente che è l'ultimo non si può spegnere né degradare.
* Il blocco della credenziale, per sapere se la credenziale si può bloccare.
* Lo scope delle aziende dell'operatore, in lettura e in scrittura, per la stessa ragione.

⚠️ Le capability sono un'**anteprima** della decisione dei guard, non una garanzia: fra la lettura del drawer e la scrittura un'altra sessione può cambiare lo stato, e il guard può comunque rifiutare con `E_PROFILO_ULTIMO_SUPER_ADMIN`. Il client gestisce quel codice anche quando la capability diceva sì.

---

### Che cosa non fa

* Non solleva errori: il rifiuto è dei guard dell'anti-lockout.
* Non legge la veste di sessione: la risposta vale in qualunque sessione.

---

### Test

`db/pgtap/script/test-fn-check-ultimo-super-admin-attivo.sql` (i casi della regola), `db/pgtap/anagrafiche/test-super-admin-senza-scadenza-v1.sql` (l'amministratore con una data di fine) e `db/pgtap/config/test-credenziale-blocco-admin-v1.sql` (la credenziale bloccata).

---

### Note di migrazione

* 2026-04-29 — nasce per le capability del drawer dell'operatore, come vista per utente del guard globale dell'anti-lockout.
* 2026-10-07 — la definizione diventa «senza scadenza» e si legge dallo stesso building block della funzione globale; prima le due funzioni avevano ognuna il suo blocco di filtri, e non coincidevano (questa guardava la finestra delle date, l'altra no).

---

{% include-markdown "signature-core.md" %}
