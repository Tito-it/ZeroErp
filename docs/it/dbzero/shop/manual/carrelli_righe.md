## 📘 Documentazione Concettuale – Tabella `shop.carrelli_righe`

> **Ultimo aggiornamento**: 29 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [shop.carrelli](/dbzero/shop/tabelle/carrelli) — il carrello della riga
> * [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — l'articolo: uno per carrello
> * [catalogo.unita_misura](/dbzero/catalogo/tabelle/unita_misura) — l'unità in cui il cliente ha scritto la quantità
> * [config.email_outbox](/dbzero/config/tabelle/email_outbox) — il registro delle mail, per l'avviso al cliente
>
> Approfondimento viste:
>
> * [shop.vw_richieste_prezzo_lista](/dbzero/shop/views/vw_richieste_prezzo_lista) — le richieste di prezzo, per l'operatore
> * [shop.vw_richieste_prezzo_azioni](/dbzero/shop/views/vw_richieste_prezzo_azioni) — che cosa l'operatore può fare su una richiesta
>
> Approfondimento funzioni:
>
> * [shop.fn_carrello_metti](/dbzero/shop/funzioni/fn_carrello_metti) — l'unico verbo che scrive articolo, unità e quantità
> * [shop.fn_carrello_chiedi_prezzo](/dbzero/shop/funzioni/fn_carrello_chiedi_prezzo) — il cliente chiede il prezzo
> * [shop.fn_richiesta_prezzo_rispondi](/dbzero/shop/funzioni/fn_richiesta_prezzo_rispondi) — l'operatore dà il prezzo
> * [shop.fn_richiesta_prezzo_rifiuta](/dbzero/shop/funzioni/fn_richiesta_prezzo_rifiuta) — l'operatore rifiuta
> * [shop.fn_carrello_righe_calcolate](/dbzero/shop/funzioni/fn_carrello_righe_calcolate) — la sede dello stato della riga
> * [shop.trgfn_carrelli_righe_versione](/dbzero/shop/funzioni/trgfn_carrelli_righe_versione) — alza la versione del carrello
>
> Guide:
>
> * [Il negozio dell'area clienti](/guide/negozio-area-clienti) — la riga del carrello e la richiesta del prezzo

---

### 🎯 Scopo Principale

`shop.carrelli_righe` contiene le **righe di un carrello**: una per articolo, con l'unità e la quantità scelte dal
cliente, e con la richiesta del prezzo per l'articolo che non ne ha uno.

---

### ⭐ Lo stato della riga non è una colonna

La riga non dice «pronta» o «in attesa»: dice i fatti (che cosa è stato chiesto, che cosa è stato risposto), e lo stato
si calcola a ogni lettura mettendoli insieme col listino del giorno. La sede del calcolo è una sola,
`shop.fn_carrello_righe_calcolate`, letta dal carrello a video, dalla conferma e dall'operatore.

Conta l'ordine delle domande. Prima si guarda se l'articolo si vede ancora e se il listino dà un prezzo; solo dopo si
guarda la richiesta. Una riga in attesa, con una risposta o rifiutata torna quindi **pronta** da sola il giorno in cui
il listino comincia a dare un prezzo, col prezzo del listino.

---

### La richiesta del prezzo, dall'inizio alla fine

Un articolo senza prezzo per quel cliente si può mettere nel carrello e chiedere. Da lì la riga ha tre esiti possibili,
che si escludono:

* **una risposta**: un prezzo senza IVA per una unità della riga, con l'ultimo giorno in cui vale;
* **un rifiuto**, col motivo, che il cliente legge;
* nessuno dei due, finché l'operatore non decide.

Una risposta oltre la sua data è scaduta: la riga resta senza prezzo, e il cliente può chiederlo di nuovo. La richiesta
nuova cancella la risposta vecchia.

Chi ha risposto o rifiutato resta scritto sulla riga.

---

### ⛔ Dalla richiesta in poi quantità e unità sono ferme

L'operatore risponde per **quella** quantità e **quella** unità. Per questo, da quando il prezzo è chiesto, la riga si
può solo togliere: chi vuole un'altra quantità la toglie, la rimette e chiede di nuovo. Una riga libera che cambia
quantità o unità perde la richiesta che aveva.

La regola la fa valere `shop.fn_carrello_metti`, che è l'unico a scrivere quelle colonne.

---

### L'avviso al cliente

Quando una richiesta riceve una risposta o un rifiuto, il cliente va avvisato per mail. La riga tiene ciò che ne sa il
processo che manda l'avviso: lo stato, la bozza, i tentativi, l'ultimo errore. Queste colonne esistono solo dopo un
esito, e non sono contenuto del carrello: cambiarle non alza la versione.

---

### Chi la scrive e chi la legge

La scrivono solo i verbi del negozio. La visibilità è quella del carrello: l'operatore legge le righe dei carrelli che
vede, il cliente le riceve da `shop.fn_carrello`.

La riga non rende l'articolo «usato», e se l'articolo viene cancellato se ne va con lui.

---

### Codici errore

* `E_SHOP_RIGA_FERMA` — un'altra quantità o un'altra unità su una riga con una richiesta di prezzo.
* `E_SHOP_RIGA_NON_TROVATA` — la riga non è del carrello aperto del cliente, o è di un'azienda che l'operatore non
  gestisce.
* `E_SHOP_PREZZO_NON_RICHIEDIBILE` — il prezzo di quella riga non si chiede.
* `E_SHOP_RICHIESTA_NON_APERTA` — una risposta o un rifiuto su una riga che non è in attesa.
* `E_COLONNA_NON_MODIFICABILE` — il cambio di carrello o di articolo.

---

### Test

* `db/pgtap/shop/test-negozio-richieste-prezzo-v1.sql` — la richiesta, la risposta, il rifiuto, la riga ferma, la richiesta superata dal listino.
* `db/pgtap/shop/test-negozio-risposta-scaduta-v1.sql` — la risposta scaduta: senza prezzo, ferma, richiedibile di nuovo.
* `db/pgtap/shop/test-negozio-carrello-e-conferma-v1.sql` (6-10) — gli stati che fermano la conferma.
* `db/pgtap/shop/test-negozio-invio-mail-v1.sql` (2-21) — l'avviso al cliente.

---

### Note di migrazione

* 2026-12-29 — nasce col negozio dell'area clienti.

---

{% include-markdown "signature-core.md" %}
