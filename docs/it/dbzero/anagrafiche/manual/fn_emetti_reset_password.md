## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_emetti_reset_password`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.token_monouso](/dbzero/config/tabelle/token_monouso) — il link di reset
> * [config.tipi_token_monouso](/dbzero/config/tabelle/tipi_token_monouso) — quali tipi il reset spegne
>
> Approfondimento funzioni:
>
> * [config.fn_spegni_token_pendenti](/dbzero/config/funzioni/fn_spegni_token_pendenti) — spegne i link di prima
> * [anagrafiche.fn_reset_del_token](/dbzero/anagrafiche/funzioni/fn_reset_del_token) — il link letto dalla pagina
> * [anagrafiche.fn_conferma_reset_password](/dbzero/anagrafiche/funzioni/fn_conferma_reset_password) — il link usato
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — il reset della password dimenticata
> * [Architettura multi-face auth](/guide/architettura-multi-face-auth) — il recupero della password, per tutte le porte
> * [Architettura permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — i verbi senza guard dei link anonimi

---

### 🎯 Scopo Principale

`anagrafiche.fn_emetti_reset_password` registra il link di reset della password di una credenziale accesa,
spegnendo quelli di prima. Risponde se lo ha registrato.

---

### Sì o no, mai un errore sull'email

Il backend trova la credenziale dell'email, genera il token, e qui passa solo l'hash. Per una credenziale spenta, o
che non c'è, il verbo non scrive niente e risponde no; la persona riceve comunque la risposta di sempre. Gli errori
sono solo della chiamata, non della persona: nessuno impara da qui se un'email ha un accesso.

I token spenti sono quelli ancora pendenti della credenziale di un tipo che `config.tipi_token_monouso` dice spento
dal reset (`spento_dal_reset`): fra i tipi del seed, solo i reset di prima. Gli inviti delle sue vesti restano
validi, e così il token di ogni tipo che non lo dice.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — credenziale mancante o non positiva, hash vuoto, scadenza assente o passata.

---

### Test

* `db/pgtap/config/test-token-verbi-v1.sql` (4-7, 14) — la credenziale accesa riceve il link; il secondo spegne il
  primo; la credenziale spenta o inesistente non lo riceve; gli argomenti; il reset non spegne gli inviti.
* `db/pgtap/config/test-credenziale-login-v1.sql` (13) — un reset completo, dalla richiesta alla conferma, azzera
  tutti i tentativi della credenziale.
* `db/pgtap/anagrafiche/test-reset-spegne-solo-i-suoi-token-v1.sql` — il token di un tipo che il reset non spegne
  resta valido.

---

{% include-markdown "it/dbzero/anagrafiche/_reset-password.md" %}

---

{% include-markdown "signature-core.md" %}
