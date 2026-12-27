## 📘 Documentazione Concettuale – Funzione `script.fn_check_ponte_django_presente`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — la veste, col legame verso la sua credenziale
>
> Approfondimento funzioni:
>
> * [script.fn_check_credenziale_eliminabile](/dbzero/script/funzioni/fn_check_credenziale_eliminabile) — chi ne ha bisogno per rispondere

---

### 🎯 Scopo Principale

Dice se su questo database esistono i legami fra le tabelle di dominio e gli utenti di Django.

---

### ⭐ Perché possono mancare

Le tabelle degli utenti le crea Django, non le migrazioni del database. Le chiavi esterne che le citano nascono in fondo
alla migrazione, solo se quelle tabelle ci sono già. Su un database ricostruito da zero, prima che passi Django, il ponte
non c'è, ed è una situazione normale.

---

### A che cosa serve

Chi elimina una credenziale conta sulle chiavi esterne per sapere se ha lasciato una storia. Senza ponte quelle chiavi
non fermerebbero niente: la risposta giusta è «non lo so», e l'eliminazione si rifiuta.

---

### ⚠️ È una spia, non un censimento

Guarda un legame solo, quello fra la veste e la sua credenziale, e da quello deduce gli altri. Che ci siano tutti o
nessuno lo controlla un test.

---

### Test

* `db/pgtap/config/test-fk-auth-user-ponte-django-v1.sql` — la famiglia dei legami, tutti con la regola decisa.
* `db/pgtap/config/test-elimina-credenziale-v1.sql` — l'eliminazione nei due mondi, col ponte e senza.

---

{% include-markdown "signature-core.md" %}
