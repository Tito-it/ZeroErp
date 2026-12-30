## 📘 Documentazione Concettuale – Tabella `shop.carrelli`

> **Ultimo aggiornamento**: 30 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [shop.carrelli_righe](/dbzero/shop/tabelle/carrelli_righe) — le righe, con la richiesta del prezzo
> * [shop.consegne_abituali](/dbzero/shop/tabelle/consegne_abituali) — la consegna abituale del cliente, con cui il carrello nasce
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — il cliente che compra: da lui vengono conto, utility e azienda
> * [vendite.ordini](/dbzero/vendite/tabelle/ordini) — l'ordine che nasce dalla conferma
> * [config.email_outbox](/dbzero/config/tabelle/email_outbox) — il registro delle mail, dove sta l'esito della posta
>
> Approfondimento viste:
>
> * [shop.vw_ordini_conferma_mail_azioni](/dbzero/shop/views/vw_ordini_conferma_mail_azioni) — la conferma per mail di un ordine, per l'operatore
>
> Approfondimento funzioni:
>
> * [shop.fn_carrello](/dbzero/shop/funzioni/fn_carrello) — come il cliente legge il suo carrello
> * [shop.fn_carrello_metti](/dbzero/shop/funzioni/fn_carrello_metti) — mette, cambia e toglie una riga
> * [shop.fn_carrello_consegna](/dbzero/shop/funzioni/fn_carrello_consegna) — sceglie l'indirizzo di consegna
> * [shop.fn_carrello_conferma](/dbzero/shop/funzioni/fn_carrello_conferma) — chiude il carrello e fa nascere l'ordine
> * [shop.trgfn_carrelli_versione](/dbzero/shop/funzioni/trgfn_carrelli_versione) — alza la versione quando cambia la consegna
> * [shop.fn_stato_invio](/dbzero/shop/funzioni/fn_stato_invio) — lo stato della conferma per mail che si mostra
>
> Guide:
>
> * [Il negozio dell'area clienti](/guide/negozio-area-clienti) — dal carrello all'ordine confermato

---

### 🎯 Scopo Principale

`shop.carrelli` è il **carrello** del negozio dell'area clienti: ciò che un cliente sta per comprare, prima che diventi
un ordine.

Non è un documento. Non ha un numero, non consuma un registro, e può contenere un articolo che aspetta ancora un
prezzo. Quando il cliente lo conferma nasce l'ordine, già confermato, e il carrello si chiude legato a quell'ordine. Il
prossimo acquisto apre un carrello nuovo.

---

### ⭐ È del cliente, non della persona

Un cliente ha al più un carrello aperto, e chiunque entri per quel cliente trova lo stesso. Due persone della stessa
azienda cliente lavorano quindi sullo stesso carrello.

Per questo il carrello porta una **versione**, che sale a ogni scrittura del contenuto: un articolo, un'unità, una
quantità, l'indirizzo, una richiesta di prezzo, una risposta, un rifiuto. Alla conferma il cliente rimanda la versione
che aveva a video: se nel frattempo qualcun altro ha cambiato il carrello, la conferma si ferma e glielo dice, anche
quando il totale è rimasto uguale.

---

### Che cosa il carrello non tiene

* **L'azienda.** La ricava dal conto del cliente, a ogni lettura.
* **Il prezzo.** Non lo fotografa: si ricalcola ogni volta, col listino del giorno. L'unico prezzo che resta scritto è
  la risposta di un operatore, sulla riga.
* **Lo storico.** È un dato di lavoro, come una bozza. Il fatto è l'ordine, che ha il suo storico.

---

### La consegna: due colonne, al più una piena

Gli indirizzi di un cliente stanno in due tabelle: quelli del suo ruolo di cliente e quelli del soggetto. Chi si è
iscritto da sé ha solo i secondi. Il carrello ha una colonna per ciascuna tabella, e al più una è valorizzata.

Il carrello **nasce con la consegna abituale** del cliente: quella che ha scelto per la fornitura, o quella che
l'anagrafica risolve (`shop.fn_consegna_abituale`). Da lì il cliente la cambia per quell'ordine con
`shop.fn_carrello_consegna`. Se l'anagrafica non ha un indirizzo di consegna, il carrello nasce senza. Cambiare la
consegna abituale non tocca un carrello già aperto.

⚠️ Se l'indirizzo scelto viene cancellato, la scelta cade da sola e la versione sale: il carrello torna senza consegna,
e la conferma si ferma col suo motivo finché il cliente non ne sceglie un altro.

---

### La conferma per mail viene dopo

La mail di conferma dell'ordine non parte nella transazione del cliente: la prepara un processo, più tardi. Il carrello
confermato tiene ciò che il processo sa: lo stato (da fare, in invio, fallita), la bozza che ha creato, quanti tentativi
ha fatto e l'ultimo errore.

«Spedita» e «fallita perché la posta non l'ha consegnata» non stanno qui: sono fatti della posta, e si leggono dal
registro delle mail. Lo stato da mostrare, che mette insieme le due cose, lo rende `shop.fn_stato_invio`.

Un carrello aperto non ha niente di tutto questo; uno confermato ha sempre ordine, momento della conferma e stato della
mail. Lo garantisce un vincolo.

---

### Chi lo scrive e chi lo legge

Lo scrivono solo i verbi del negozio. L'applicazione ha la tabella in sola lettura.

| Veste | Che cosa vede |
| --- | --- |
| `OPERATORE` | i carrelli dei clienti che vede, cioè quelli delle sue aziende |
| `CLIENTE` | niente dalla tabella: il suo carrello gli arriva da `shop.fn_carrello` |

---

### Codici errore

* `E_SHOP_CARRELLO_NON_TROVATO` — la conferma di un carrello che non c'è.
* `E_SHOP_CARRELLO_CAMBIATO` — la versione che il cliente aveva a video non è più quella del carrello.
* `E_COLONNA_NON_MODIFICABILE` — il cambio del cliente dopo la nascita.

---

### Test

* `db/pgtap/shop/test-negozio-carrello-e-conferma-v1.sql` (1-5, 18-19, 22, 29-31, 35-36) — il carrello comune a più persone e la versione, la consegna che cade
  con l'indirizzo, la seconda conferma che rende lo stesso ordine, chi legge la tabella.
* `db/pgtap/shop/test-negozio-consegna-abituale-v1.sql` (5, 8, 16) — il carrello che nasce con la consegna abituale, e quello aperto che tiene la sua.
* `db/pgtap/shop/test-negozio-letture-e-prezzo-v1.sql` (7-8) — ogni cliente ha il suo carrello.
* `db/pgtap/shop/test-negozio-invio-mail-v1.sql` (22-30) — lo stato della conferma per mail, dal processo alla ripartenza.
* `db/pgtap/shop/test-negozio-postura-v1.sql` — la tabella è in sola lettura per l'applicazione.

---

### Note di migrazione

* 2026-12-29 — nasce col negozio dell'area clienti.
* 2026-12-30 — il carrello nasce con la consegna abituale del cliente.

---

{% include-markdown "signature-core.md" %}
