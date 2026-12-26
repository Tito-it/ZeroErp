## 📘 Documentazione Concettuale – Funzione `config.fn_email_esito_propaga`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_log](/dbzero/config/tabelle/email_log) — la riga di cui si porta l'esito
> * [config.email_outbox](/dbzero/config/tabelle/email_outbox) — la bozza che aspettava
> * [documenti.documenti_generati_eventi](/dbzero/documenti/tabelle/documenti_generati_eventi) — la storia dei documenti allegati
>
> Approfondimento funzioni:
>
> * [config.fn_email_chiudi_esito](/dbzero/config/funzioni/fn_email_chiudi_esito) — la sola che la chiama, dopo aver scritto l'esito
> * [script.fn_email_esito_finale](/dbzero/script/funzioni/fn_email_esito_finale) — quando un esito è finale
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — chi riprova, e la storia dei documenti
> * [Documenti e Stampe](/guide/documenti-e-stampe) — l'evento `INVIATO_EMAIL`

---

### 🎯 Scopo Principale

Porta l'esito finale di una riga del registro delle mail dove deve arrivare: sulla bozza che lo aspettava e sulla
storia dei documenti stampati che la mail allegava.

---

### Solo a esito finale

Rilegge la riga e lavora solo se il suo esito è finale: spedita, simulata, o fallita a tentativi esauriti. Finché il
processo d'invio ha tentativi da fare, la bozza resta in invio e non succede niente: riprova il processo, non
l'operatore.

Non riceve valori, solo l'id della riga: decide dai fatti scritti, non da ciò che le si dice.

---

### Le conseguenze

**La bozza.** Quella in invio che punta alla riga diventa `SENT` o `SIMULATA` come la mail; se la mail è fallita per
sempre torna `DRAFT`, e allora riprova l'operatore.

**I documenti.** Ogni documento citato dagli allegati della riga riceve un evento `INVIATO_EMAIL`: riuscito se la
mail è partita, avviso se è simulata (non è partita davvero), fallito se è fallita per sempre, col motivo. L'evento
porta il riferimento alla riga del registro. Un evento per documento e per riga: rieseguita non scrive niente.

---

### ⭐ Perché lavora coi diritti del proprietario

Il processo d'invio non vede le bozze, e la storia dei documenti ha la sua row level security. Le conseguenze non
sono una scelta di chi chiama, seguono dall'esito: la porta controlla chi chiama, questa scrive senza altri ingressi.

---

### Test

* `db/pgtap/config/test-email-esito-v1.sql` — la bozza nei tre esiti, gli eventi, il fallimento che verrà
  riprovato, la chiamata ripetuta.

---

{% include-markdown "signature-core.md" %}
