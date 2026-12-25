## 📘 Documentazione Concettuale – Funzione `script.fn_get_contatti`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.contatti](/dbzero/anagrafiche/tabelle/contatti) — i contatti, con il loro contesto (soggetto, ruolo, istanza)
> * [config.tipi_contatti](/dbzero/config/tabelle/tipi_contatti) — il tipo: la funzione dà un contatto per ciascuno
> * [config.unita_organizzative](/dbzero/config/tabelle/unita_organizzative) — il reparto del referente
>
> Approfondimento funzioni:
>
> * [script.fn_get_contatto_default](/dbzero/script/funzioni/fn_get_contatto_default) — il predefinito, scelto fra le righe di questa
> * [config.fn_email_destinatari_proposti](/dbzero/config/funzioni/fn_email_destinatari_proposti) — i destinatari proposti per la mail di un documento, letti da qui
>
> Guide:
>
> * [Gestione dei contatti](/guide/gestione-dei-contatti) — i tre contesti, il predefinito, il reparto

---

### 🎯 Scopo Principale

Per un soggetto, e se servono un ruolo, un'istanza, un tipo e un reparto, restituisce il contatto migliore per ciascun tipo di contatto, scegliendo il contesto più specifico.

Chi ha bisogno dei recapiti di un soggetto in un contesto li chiede qui, e non ricostruisce la cascata.

---

### Vince il contesto più specifico

Un contatto appartiene a uno di tre contesti: l'istanza di un ruolo, il ruolo, il soggetto. La funzione
considera i contatti del soggetto che stanno nel contesto chiesto o sopra di lui: quelli dell'istanza
chiesta, quelli del ruolo chiesto senza istanza, quelli del soggetto. Contatti di altri ruoli o di altre
istanze non entrano mai.

Per ogni tipo di contatto resta una riga sola, scelta in quest'ordine:

1. il contesto più specifico: istanza, poi ruolo, poi soggetto;
2. se è chiesto un reparto, il contatto di quel reparto prima di quello senza reparto;
3. il contatto predefinito prima degli altri;
4. l'id più basso, perché la scelta sia sempre la stessa.

Chi non indica né ruolo né istanza riceve i contatti del soggetto. Un tipo indicato restringe il
risultato a quel tipo.

---

### Il reparto restringe solo se lo si chiede

Senza reparto contano tutti i contatti, anche quelli che un reparto ce l'hanno. Con un reparto contano i
contatti di quel reparto e quelli senza reparto; quelli di un altro reparto restano fuori.

---

### Chi la legge

* `script.fn_get_contatto_default`, che sceglie il predefinito fra le sue righe;
* `config.fn_email_destinatari_proposti`, per proporre i destinatari della mail di un documento;
* il backend del portale, per l'indirizzo di posta da proporre nell'invito.

---

### Codici errore

* `E_CONTATTI_SOGGETTO_OBBLIGATORIO` — il soggetto non è indicato. Il rifiuto arriva prima di leggere un
  dato, col parametro mancante nel contesto dell'errore.
* `E_SOGGETTO_RUOLO_NON_TROVATO` — il ruolo chiesto è di un cliente che chi chiama non vede
  (`script.fn_ruolo_in_perimetro`): mai i contatti del soggetto al posto dei suoi.

---

### Test

* `test-presidi-codici-corpo-leggibile-v1.sql` — la chiamata senza soggetto è rifiutata col suo codice;
* `test-contatto-predefinito-per-contesto-v1.sql` — senza reparto la funzione trova il contatto che ha un
  reparto; con il reparto vince il contatto del reparto;
* `test-contatti-soggetto-cliente.sql` — con il ruolo e il tipo, vince il contatto del ruolo su quello
  del soggetto.

---

### Note di migrazione

* 2026-11-09 — il soggetto obbligatorio lo è davvero. Prima la funzione era scritta in SQL e il controllo
  del soggetto stava in un passo della query che non veniva mai eseguito: senza soggetto restituiva zero
  righe in silenzio, con un codice d'errore già ritirato. Ora rifiuta con
  `E_CONTATTI_SOGGETTO_OBBLIGATORIO`; con un soggetto valido le righe sono le stesse di prima.
* 2026-11-25 — senza reparto contano tutti i contatti: prima il filtro scartava ogni contatto che ha un
  reparto.
* 2026-12-26 — il ruolo fuori perimetro è un errore (`brief-be-fe-db-verifica-sicurezza-2026-12` §6.13).

---

{% include-markdown "signature-core.md" %}
