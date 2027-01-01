---
search:
  exclude: true
---

# Schema `shop`

## 📚 Tabelle
- [articoli_vendibili](tabelle/articoli_vendibili.md) — `shop.articoli_vendibili` dice **che cosa è in vendita** nel negozio dell'area clienti: una riga per articolo e azienda, che risponde sì o no.
- [articoli_vendibili_categorie](tabelle/articoli_vendibili_categorie.md) — `shop.articoli_vendibili_categorie` assegna le **categorie** a una scelta di vendita: quante servono, così lo stesso articolo compare in più categorie senza essere duplicato.
- [carrelli](tabelle/carrelli.md) — `shop.carrelli` è il **carrello** del negozio dell'area clienti: ciò che un cliente sta per comprare, prima che diventi un ordine.
- [carrelli_righe](tabelle/carrelli_righe.md) — `shop.carrelli_righe` contiene le **righe di un carrello**: una per articolo, con l'unità e la quantità scelte dal cliente, e con la richiesta del prezzo per l'articolo che non ne ha uno.
- [categorie](tabelle/categorie.md) — `shop.categorie` è l'elenco delle **categorie del negozio**: le voci che il cliente tocca per restringere il catalogo.
- [consegne_abituali](tabelle/consegne_abituali.md) — `shop.consegne_abituali` tiene **dove un cliente si fa consegnare di solito**, quando lo ha scelto lui dall'area clienti. È un riferimento a un indirizzo che il cliente ha già in anagrafica, al più uno per cliente.
- [fatture_mail_richieste](tabelle/fatture_mail_richieste.md) — `shop.fatture_mail_richieste` tiene **le richieste del cliente di ricevere una fattura per mail**: una riga per richiesta, con la fattura, chi l'ha chiesta e quando, e a che punto è la preparazione della mail.
- [ricevute](tabelle/ricevute.md) — `shop.ricevute` è la testata delle **ricevute**, il documento fiscale del cliente privato che non chiede la fattura. Una riga è una ricevuta già emessa: nasce col suo numero, i suoi totali e l'esito del pagamento, e non ha una bozza né uno stato.

