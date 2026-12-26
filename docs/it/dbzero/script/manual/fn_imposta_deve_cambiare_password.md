## 📘 Documentazione Concettuale – Funzione `script.fn_imposta_deve_cambiare_password`

> **Ultimo aggiornamento**: 25 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.credenziali](/dbzero/config/tabelle/credenziali) — dove sta l'obbligo
>
> Approfondimento funzioni:
>
> * [script.fn_get_deve_cambiare_password](/dbzero/script/funzioni/fn_get_deve_cambiare_password) — chi lo legge
> * [anagrafiche.fn_conferma_reset_password](/dbzero/anagrafiche/funzioni/fn_conferma_reset_password) — lo spegne dopo un reset riuscito

---

### 🎯 Scopo Principale

Accende o spegne l'obbligo di cambiare la password al prossimo accesso di una credenziale; se la credenziale non ha ancora una riga in `config.credenziali`, la crea.

---

### Chi la chiama

* il **reset della password** riuscito, dentro `anagrafiche.fn_conferma_reset_password`, che spegne l'obbligo;
* il backend, quando la persona cambia la password o la sceglie accettando l'invito di una veste: anche lì l'obbligo si
  spegne.

Nessun chiamante la usa per accendere l'obbligo. L'obbligo serve quando la password di una persona la sceglie qualcun
altro, e nell'applicazione quel gesto non c'è: l'utente nuovo la sceglie dal link dell'invito, chi l'ha dimenticata dal
link del reset, chi si iscrive da sé dal link che conferma la sua domanda. Un gesto che impostasse la password di un altro accende l'obbligo
chiamando questa funzione con `true`. Il quadro completo è nella guida
[Risorse umane e accessi](/guide/risorse-umane-e-accessi#cambio-password-obbligatorio).

---

### Nessun guard di permesso

L'applicazione su `config.credenziali` ha solo la lettura: la scrittura passa da qui, coi diritti del proprietario.
La funzione non chiede un permesso, perché i suoi chiamanti girano come amministratore, come la persona stessa o prima
che abbia fatto l'accesso. Scrivere lo stesso valore che c'è già non tocca la riga.

---

### Codici errore

* `E_AUTH_CHIAMATA_NON_VALIDA` — credenziale o valore mancanti, credenziale non positiva.
* `E_CREDENZIALE_NON_TROVATA` — l'utente Django non esiste.

---

### Test

* `test-credenziale-login-v1.sql` — il cambio password obbligatorio.
* `test-token-verbi-v1.sql` — il reset della password lo spegne.

---

### Note di migrazione

* 2026-09-25 — nasce, con l'obbligo spostato dalle vesti alla credenziale.

---

{% include-markdown "signature-core.md" %}
