## 📘 Documentazione Concettuale – Funzione `script.fn_azzera_tentativi_credenziale`

> **Ultimo aggiornamento**: 25 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.credenziali](/dbzero/config/tabelle/credenziali) — i fallimenti di fila e il blocco dell'amministratore
> * [config.credenziali_provenienze](/dbzero/config/tabelle/credenziali_provenienze) — il freno per macchina
>
> Approfondimento funzioni:
>
> * [script.fn_registra_tentativo_login](/dbzero/script/funzioni/fn_registra_tentativo_login) — la chiama dopo un accesso riuscito
> * [anagrafiche.fn_conferma_reset_password](/dbzero/anagrafiche/funzioni/fn_conferma_reset_password) — la chiama dopo un reset riuscito
> * [script.fn_sblocca_credenziale](/dbzero/script/funzioni/fn_sblocca_credenziale) — l'unica che toglie il blocco dell'amministratore

---

### 🎯 Scopo Principale

Azzera i tentativi sbagliati di una credenziale: i fallimenti di fila sempre, il freno della sola macchina da cui si è entrati oppure di tutte le macchine.

---

### Due chiamanti, una regola

| Chi la chiama | Come | Che cosa azzera |
| --- | --- | --- |
| l'**accesso riuscito**, dentro `fn_registra_tentativo_login` | con la provenienza | i fallimenti di fila e il freno della **sola** macchina da cui si è entrati: il freno sulla macchina di chi attacca resta |
| il **reset della password** riuscito, dentro `anagrafiche.fn_conferma_reset_password` | senza provenienza | i fallimenti di fila e il freno di **tutte** le macchine: la password è cambiata, i tentativi sulla vecchia non contano più |

Una credenziale senza riga in `config.credenziali` non ha niente da azzerare: la funzione esce senza errore.

---

### ⛔ Che cosa non tocca

* Il **blocco dell'amministratore**: lo toglie solo `fn_sblocca_credenziale`.
* Il **cambio password obbligatorio**.
* Le **macchine note** (`config.credenziali_provenienze_note`), nemmeno col reset: dimenticarle rimetterebbe in attesa il
  titolare sotto attacco.

---

### ⛔ L'applicazione non la esegue

Non ha guard di permesso, perché login e reset girano prima che esista un utente di sessione. Per questo non ha
EXECUTE per l'applicazione: ci si arriva solo dai due verbi qui sopra. Chiamata da sola, toglierebbe il freno del login
a chiunque.

---

### Codici errore

* `E_AUTH_CHIAMATA_NON_VALIDA` — credenziale assente o non positiva.

---

### Test

* `test-credenziale-blocco-admin-v1.sql` — l'azzeramento non tocca il blocco dell'amministratore.
* `test-token-postura-app-v1.sql` — l'applicazione non ha EXECUTE.

---

### Note di migrazione

* 2026-09-25 — nasce con il freno del login per credenziale.
* 2026-12-11 — riservata ai verbi: il reset passa da `anagrafiche.fn_conferma_reset_password` e il backend non la chiama più.

---

{% include-markdown "signature-core.md" %}
