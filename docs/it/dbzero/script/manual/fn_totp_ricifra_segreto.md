## 📘 Documentazione Concettuale – Funzione `script.fn_totp_ricifra_segreto`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.auth_totp_device](/dbzero/config/tabelle/auth_totp_device) — il dispositivo, che tiene il segreto cifrato
>
> Guide:
>
> * [Risorse umane e accessi — Secondo fattore](/guide/risorse-umane-e-accessi#secondo-fattore-di-autenticazione) — il segreto e il telefono

---

### 🎯 Scopo Principale

Tiene leggibile il segreto del secondo fattore quando il backend cambia le chiavi di cifratura.

Il segreto da cui il telefono calcola i codici lo cifra il backend, con le chiavi dei dati cifrati. Quando quelle chiavi si cambiano, un comando del backend riapre ogni segreto con la chiave vecchia e lo richiude con quella nuova: questa funzione è il modo in cui quel comando lo riscrive, perché l'applicazione non può scrivere la tabella direttamente. Senza, il giorno in cui la chiave vecchia viene tolta ogni persona col secondo fattore dovrebbe riconfigurare il telefono.

---

### Sostituisce solo se il segreto è ancora quello letto

Il comando dice quale segreto ha letto e quale vuole scrivere. Se nel frattempo la persona ha riconfigurato o disattivato il dispositivo, la funzione non scrive niente e risponde «no». Non è un errore: il comando lo conta e lo dice. Confronto e scrittura sono una sola operazione.

---

### Non tocca altro

* Vale per un dispositivo in **qualunque** stato, anche da confermare: anche quel segreto deve passare alla chiave nuova.
* Lo stato, l'ultimo codice usato, i codici di recupero e la data dell'ultimo uso restano come sono.
* Nessun utente agisce: la chiama un comando di manutenzione.

---

### ⚠️ Il limite

La funzione lascia al backend sostituire un segreto senza dire chi è. Non gli dà un potere nuovo: il segreto lo può aprire solo il backend, che ha le chiavi, e un backend capace di abusarne decide già chi entra. È lo stesso limite di tutti i verbi del database: il modello protegge da un backend che **sbaglia**, non da uno **manomesso**.

Il confronto col segreto letto protegge dall'errore vero: sovrascrivere un segreto che è cambiato fra la lettura e la scrittura.

---

### Codici errore

* `E_AUTH_CHIAMATA_NON_VALIDA` — credenziale non valida, un segreto vuoto, o il segreto nuovo uguale al vecchio. I segreti non finiscono mai nel registro degli errori, nemmeno cifrati: il contesto porta solo quale condizione è fallita.

---

### Test

* `test-totp-ricifra-segreto-v1.sql` — la sostituzione, il segreto cambiato nel frattempo, il dispositivo da confermare, le colonne che restano come sono.

---

### Note di migrazione

* 2026-10-01 — nasce per la rotazione delle chiavi del backend (brief-db-totp-ricifra-segreto).

---

{% include-markdown "signature-core.md" %}
