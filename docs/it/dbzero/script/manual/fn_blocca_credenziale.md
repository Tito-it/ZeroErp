## 📘 Documentazione Concettuale – Funzione `script.fn_blocca_credenziale`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.credenziali](/dbzero/config/tabelle/credenziali) — dove si scrivono chi, quando e perché
>
> Approfondimento funzioni:
>
> * [script.fn_sblocca_credenziale](/dbzero/script/funzioni/fn_sblocca_credenziale) — il gesto contrario
> * [script.fn_check_credenziale_bloccabile](/dbzero/script/funzioni/fn_check_credenziale_bloccabile) — i motivi per cui non si può bloccare
> * [script.fn_guard_super_admin](/dbzero/script/funzioni/fn_guard_super_admin) — chi può farlo
> * [config.trgfn_credenziali_guard_ultimo_super_admin](/dbzero/config/funzioni/trgfn_credenziali_guard_ultimo_super_admin) — la rete sulla tabella

---

### 🎯 Scopo Principale

Blocca una credenziale per decisione di un amministratore: da quel momento la persona non entra più da nessuna porta (gestionale, portale, shop) e da nessuna macchina.

Le password sbagliate non bloccano mai davvero: frenano chi le prova. Chiudere una credenziale è un **gesto esplicito**,
e porta con sé chi l'ha fatto, quando e perché.

---

### Il blocco ha sempre un autore

* Solo un **SUPER_ADMIN**: è il primo controllo, sull'utente di sessione. Vale anche dalla sessione del migratore: il
  blocco porta sempre chi l'ha deciso.
* Il **motivo è obbligatorio**.
* Bloccare di nuovo una credenziale già bloccata riscrive chi, quando e perché.

---

### Il blocco non scade

Il blocco vale su tutte le porte, non ha una scadenza e il **reset della password non lo toglie**: lo toglie solo
`fn_sblocca_credenziale`. Le sessioni già aperte le chiude il backend.

---

### ⭐ Perché non si può bloccare: la stessa regola del pulsante

I motivi li dà `fn_check_credenziale_bloccabile`, la stessa regola che spegne il pulsante «Blocca accesso». Il verbo la
chiama e solleva il primo motivo:

* ⛔ una **credenziale di sistema** (l'utente di un processo automatico o di un sistema esterno) non si blocca
  dall'applicazione: fermerebbe il suo lavoro senza che il suo pannello lo sappia;
* ⛔ **non si blocca l'ultimo SUPER_ADMIN raggiungibile**, nemmeno se stessi. Due blocchi fatti nello stesso momento li
  ferma il guard sulla tabella.

🚨 **L'emergenza**: una credenziale di sistema compromessa (per esempio la chiave rubata di un sistema esterno) si blocca
**dalla sessione del migratore**, dove il motivo «credenziale di sistema» non vale. L'ultimo SUPER_ADMIN resta protetto
da ogni strada. Lo sblocco di una credenziale di sistema è sempre possibile.

---

### Codici errore

* `E_AUTH_CHIAMATA_NON_VALIDA` — credenziale assente o non positiva.
* `E_CREDENZIALE_MOTIVO_OBBLIGATORIO` — motivo vuoto.
* `E_CREDENZIALE_NON_TROVATA` — l'utente Django non esiste.
* `E_CREDENZIALE_DI_SISTEMA`, `E_PROFILO_ULTIMO_SUPER_ADMIN` — i motivi di `fn_check_credenziale_bloccabile`.
* Gli errori di `fn_guard_super_admin` per chi non è SUPER_ADMIN.

---

### Test

* `test-credenziale-blocco-admin-v1.sql` — blocco, sblocco e convivenza col freno.
* `test-credenziale-di-sistema-v1.sql`, `test-credenziale-di-sistema-migratore-v1.sql`,
  `test-credenziale-di-sistema-ultimo-super-admin-v1.sql` — la credenziale di sistema e l'uscita d'emergenza.
* `test-rubinetto-primo-motivo-v1.sql` — il verbo solleva il primo motivo della check.

---

### Note di migrazione

* 2026-09-25 — nasce: il blocco vero sostituisce il blocco per troppi tentativi.
* 2026-10-03 — chiama la check dei motivi; le credenziali di sistema si bloccano solo dalla sessione del migratore.

---

{% include-markdown "signature-core.md" %}
