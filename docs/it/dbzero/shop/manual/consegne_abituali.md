## 📘 Documentazione Concettuale – Tabella `shop.consegne_abituali`

> **Ultimo aggiornamento**: 30 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — il cliente, cioè la fornitura a cui vale la scelta
> * [anagrafiche.indirizzi](/dbzero/anagrafiche/tabelle/indirizzi), [anagrafiche.indirizzi_soggetti](/dbzero/anagrafiche/tabelle/indirizzi_soggetti) — gli indirizzi fra cui si sceglie
> * [shop.carrelli](/dbzero/shop/tabelle/carrelli) — il carrello, che nasce con la consegna abituale
>
> Approfondimento funzioni:
>
> * [shop.fn_forniture](/dbzero/shop/funzioni/fn_forniture) — come il cliente legge le sue forniture, con la consegna abituale
> * [shop.fn_consegna_abituale_scegli](/dbzero/shop/funzioni/fn_consegna_abituale_scegli) — il verbo che scrive la scelta
> * [shop.fn_consegna_abituale](/dbzero/shop/funzioni/fn_consegna_abituale) — la consegna abituale di un cliente: la scelta, o l'anagrafica
> * [shop.fn_indirizzi_consegna](/dbzero/shop/funzioni/fn_indirizzi_consegna) — gli indirizzi fra cui il cliente sceglie
>
> Guide:
>
> * [Il negozio dell'area clienti](/guide/negozio-area-clienti) — le forniture e la consegna abituale
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — la consegna dell'ordine del negozio

---

### 🎯 Scopo Principale

`shop.consegne_abituali` tiene **dove un cliente si fa consegnare di solito**, quando lo ha scelto lui dall'area
clienti. È un riferimento a un indirizzo che il cliente ha già in anagrafica, al più uno per cliente.

Chi non ha scelto non ha una riga: la sua consegna abituale è quella che l'anagrafica risolve per un ordine,
l'indirizzo di consegna e, se manca, quello di fatturazione.

---

### ⭐ Un riferimento, non un indirizzo

La scelta non crea un indirizzo, non lo sposta e non gli cambia tipo: l'anagrafica resta com'è. Per questo:

* vale per i **soli ordini del negozio**. Il carrello nasce con questa consegna; un ordine scritto da un operatore
  continua a risolvere la consegna dall'anagrafica;
* vale dal **carrello successivo**: quello già aperto tiene la sua consegna;
* se l'indirizzo scelto **si cancella**, la riga se ne va con lui e torna a valere l'anagrafica;
* se l'indirizzo scelto **esce dai candidati** (per esempio un indirizzo del soggetto, quando il ruolo riceve
  indirizzi suoi), la riga resta ma non vale più: la consegna abituale torna quella dell'anagrafica.

---

### Due colonne, una sola piena

Gli indirizzi di un cliente stanno in due tabelle: quelli del suo ruolo di cliente e quelli del soggetto. La tabella
ha una colonna per ciascuna, e una riga ne valorizza una sola. Una riga senza indirizzo non esiste.

---

### Chi la scrive e chi la legge

La scrive solo `shop.fn_consegna_abituale_scegli`, che chiede il negozio aperto per quel cliente e un indirizzo fra i
candidati. L'applicazione ha la tabella in sola lettura.

| Veste | Che cosa vede |
| --- | --- |
| `OPERATORE` | le scelte dei clienti che vede, cioè quelli delle sue aziende |
| `CLIENTE` | niente dalla tabella: la sua consegna abituale gli arriva da `shop.fn_forniture` |

Non ha storico: è una preferenza. Il fatto è l'indirizzo scritto sull'ordine.

---

### Codici errore

Li solleva il verbo, non la tabella:

* `E_SHOP_INDIRIZZO_NON_AMMESSO` — l'indirizzo non è fra i candidati del cliente.
* `E_SHOP_NEGOZIO_CHIUSO` — il negozio è chiuso per quel cliente: la consegna abituale si legge e non si cambia.
* `E_CLIENTE_NON_TROVATO` — il cliente non esiste, o non è di chi chiede.

---

### Test

* `db/pgtap/shop/test-negozio-consegna-abituale-v1.sql` — da dove viene la consegna abituale, la scelta, la riga che
  cade con l'indirizzo, il carrello che nasce con lei, il negozio chiuso, l'anagrafica che non cambia, chi legge la
  tabella (20, 21).
* `db/pgtap/shop/test-negozio-carrello-e-conferma-v1.sql` (37, 39) — la consegna sul soggetto arriva sull'ordine.
* `db/pgtap/shop/test-negozio-postura-v1.sql` (37) — la tabella è in sola lettura per l'applicazione.

---

### Note di migrazione

* 2026-12-30 — nasce con la consegna abituale del negozio dell'area clienti.

---

{% include-markdown "signature-core.md" %}
