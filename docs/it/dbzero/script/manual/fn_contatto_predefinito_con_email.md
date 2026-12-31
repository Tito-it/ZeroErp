## 📘 Documentazione Concettuale – Funzione `script.fn_contatto_predefinito_con_email`

> **Ultimo aggiornamento**: 31 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.contatti](/dbzero/anagrafiche/tabelle/contatti) — i contatti che legge
>
> Approfondimento funzioni:
>
> * [script.fn_get_contatto_default](/dbzero/script/funzioni/fn_get_contatto_default) — il predefinito più specifico, anche senza email
> * [shop.fn_invio_lavoro](/dbzero/shop/funzioni/fn_invio_lavoro) — il destinatario delle mail del negozio
> * [anagrafiche.fn_email_azienda](/dbzero/anagrafiche/funzioni/fn_email_azienda) — l'indirizzo di un'azienda
>
> Guide:
>
> * [Gestione dei contatti](/guide/gestione-dei-contatti) — «La lettura: il contatto da usare»

---

### 🎯 Scopo Principale

Fra i contatti predefiniti di un'istanza, di un ruolo e di un soggetto, in quest'ordine, rende il primo **che ha
un'email**: zero o una riga, col contatto e il suo indirizzo. Serve dove una mail parte da sola e nessuno vedrebbe un
campo vuoto.

---

### In che cosa differisce dal predefinito

`script.fn_get_contatto_default` rende il predefinito più specifico, anche se non ha un'email: a video l'operatore vede
il campo vuoto e lo compila. Qui un predefinito senza email **non ferma la ricerca**: si passa al livello sotto.

* Il ruolo e l'istanza sono facoltativi: senza, si guarda il solo livello che resta.
* Un contatto non predefinito non si sceglie mai, anche se ha un'email.
* Legge con gli occhi di chi chiama: chi deve rispondere a tutti la chiama da una funzione che attraversa il
  perimetro, come `anagrafiche.fn_email_azienda`.

---

### Codici errore

* `E_CONTATTI_SOGGETTO_OBBLIGATORIO` — il soggetto manca.

---

### Test

* `db/pgtap/shop/test-negozio-email-azienda-v1.sql` (9-11) — il ruolo senza email non nasconde il soggetto; il ruolo con l'email vince; il soggetto obbligatorio.
* `db/pgtap/shop/test-negozio-invio-mail-v1.sql` (31-35) — istanza, ruolo e soggetto, attraverso il destinatario delle
  mail del negozio.

---

{% include-markdown "signature-core.md" %}
