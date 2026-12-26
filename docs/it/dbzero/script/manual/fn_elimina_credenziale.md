## 📘 Documentazione Concettuale – Funzione `script.fn_elimina_credenziale`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.credenziali_eliminate](/dbzero/config/tabelle/credenziali_eliminate) — la traccia che resta
>
> Approfondimento viste:
>
> * [dbops.vw_credenziali_da_sanare](/dbzero/dbops/views/vw_credenziali_da_sanare) — il presidio che chiede questo gesto
>
> Approfondimento funzioni:
>
> * [script.fn_check_credenziale_eliminabile](/dbzero/script/funzioni/fn_check_credenziale_eliminabile) — la regola che applica
> * [script.fn_guard_super_admin](/dbzero/script/funzioni/fn_guard_super_admin) — chi può farlo

---

### 🎯 Scopo Principale

Elimina una credenziale che non ha nessuna veste né storia, per decisione di un SUPER_ADMIN, e ne lascia traccia. È il gesto che il presidio delle credenziali da sanare chiede quando una credenziale non entra da nessuna parte.

---

### Come lavora

1. Chi agisce dev'essere **SUPER_ADMIN**: il rifiuto arriva prima di guardare la credenziale.
2. **Ferma la credenziale** per il tempo dell'operazione, prima di chiedere la regola: una veste che nasce nello stesso
   istante o è già scritta, o aspetta e poi fallisce perché la credenziale non c'è più.
3. Chiede a `fn_check_credenziale_eliminabile` se si può eliminare, e se no **rifiuta col primo motivo**.
4. **Scrive la traccia** (quale credenziale, nome, email, chi, quando) e poi la elimina. Le cose che le appartengono
   (stato del login, preferenze, secondo fattore, token, l'etichetta di una credenziale di prova) se ne vanno con lei.

Se la cancellazione si ferma comunque su un vincolo, la funzione rilegge la regola e solleva il suo primo motivo; se la
regola non lo spiega, rilancia l'errore originale, che è la diagnosi giusta di un difetto della check.

---

### ⛔ Che cosa non si elimina

* Una credenziale con **vesti spente**: è una persona disattivata.
* Una credenziale **con una storia**: è un'anomalia da segnalare allo sviluppo, e la storia non si cancella per farla
  passare.

L'applicazione non può cancellare una credenziale in altro modo: questa è l'unica porta.

---

### Codici errore

* `E_AUTH_CHIAMATA_NON_VALIDA` — credenziale assente o non positiva.
* `E_CREDENZIALE_NON_TROVATA` — l'utente Django non esiste.
* `E_CREDENZIALE_CON_VESTI`, `E_CREDENZIALE_STORIA_NON_VERIFICABILE`, `E_CREDENZIALE_CON_STORIA` — il primo motivo della
  check.
* Gli errori di `fn_guard_super_admin` per chi non è SUPER_ADMIN.

---

### Test

* `test-elimina-credenziale-v1.sql` — l'eliminazione di una credenziale senza veste e i rifiuti.
* `test-credenziale-di-prova-fk-v1.sql` — la cascata sulle tabelle che seguono la credenziale.
* `test-credenziali-porta-v1.sql`, `test-app-postura-schema-django-v1.sql` — l'applicazione non cancella da sé.

---

### Note di migrazione

* 2026-10-06 — nasce con l'eliminazione delle credenziali senza veste.

---

{% include-markdown "signature-core.md" %}
