## 📘 Documentazione Concettuale – Funzione `script.fn_is_super_admin`

> **Ultimo aggiornamento**: 24 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.profili_accesso](/dbzero/config/tabelle/profili_accesso) — il profilo di tipo `SUPER_ADMIN`
> * [config.profili_accesso_bindings](/dbzero/config/tabelle/profili_accesso_bindings) — il legame fra l'identità e il profilo
>
> Approfondimento funzioni:
>
> * [script.fn_is_super_admin_account](/dbzero/script/funzioni/fn_is_super_admin_account) — la seconda domanda: la credenziale è SUPER_ADMIN?
> * [script.fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile) — quando la veste OPERATORE conta
> * [script.fn_check_almeno_un_super_admin_attivo](/dbzero/script/funzioni/fn_check_almeno_un_super_admin_attivo) — l'anti-lockout, che non è questa domanda
>
> Guide:
>
> * [Architettura dei permessi e delle autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — il bypass del super admin nella catena dei permessi
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) — le vesti e il contesto della sessione

---

### 🎯 Scopo Principale

Dice se l'utente, **nella sessione in cui sta lavorando**, ha il bypass totale dei permessi: è super admin solo se entra con la veste OPERATORE e la sua credenziale ha un profilo `SUPER_ADMIN` attivo.

È la domanda che fanno la catena dei permessi, i guard dei verbi e le capability ogni volta che devono sapere se il controllo di area, oggetto o azione va saltato.

---

### Due domande: la porta e la persona

La risposta è la somma di due domande.

* **La porta.** Se la sessione dichiara una veste diversa da OPERATORE (portale, shop, client API), la risposta è no, qualunque profilo abbia la persona: il bypass vale solo nel gestionale. Una sessione che non dichiara la veste (un test, una sessione `psql`, un job) passa questo cancello. La domanda la fa [fn_sessione_di_altra_veste](/dbzero/script/funzioni/fn_sessione_di_altra_veste), che legge la veste dalla sua sede: una veste scritta nella sessione con un valore che non esiste è un errore (`E_SCRIPT_CHIAMATA_NON_VALIDA`), non un «no».
* **La persona.** La domanda sulla credenziale la fa [fn_is_super_admin_account](/dbzero/script/funzioni/fn_is_super_admin_account): identità OPERATORE di una persona, utilizzabile oggi, con un legame attivo verso un profilo attivo di tipo `SUPER_ADMIN`.

La seconda domanda vive da sola perché la chiede anche l'obbligo del secondo fattore, che vale su tutte le porte: la password è una sola, anche quando dal portale il bypass non si accende.

---

### ⭐ Il profilo si riconosce dal tipo

Il profilo si riconosce dal suo **tipo**, non da un id: un secondo profilo di tipo `SUPER_ADMIN` varrebbe come il primo, senza toccare la funzione.

Un legame `SUPER_ADMIN` su un'identità che non è OPERATORE, o su un'identità tecnica, non può nascere: lo rifiuta il guard di coerenza dei legami. La funzione comunque guarda solo la veste OPERATORE di una persona.

---

### Che cosa non fa

* Non dice quanti super admin restano: quella è la domanda dell'anti-lockout, [fn_check_almeno_un_super_admin_attivo](/dbzero/script/funzioni/fn_check_almeno_un_super_admin_attivo).
* Non legge l'utente dalla sessione: lo riceve. Chi lavora dentro una policy lo prende dalla sede dell'utente di sessione, `fn_utente_di_sessione`.
* Un utente nullo, o senza identità, non è super admin: la risposta è no, senza errori.

---

### Test

`db/pgtap/script/test-permessi-funzioni-risoluzione.sql` (il bypass nella catena dei permessi) e `db/pgtap/config/test-totp-obbligo-v1.sql` (la differenza fra le due domande: veste di sessione e credenziale).

---

### Note di migrazione

* 2026-04-19 — prende il posto della colonna `ruolo_sistema = 'ADMIN'` del ponte fra risorse umane e utenti; il tipo `config.ruolo_sistema` e il suo involucro si ritirano il 2026-04-29.
* 2026-04-21 — diventa sensibile alla veste di sessione: fuori dal gestionale risponde no.
* 2026-12-24 — la veste la chiede a `script.fn_sessione_di_altra_veste` invece di leggerla da sé; un valore fuori dall'elenco delle vesti è un errore, prima era un «no» in silenzio (`20261224-26`).
* 2026-09-29 — la domanda sulla credenziale passa in `fn_is_super_admin_account`, perché la chiede anche l'obbligo del secondo fattore.

---

{% include-markdown "signature-core.md" %}
