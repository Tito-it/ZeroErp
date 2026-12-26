## 📘 Documentazione Concettuale – Funzione `script.fn_check_operatore_invitabile`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — le vesti OPERATORE della credenziale, che l'invito riaccende
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_emetti_invito_veste](/dbzero/anagrafiche/funzioni/fn_emetti_invito_veste) — il verbo dell'invito, che la chiede prima di emetterlo
> * [script.fn_get_operatore_detail](/dbzero/script/funzioni/fn_get_operatore_detail) — il dettaglio dell'operatore, che ne fa la capability dell'invito
> * [anagrafiche.fn_crea_operatore](/dbzero/anagrafiche/funzioni/fn_crea_operatore) — crea l'operatore con la veste spenta
>
> Guide:
>
> * [Risorse umane e accessi — lo stato della veste](/guide/risorse-umane-e-accessi#lo-stato-della-veste) — la veste che nasce spenta e l'invito che la accende
> * [Linee guida SQL](/linee-guida-sql) §12, le capability — il motivo come codice con la sua chiave di traduzione

---

### 🎯 Scopo Principale

Dice se un operatore può ricevere l'invito che accende la sua veste OPERATORE, e se no perché: restituisce l'esito, il motivo come codice con la sua chiave di traduzione e l'indirizzo email, e non solleva mai.

---

### ⭐ Si invita chi ha la veste spenta

La veste OPERATORE nasce spenta e la accende l'attivazione dell'invito; il reinvito riapre una veste spenta. Quindi si invita chi ha una veste **spenta**, e una veste già accesa si rifiuta: l'accesso c'è già, e per una password dimenticata c'è il reset.

La leggono il backend prima di preparare l'invito, il verbo dell'invito e il dettaglio dell'operatore, che ne fa la capability del pulsante.

---

### Le condizioni, in ordine

Il primo motivo che si incontra vince.

| Condizione | Motivo, se manca |
| --- | --- |
| la credenziale esiste | `UTENTE_NON_TROVATO` |
| la credenziale ha almeno una veste OPERATORE | `SENZA_VESTE_OPERATORE` |
| nessuna veste OPERATORE è già accesa | `VESTE_GIA_ATTIVA` |
| la veste OPERATORE è una sola | `PIU_VESTI_SPENTE` |
| la veste è nelle sue date di validità | `VESTE_FUORI_FINESTRA` |
| la credenziale ha un indirizzo email | `SENZA_EMAIL` |

Ogni motivo porta la sua chiave di traduzione: il testo vive nel frontend, non nella risposta. I motivi non hanno il prefisso degli errori a catalogo: sono motivi, non errori.

---

### ⚠️ Più vesti spente: non si invita

Il modello ammette più vesti OPERATORE spente sulla stessa credenziale (l'unicità vale solo fra le accese). La funzione le guarda tutte insieme invece di prenderne una a caso, e con più di una non invita: l'invito riaccende **una** veste, e niente dice quale. Il verbo dell'invito la rifiuta allo stesso modo, così il pulsante non si offre per un'azione che poi fallisce.

---

### ⛔ Che cosa non conta

* **L'ultimo accesso**: non decide chi si invita.
* **L'utente attivo della credenziale**: è derivato dalle vesti, e con la sola veste spenta è spento per costruzione.

La finestra delle date si guarda da sé, e non col building block della veste utilizzabile: quello chiede anche la veste accesa, e l'invito è proprio per una veste spenta.

---

### Test

`db/pgtap/script/test-fn-check-operatore-invitabile.sql` — ogni motivo, nell'ordine, e l'operatore invitabile.

---

### Note di migrazione

* 2026-09-25 — la regola si rovescia: prima si invitava chi aveva la veste accesa e non era mai entrato; con la veste che nasce spenta, si invita chi ha la veste spenta. Lo stesso giorno nasce il rifiuto delle più vesti spente.
* 2026-09-27 — il motivo diventa un codice con la sua chiave di traduzione; la frase italiana che arrivava tale e quale al frontend si ritira.

---

{% include-markdown "signature-core.md" %}
