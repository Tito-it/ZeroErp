## 📘 Documentazione Concettuale – Funzione `script.fn_get_contatto_default`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.contatti](/dbzero/anagrafiche/tabelle/contatti) — i contatti e il segno di predefinito, uno per contesto
>
> Approfondimento funzioni:
>
> * [script.fn_get_contatti](/dbzero/script/funzioni/fn_get_contatti) — i candidati: un contatto per tipo, col contesto più specifico
> * [config.fn_email_destinatari_proposti](/dbzero/config/funzioni/fn_email_destinatari_proposti) — segna il predefinito fra i destinatari proposti della mail di un documento
>
> Guide:
>
> * [Gestione dei contatti](/guide/gestione-dei-contatti) — la regola del predefinito per contesto

---

### 🎯 Scopo Principale

Restituisce il contatto predefinito di un soggetto nel contesto chiesto (ruolo, istanza, tipo, reparto, tutti facoltativi): al più una riga.

Non ha una cascata sua: prende i candidati da `script.fn_get_contatti` con gli stessi parametri e sceglie
fra quelli segnati come predefiniti. Una regola nuova sui contatti si scrive lì, e arriva anche qui.

---

### Fra i predefiniti vince il contesto più specifico

In ogni contesto (soggetto, ruolo, istanza) il predefinito è al più uno, e lo garantisce un indice unico
della tabella. Fra i candidati possono però esserci i predefiniti di contesti diversi, per esempio quello
del soggetto e quello del ruolo: vince il più specifico (istanza, poi ruolo, poi soggetto), anche se è
nato dopo; a parità, l'id più basso.

Chi non indica né ruolo né istanza riceve il predefinito del contesto del soggetto: i contatti dei ruoli
e delle istanze non sono fra i candidati.

---

### Zero righe vuol dire nessun predefinito fra i candidati

Un contesto che ha contatti ha sempre il suo predefinito. Zero righe vuol dire che i contesti letti non
hanno contatti, oppure che il tipo o il reparto indicati hanno lasciato fuori i predefiniti.

La colonna `default_context` dice il livello del contesto in cui il contatto è predefinito; non è una
categoria del contatto.

---

### Chi la legge

* `config.fn_email_destinatari_proposti`, per mettere in testa il destinatario predefinito della mail di
  un documento;
* il backend del portale, per l'indirizzo di posta da proporre nell'invito, quando il contatto del tipo
  principale non ha la mail.

---

### Codici errore

* `E_CONTATTI_SOGGETTO_OBBLIGATORIO` — il soggetto non è indicato. Lo solleva `script.fn_get_contatti`:
  la chiamata senza soggetto non restituisce zero righe, è rifiutata.

---

### Test

* `test-presidi-codici-corpo-leggibile-v1.sql` — senza soggetto la chiamata è rifiutata;
* `test-contatto-predefinito-per-contesto-v1.sql` — vince il predefinito del ruolo, nato dopo quello del
  soggetto;
* `test-contatti-soggetto-cliente.sql` — il predefinito del ruolo con ruolo e tipo, quello del soggetto
  senza ruolo.

---

{% include-markdown "signature-core.md" %}
