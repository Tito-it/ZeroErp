## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_natura_e_privato`

> **Ultimo aggiornamento**: 17 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.tipi_soggetto_dettaglio](/dbzero/config/tabelle/tipi_soggetto_dettaglio) — la natura che legge
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — i soggetti che la portano
>
> Approfondimento funzioni:
>
> * [script.fn_totp_obbligatorio](/dbzero/script/funzioni/fn_totp_obbligatorio) · [anagrafiche.fn_esito_conferma_iscrizione](/dbzero/anagrafiche/funzioni/fn_esito_conferma_iscrizione) — chi la usa

---

### 🎯 Scopo Principale

`anagrafiche.fn_natura_e_privato` risponde a una domanda sola: **questa natura è quella di un privato?** È la
definizione unica di «privato»: chi deve distinguere un privato da un'azienda la chiama, e non riscrive la regola.

---

### La regola

Un privato è una **persona fisica** la cui natura **non ammette la partita IVA**. Servono tutte e due le condizioni:

| Natura | Persona fisica | Ammette la partita IVA | È un privato |
| --- | --- | --- | --- |
| Privato | sì | no | **sì** |
| Ditta individuale | sì | sì | no |
| Società | no | sì | no |
| Ente senza partita IVA (per esempio un condominio) | no | no | no |

La funzione legge i campi della natura, non il suo codice: una natura nuova è giudicata con la stessa regola.

---

### ⭐ La natura, non i dati del soggetto

La partita IVA scritta sul soggetto qui non conta: può mancare su una ditta individuale che la deve ancora
completare, e quella resta un'azienda. Chi vuole guardare anche il dato scritto lo fa per conto suo, come
l'iscrizione, che manda all'operatore anche un privato con una partita IVA.

---

### ⛔ Non risponde mai «non so»

Una natura assente o inesistente risponde `false`, mai `NULL`. Chi la usa in un controllo d'accesso la nega («se non
è un privato…»), e un `NULL` negato farebbe sparire il controllo senza un errore. Così il soggetto senza natura è
trattato come un'azienda.

---

### Test

* `db/pgtap/config/test-totp-obbligo-v1.sql` (16-18) — le nature di configurazione, due nature costruite (una persona
  fisica e un ente senza partita IVA), la natura assente e quella inesistente.

---

### Note di migrazione

* 2026-12-17 — nasce (`20261217-27`), dalla regola che era scritta dentro l'iscrizione.

---

{% include-markdown "signature-core.md" %}