## ⚙️ Funzioni
- [fn_articoli_in_vista](funzioni/fn_articoli_in_vista.md)
- [fn_articolo](funzioni/fn_articolo.md)
- [fn_articolo_in_vista](funzioni/fn_articolo_in_vista.md)
- [fn_avviso_prezzo_riparti](funzioni/fn_avviso_prezzo_riparti.md)
- [fn_carrello](funzioni/fn_carrello.md) — `shop.fn_carrello` è la lettura con cui il cliente vede il suo **carrello aperto**: le righe col loro stato e il loro prezzo, la consegna scelta, i totali, e se il carrello si può confermare.
- [fn_carrello_aperto_blocca](funzioni/fn_carrello_aperto_blocca.md)
- [fn_carrello_chiedi_prezzo](funzioni/fn_carrello_chiedi_prezzo.md) — `shop.fn_carrello_chiedi_prezzo` è il verbo con cui il cliente **chiede all'azienda il prezzo** di una riga del carrello che non ne ha uno.
- [fn_carrello_componi](funzioni/fn_carrello_componi.md)
- [fn_carrello_conferma](funzioni/fn_carrello_conferma.md) — `shop.fn_carrello_conferma` trasforma il carrello aperto di un cliente in un **ordine di vendita già confermato**.
- [fn_carrello_consegna](funzioni/fn_carrello_consegna.md)
- [fn_carrello_metti](funzioni/fn_carrello_metti.md)
- [fn_carrello_righe_calcolate](funzioni/fn_carrello_righe_calcolate.md)
- [fn_catalogo](funzioni/fn_catalogo.md)
- [fn_categoria_scrivi](funzioni/fn_categoria_scrivi.md)
- [fn_categorie](funzioni/fn_categorie.md)
- [fn_check_avviso_prezzo_ripartibile](funzioni/fn_check_avviso_prezzo_ripartibile.md)
- [fn_check_carrello_confermabile](funzioni/fn_check_carrello_confermabile.md)
- [fn_check_conferma_mail_ripartibile](funzioni/fn_check_conferma_mail_ripartibile.md)
- [fn_check_fattura_mail_richiedibile](funzioni/fn_check_fattura_mail_richiedibile.md)
- [fn_check_richiesta_prezzo_decidibile](funzioni/fn_check_richiesta_prezzo_decidibile.md)
- [fn_cliente_contesto](funzioni/fn_cliente_contesto.md)
- [fn_cliente_di_sessione](funzioni/fn_cliente_di_sessione.md)
- [fn_clienti_negozio](funzioni/fn_clienti_negozio.md)
- [fn_conferma_mail_riparti](funzioni/fn_conferma_mail_riparti.md)
- [fn_consegna_abituale](funzioni/fn_consegna_abituale.md)
- [fn_consegna_abituale_scegli](funzioni/fn_consegna_abituale_scegli.md)
- [fn_fattura](funzioni/fn_fattura.md)
- [fn_fattura_chiedi_mail](funzioni/fn_fattura_chiedi_mail.md)
- [fn_fattura_componi](funzioni/fn_fattura_componi.md)
- [fn_fattura_mail_stato](funzioni/fn_fattura_mail_stato.md)
- [fn_fattura_pdf](funzioni/fn_fattura_pdf.md)
- [fn_fatture](funzioni/fn_fatture.md)
- [fn_fatture_del_cliente](funzioni/fn_fatture_del_cliente.md)
- [fn_fatture_rate](funzioni/fn_fatture_rate.md)
- [fn_fatture_totali](funzioni/fn_fatture_totali.md)
- [fn_forniture](funzioni/fn_forniture.md)
- [fn_forniture_del_cliente](funzioni/fn_forniture_del_cliente.md)
- [fn_guard_azienda_negozio](funzioni/fn_guard_azienda_negozio.md)
- [fn_guard_processo_invio](funzioni/fn_guard_processo_invio.md)
- [fn_guard_scrittura_negozio](funzioni/fn_guard_scrittura_negozio.md)
- [fn_immagine](funzioni/fn_immagine.md)
- [fn_indirizzi_consegna](funzioni/fn_indirizzi_consegna.md)
- [fn_indirizzi_consegna_candidati](funzioni/fn_indirizzi_consegna_candidati.md)
- [fn_invio_blocca](funzioni/fn_invio_blocca.md)
- [fn_invio_bozza](funzioni/fn_invio_bozza.md)
- [fn_invio_fallito](funzioni/fn_invio_fallito.md)
- [fn_invio_lavoro](funzioni/fn_invio_lavoro.md) — `shop.fn_invio_lavoro` rende al processo `invia_conferme_negozio` il suo **lavoro**: le mail del negozio ancora da mandare, le più vecchie prima.
- [fn_invio_partito](funzioni/fn_invio_partito.md)
- [fn_negozio_aperto](funzioni/fn_negozio_aperto.md)
- [fn_ordine](funzioni/fn_ordine.md)
- [fn_ordine_componi](funzioni/fn_ordine_componi.md)
- [fn_ordine_pdf](funzioni/fn_ordine_pdf.md)
- [fn_ordini](funzioni/fn_ordini.md)
- [fn_ordini_del_cliente](funzioni/fn_ordini_del_cliente.md)
- [fn_prezzo](funzioni/fn_prezzo.md) — `shop.fn_prezzo` è la **porta del prezzo e dell'IVA** del negozio: dice quanto costa una unità di un articolo per un cliente in un giorno, e che cosa il cliente ne può fare.
- [fn_richiesta_prezzo_blocca](funzioni/fn_richiesta_prezzo_blocca.md)
- [fn_richiesta_prezzo_rifiuta](funzioni/fn_richiesta_prezzo_rifiuta.md)
- [fn_richiesta_prezzo_rispondi](funzioni/fn_richiesta_prezzo_rispondi.md) — `shop.fn_richiesta_prezzo_rispondi` è il verbo con cui un operatore **dà il prezzo** che un cliente ha chiesto dal carrello.
- [fn_richiesta_prezzo_stato](funzioni/fn_richiesta_prezzo_stato.md) — `shop.fn_richiesta_prezzo_stato` dice all'operatore lo **stato di una riga** di un carrello aperto: lo stesso stato che legge il cliente.
- [fn_stampa_scaricabile](funzioni/fn_stampa_scaricabile.md)
- [fn_stato_invio](funzioni/fn_stato_invio.md)
- [fn_stato_pagamento](funzioni/fn_stato_pagamento.md)
- [fn_unita_vendita](funzioni/fn_unita_vendita.md)
- [fn_vendibile_scrivi](funzioni/fn_vendibile_scrivi.md) — `shop.fn_vendibile_scrivi` è il verbo con cui un operatore decide, in un gesto solo, se un articolo **è in vendita** nel negozio, se è un omaggio, e in quali categorie compare.
- [trgfn_articoli_vendibili_categorie_guard_azienda](funzioni/trgfn_articoli_vendibili_categorie_guard_azienda.md)
- [trgfn_carrelli_righe_versione](funzioni/trgfn_carrelli_righe_versione.md)
- [trgfn_carrelli_versione](funzioni/trgfn_carrelli_versione.md)
- [trgfn_ricevute_guard_ba_canale](funzioni/trgfn_ricevute_guard_ba_canale.md) — Rifiuta una ricevuta legata a un conto che non è del canale `SHOP`.
- [trgfn_ricevute_guard_soggetto_da_verificare](funzioni/trgfn_ricevute_guard_soggetto_da_verificare.md) — Non lascia nascere una ricevuta sul conto di un soggetto **da verificare**, cioè iscritto da sé e non ancora controllato da un operatore.

## 🔍 Views
- [vw_articoli_vendibili_lista](views/vw_articoli_vendibili_lista.md)
- [vw_categorie_lista](views/vw_categorie_lista.md)
- [vw_ordini_conferma_mail_azioni](views/vw_ordini_conferma_mail_azioni.md)
- [vw_richieste_prezzo_azioni](views/vw_richieste_prezzo_azioni.md) — `shop.vw_richieste_prezzo_azioni` dice, per ogni richiesta di prezzo, **che cosa l'operatore può fare** e, quando non può, perché.
- [vw_richieste_prezzo_lista](views/vw_richieste_prezzo_lista.md) — `shop.vw_richieste_prezzo_lista` è la sorgente della **lista delle richieste di prezzo**: ciò che i clienti hanno chiesto dal carrello e che un operatore deve decidere, o ha già deciso.
