## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_utility_aperte_iscrizione`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali_utilities](/dbzero/anagrafiche/tabelle/emittenti_fiscali_utilities) — le utility dell'azienda, e quali apre
> * [config.utilities](/dbzero/config/tabelle/utilities) — il codice e la descrizione dell'utility
>
> Approfondimento funzioni:
>
> * [script.fn_porta_dell_indirizzo](/dbzero/script/funzioni/fn_porta_dell_indirizzo) — l'azienda della porta, che si chiede prima
> * [anagrafiche.fn_registra_iscrizione](/dbzero/anagrafiche/funzioni/fn_registra_iscrizione) — la domanda, che sceglie fra queste
> * [anagrafiche.trgfn_emittenti_fiscali_utilities_guard_aperta_senza_pdp](/dbzero/anagrafiche/funzioni/trgfn_emittenti_fiscali_utilities_guard_aperta_senza_pdp) — perché nessuna chiede il PDP
>
> Guide:
>
> * [Gli Emittenti Fiscali](/guide/emittenti-fiscali) — le utilities aperte all'iscrizione

---

### 🎯 Scopo Principale

`anagrafiche.fn_utility_aperte_iscrizione` elenca le utility che un'azienda apre a chi si iscrive da sé dalle sue
porte, in ordine di descrizione. Nessuna riga vuol dire iscrizione chiusa; una sola è l'utility del conto, senza
scelta.

L'applicazione la esegue per nome: la chiama il modulo d'iscrizione, prima che la domanda esista.

---

### Una lettura sola, per il modulo e per la domanda

La legge il modulo della porta, per proporre le utility prima che si scriva la domanda, e la legge il verbo della
domanda, per giudicare quella scelta. Così il modulo non propone un'utility che la domanda rifiuterebbe. Gira coi
diritti di chi la chiama, e si chiama anche da una sessione senza utente, come il modulo d'iscrizione: le utility
di un'azienda non sono un dato del cliente.

Nessuna utility dell'elenco chiede il PDP: lo garantiscono i guard sulla riga dell'azienda e sul catalogo delle
utility, non questa funzione.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — l'azienda manca o non è un identificativo positivo.

---

### Test

* `db/pgtap/anagrafiche/test-utility-aperte-iscrizione-v1.sql` (3-6, 11) — `STABLE` e con i diritti di chi chiama;
  un'azienda nuova non ne apre nessuna; aperta un'utility, l'azienda rende solo quella e l'altra azienda resta
  chiusa; l'azienda mancante è rifiutata.
* `db/pgtap/anagrafiche/test-iscrizione-v1.sql` (6-8) — la domanda con nessuna utility aperta, con una non aperta, con
  due aperte e nessuna scelta.
* `db/pgtap/anagrafiche/test-funzioni-interne-riservate-v1.sql` (11) — l'applicazione la esegue,
  `PUBLIC` no.

---

### Note di migrazione

* 2026-12-04 — nasce, con la colonna `aperta_iscrizione` e i due guard del PDP.
* 2026-12-14 — riservata al proprietario: l'applicazione non la esegue (`brief-db-revisione-anagrafiche-fix`).
* 2026-12-15 — torna dell'applicazione: il modulo d'iscrizione la legge per nome (`brief-db-revisione-anagrafiche-fix`).

---

{% include-markdown "it/dbzero/anagrafiche/_iscrizione.md" %}

---

{% include-markdown "signature-core.md" %}
