## 📘 Documentazione Concettuale – Funzione `config.fn_email_chiudi_esito`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_log](/dbzero/config/tabelle/email_log) — il registro, dove scrive l'esito
> * [config.email_outbox](/dbzero/config/tabelle/email_outbox) — la bozza, che porta al suo stato
> * [documenti.documenti_generati_eventi](/dbzero/documenti/tabelle/documenti_generati_eventi) — la storia dei documenti che la mail allegava
>
> Approfondimento funzioni:
>
> * [config.fn_chiudi_email_sistema](/dbzero/config/funzioni/fn_chiudi_email_sistema) — la gemella per le mail di sistema
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — la coda, l'esito, la mail di un documento

---

### 🎯 Scopo Principale

Registra l'esito di un tentativo d'invio di una mail d'azienda, e ne porta le conseguenze dove servono: sul registro,
sulla bozza e sulla storia dei documenti stampati che la mail allegava.

---

### Chi la può chiamare

* il processo d'invio, con la sua identità tecnica;
* una persona col permesso `invia_email`.

Lavora coi diritti di chi la chiama: la riga del registro deve essere fra quelle che vede. Una riga che non esiste e
una che non si vede ricevono la stessa risposta.

⛔ Non chiude le mail di sistema: quelle hanno la loro porta, pensata per i percorsi senza utente, e resta l'unica.

---

### Che cosa fa, in ordine

1. Scrive l'esito sul registro, con lo stesso pezzo che usa la porta delle mail di sistema: lo stato, l'errore, un
   tentativo in più, la data d'invio e l'account quando arrivano.
2. Se l'esito è **finale** (riuscita, simulata, o fallita a tentativi esauriti) ne porta le conseguenze. Un
   fallimento che verrà riprovato non tocca né la bozza né i documenti.

---

### Le conseguenze di un esito finale

**Sulla bozza.** La bozza confermata che aspettava quel tentativo diventa `SENT` o `SIMULATA`; se il tentativo è
fallito torna `DRAFT`, perché l'operatore possa correggere e riconfermare.

**Sui documenti.** Per ogni documento stampato che la mail allegava nasce un evento `INVIATO_EMAIL`:

| Esito della mail | Esito dell'evento |
| --- | --- |
| spedita | riuscito |
| simulata | avviso: la mail non è partita davvero |
| fallita, tentativi esauriti | fallito, col motivo |

Un evento per documento e per tentativo: richiamare la funzione non lo raddoppia. L'evento porta il riferimento alla
riga del registro, ed è attribuito a chi ha creato la mail.

---

### Perché le conseguenze girano coi diritti del proprietario

Chi chiude l'esito può essere il processo d'invio, che non apre le bozze, o una persona che la mail la vede ma non
potrebbe scrivere sulla storia di ogni documento. Le conseguenze non sono una scelta di chi chiama: seguono
dall'esito. Per questo la porta controlla chi chiama e che cosa vede, e il pezzo che propaga
(`config.fn_email_esito_propaga`) scrive coi diritti del proprietario, senza altri ingressi.

---

### Codici errore

* `E_EMAIL_LOG_NOT_FOUND` — la riga non esiste, o chi chiama non la vede.
* `E_EMAIL_LOG_DI_SISTEMA` — la riga è una mail di sistema.
* `E_VALIDAZIONE` — lo stato passato non è un esito.
* `E_EMAIL_LOG_ESITO_CHIUSO` — la riga ha già un esito finale: lo solleva il guard del registro.

---

### Test

* `db/pgtap/config/test-email-esito-v1.sql` — chi può, le mail di sistema rifiutate, la bozza nei tre esiti, gli
  eventi sui documenti, il fallimento che verrà riprovato, la chiamata ripetuta.

---

{% include-markdown "signature-core.md" %}
