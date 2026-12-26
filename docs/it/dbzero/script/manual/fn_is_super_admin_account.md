## 📘 Documentazione Concettuale – Funzione `script.fn_is_super_admin_account`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_is_super_admin](/dbzero/script/funzioni/fn_is_super_admin) — la stessa domanda con il cancello della veste di sessione
> * [script.fn_totp_obbligatorio](/dbzero/script/funzioni/fn_totp_obbligatorio) — l'obbligo del secondo fattore, che la usa da sola
> * [script.fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile) — quando la veste OPERATORE conta
>
> Guide:
>
> * [Architettura dei permessi e delle autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — il bypass del super admin

---

### 🎯 Scopo Principale

Dice se una persona ha il profilo `SUPER_ADMIN` **sulla sua credenziale**, senza guardare da quale porta sta entrando.

---

### La seconda delle due domande

[fn_is_super_admin](/dbzero/script/funzioni/fn_is_super_admin) fa due domande: «la sessione è nel gestionale?» e «la persona è SUPER_ADMIN?». Per i permessi servono tutte e due; per l'obbligo del secondo fattore solo la seconda, perché la password è una sola e vale anche nel portale. Questa funzione è la seconda domanda, da sola.

---

### Conta la veste OPERATORE di una persona, utilizzabile oggi

La credenziale è SUPER_ADMIN se ha un'identità OPERATORE **non tecnica**, utilizzabile oggi secondo [fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile) (veste, rapporto di lavoro e soggetto attivi e nelle loro date), con un legame attivo verso un profilo attivo di tipo `SUPER_ADMIN`. Un amministratore col rapporto chiuso non è più SUPER_ADMIN.

Un'identità tecnica è un processo, non una persona: il privilegio personale non la raggiunge.

---

### Che cosa non fa

Non è la domanda dell'anti-lockout ([fn_check_almeno_un_super_admin_attivo](/dbzero/script/funzioni/fn_check_almeno_un_super_admin_attivo)), che conta tutti gli amministratori raggiungibili e non una credenziale sola.

---

### Test

`db/pgtap/config/test-totp-obbligo-v1.sql` (l'obbligo del secondo fattore anche fuori dal gestionale), `db/pgtap/script/test-fn-veste-utilizzabile-v1.sql` (la veste spenta, scaduta o col rapporto chiuso) e `db/pgtap/anagrafiche/test-vesti-sync-e-guard-v1.sql`.

---

### Note di migrazione

* 2026-09-29 — estratta dal corpo di `fn_is_super_admin`, alla seconda occorrenza della stessa domanda.
* 2026-10-07 — la veste si giudica con `fn_veste_utilizzabile`; prima erano ricopiati qui il flag `attivo` e la finestra della veste, senza il rapporto di lavoro.

---

{% include-markdown "signature-core.md" %}
