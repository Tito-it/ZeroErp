---
search:
  exclude: true
---

# Schema `shop`

## 📚 Tabelle (manuale)
- [articoli_vendibili](manual/articoli_vendibili.md) — `shop.articoli_vendibili` dice **che cosa è in vendita** nel negozio dell'area clienti: una riga per articolo e azienda, che risponde sì o no.
- [articoli_vendibili_categorie](manual/articoli_vendibili_categorie.md) — `shop.articoli_vendibili_categorie` assegna le **categorie** a una scelta di vendita: quante servono, così lo stesso articolo compare in più categorie senza essere duplicato.
- [carrelli](manual/carrelli.md) — `shop.carrelli` è il **carrello** del negozio dell'area clienti: ciò che un cliente sta per comprare, prima che diventi un ordine.
- [carrelli_righe](manual/carrelli_righe.md) — `shop.carrelli_righe` contiene le **righe di un carrello**: una per articolo, con l'unità e la quantità scelte dal cliente, e con la richiesta del prezzo per l'articolo che non ne ha uno.
- [categorie](manual/categorie.md) — `shop.categorie` è l'elenco delle **categorie del negozio**: le voci che il cliente tocca per restringere il catalogo.
- [consegne_abituali](manual/consegne_abituali.md) — `shop.consegne_abituali` tiene **dove un cliente si fa consegnare di solito**, quando lo ha scelto lui dall'area clienti. È un riferimento a un indirizzo che il cliente ha già in anagrafica, al più uno per cliente.
- [fatture_mail_richieste](manual/fatture_mail_richieste.md) — `shop.fatture_mail_richieste` tiene **le richieste del cliente di ricevere una fattura per mail**: una riga per richiesta, con la fattura, chi l'ha chiesta e quando, e a che punto è la preparazione della mail.
- [ricevute](manual/ricevute.md) — `shop.ricevute` è la testata delle **ricevute**, il documento fiscale del cliente privato che non chiede la fattura. Una riga è una ricevuta già emessa: nasce col suo numero, i suoi totali e l'esito del pagamento, e non ha una bozza né uno stato.

## ⚙️ Funzioni (manuale)
- [fn_carrello](manual/fn_carrello.md) — `shop.fn_carrello` è la lettura con cui il cliente vede il suo **carrello aperto**: le righe col loro stato e il loro prezzo, la consegna scelta, i totali, e se il carrello si può confermare.
- [fn_carrello_chiedi_prezzo](manual/fn_carrello_chiedi_prezzo.md) — `shop.fn_carrello_chiedi_prezzo` è il verbo con cui il cliente **chiede all'azienda il prezzo** di una riga del carrello che non ne ha uno.
- [fn_carrello_conferma](manual/fn_carrello_conferma.md) — `shop.fn_carrello_conferma` trasforma il carrello aperto di un cliente in un **ordine di vendita già confermato**.
- [fn_invio_lavoro](manual/fn_invio_lavoro.md) — `shop.fn_invio_lavoro` rende al processo `invia_conferme_negozio` il suo **lavoro**: le mail del negozio ancora da mandare, le più vecchie prima.
- [fn_prezzo](manual/fn_prezzo.md) — `shop.fn_prezzo` è la **porta del prezzo e dell'IVA** del negozio: dice quanto costa una unità di un articolo per un cliente in un giorno, e che cosa il cliente ne può fare.
- [fn_richiesta_prezzo_rispondi](manual/fn_richiesta_prezzo_rispondi.md) — `shop.fn_richiesta_prezzo_rispondi` è il verbo con cui un operatore **dà il prezzo** che un cliente ha chiesto dal carrello.
- [fn_richiesta_prezzo_stato](manual/fn_richiesta_prezzo_stato.md) — `shop.fn_richiesta_prezzo_stato` dice all'operatore lo **stato di una riga** di un carrello aperto: lo stesso stato che legge il cliente.
- [fn_vendibile_scrivi](manual/fn_vendibile_scrivi.md) — `shop.fn_vendibile_scrivi` è il verbo con cui un operatore decide, in un gesto solo, se un articolo **è in vendita** nel negozio, se è un omaggio, e in quali categorie compare.
- [trgfn_ricevute_guard_ba_canale](manual/trgfn_ricevute_guard_ba_canale.md) — Rifiuta una ricevuta legata a un conto che non è del canale `SHOP`.
- [trgfn_ricevute_guard_soggetto_da_verificare](manual/trgfn_ricevute_guard_soggetto_da_verificare.md) — Non lascia nascere una ricevuta sul conto di un soggetto **da verificare**, cioè iscritto da sé e non ancora controllato da un operatore.

## 🔍 Views (manuale)
- [vw_richieste_prezzo_azioni](manual/vw_richieste_prezzo_azioni.md) — `shop.vw_richieste_prezzo_azioni` dice, per ogni richiesta di prezzo, **che cosa l'operatore può fare** e, quando non può, perché.
- [vw_richieste_prezzo_lista](manual/vw_richieste_prezzo_lista.md) — `shop.vw_richieste_prezzo_lista` è la sorgente della **lista delle richieste di prezzo**: ciò che i clienti hanno chiesto dal carrello e che un operatore deve decidere, o ha già deciso.
