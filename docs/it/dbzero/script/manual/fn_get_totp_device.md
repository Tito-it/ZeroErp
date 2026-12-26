## 📘 Documentazione Concettuale – Funzione `script.fn_get_totp_device`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.auth_totp_device](/dbzero/config/tabelle/auth_totp_device) — il dispositivo e il suo ciclo di vita
>
> Approfondimento funzioni:
>
> * [script.fn_totp_obbligatorio](/dbzero/script/funzioni/fn_totp_obbligatorio) — se la persona deve avere un dispositivo
>
> Guide:
>
> * [Risorse umane e accessi — Secondo fattore](/guide/risorse-umane-e-accessi#secondo-fattore-di-autenticazione) — il flusso del secondo fattore

---

### 🎯 Scopo Principale

Restituisce lo stato del dispositivo del secondo fattore di una persona, sempre in una riga, anche quando il dispositivo non c'è.

| Stato | Significa |
| --- | --- |
| `ASSENTE` | mai configurato, o disattivato |
| `DA_CONFERMARE` | configurazione iniziata, primo codice non ancora inserito |
| `ATTIVO` | in uso |

Porta anche il segreto cifrato (lo decifra il backend per verificare i codici), l'ultimo intervallo usato e quanti codici di recupero restano.

---

### È la sola sede del significato della riga assente

Un dispositivo che non c'è non è un errore né un vuoto: è lo stato `ASSENTE`. Chi chiede lo stato lo chiede qui, e non interpreta da sé la riga mancante.

---

### Si legge anche prima del login

La funzione gira coi diritti di chi la chiama, e la tabella del dispositivo non ha controllo per riga: il backend la chiede anche quando la persona ha dato solo la password e non c'è ancora un utente in sessione.

---

### Codici errore

* `E_AUTH_CHIAMATA_NON_VALIDA` — credenziale assente o non valida.

---

### Test

* `test-totp-device-verbi-v1.sql` — lo stato dopo ogni verbo del ciclo di vita.
* `test-rows-una-riga-token-e-totp-v1.sql` — la funzione dichiara che restituisce una riga.

---

### Note di migrazione

* 2026-09-29 — nasce col secondo fattore (brief-db-secondo-fattore-totp).

---

{% include-markdown "signature-core.md" %}
