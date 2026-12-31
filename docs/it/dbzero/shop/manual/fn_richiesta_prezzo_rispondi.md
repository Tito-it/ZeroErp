## 📘 Documentazione Concettuale – Funzione `shop.fn_richiesta_prezzo_rispondi`

> **Ultimo aggiornamento**: 30 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [shop.carrelli_righe](/dbzero/shop/tabelle/carrelli_righe) — la riga che riceve la risposta
> * [config.azioni_riga](/dbzero/config/tabelle/azioni_riga) — il registro in cui l'azione è iscritta
>
> Approfondimento viste:
>
> * [shop.vw_richieste_prezzo_azioni](/dbzero/shop/views/vw_richieste_prezzo_azioni) — dice prima se la risposta è ammessa
> * [shop.vw_richieste_prezzo_lista](/dbzero/shop/views/vw_richieste_prezzo_lista) — la lista da cui l'operatore risponde
>
> Approfondimento funzioni:
>
> * [shop.fn_check_richiesta_prezzo_decidibile](/dbzero/shop/funzioni/fn_check_richiesta_prezzo_decidibile) — la domanda «si può decidere?», del verbo e del pulsante
> * [shop.fn_richiesta_prezzo_rifiuta](/dbzero/shop/funzioni/fn_richiesta_prezzo_rifiuta) — l'altro esito
> * [shop.fn_richiesta_prezzo_stato](/dbzero/shop/funzioni/fn_richiesta_prezzo_stato) — lo stato della riga per l'operatore
> * [script.fn_guard_azione](/dbzero/script/funzioni/fn_guard_azione) — il permesso
> * [shop.fn_invio_lavoro](/dbzero/shop/funzioni/fn_invio_lavoro) — l'avviso al cliente diventa lavoro del processo
>
> Guide:
>
> * [Il negozio dell'area clienti](/guide/negozio-area-clienti) — rispondere a una richiesta di prezzo

---

### 🎯 Scopo Principale

`shop.fn_richiesta_prezzo_rispondi` è il verbo con cui un operatore **dà il prezzo** che un cliente ha chiesto dal
carrello.

---

### Il prezzo vale per quella riga, e per quell'acquisto

L'operatore dà un prezzo senza IVA per una unità della riga, e l'ultimo giorno in cui vale. Risponde per la quantità e
l'unità che la riga ha, che dalla richiesta sono ferme.

Non è un prezzo di listino: non vale per altri clienti né per il prossimo acquisto dello stesso cliente. Sull'ordine
arriva segnato come prezzo dato a mano.

---

### Chi può rispondere

Chi ha l'azione `rispondi_prezzo_negozio`, che sta nell'area del negozio. È distinta dall'azione con cui si forza a mano il
prezzo di una riga d'ordine: chi cura il negozio può non lavorare sulle vendite. E solo sulle richieste dei clienti delle proprie aziende: la richiesta di un'altra azienda risponde come una
riga che non c'è.

---

### Si risponde una volta sola

Si risponde a una riga in attesa. Una riga che ha già una risposta, un rifiuto, o che nel frattempo ha un prezzo dal
listino non si decide più. Il verbo blocca il carrello per la durata della decisione, così va in fila col cliente che
lo sta cambiando o confermando.

---

### Dopo la risposta

La riga passa a «risposta» col nome di chi ha deciso, la versione del carrello sale, e l'avviso per mail al cliente
resta da fare: lo manda un processo.

Passato l'ultimo giorno senza che il cliente abbia ordinato, la risposta scade e il cliente può chiedere di nuovo.

---

### Codici errore

Nell'ordine:

* `E_PERMESSO_NEGATO` — manca l'azione.
* `E_SHOP_RIGA_NON_TROVATA` — la riga non c'è, il suo carrello è già confermato, o è di un'altra azienda.
* `E_SHOP_RICHIESTA_NON_APERTA` — la riga non è in attesa.
* `E_SHOP_PREZZO_RISPOSTA_NON_VALIDO` — il prezzo è vuoto o non maggiore di zero.
* `E_SHOP_SCADENZA_NON_VALIDA` — la scadenza è vuota o già passata.

---

### Test

* `db/pgtap/shop/test-negozio-richieste-prezzo-v1.sql` (5-10, 12-17, 23, 28) — il permesso, l'altra azienda, gli argomenti, la risposta, la seconda risposta,
  l'ordine col prezzo dell'operatore.
* `db/pgtap/shop/test-negozio-risposta-scaduta-v1.sql` (1-2, 6) — la risposta che scade, e la risposta nuova.
* `db/pgtap/shop/test-negozio-invio-mail-v1.sql` (2) — l'avviso da fare dopo la risposta.
* `db/pgtap/config/test-azioni-riga-registro-v1.sql` — il verbo chiama la stessa funzione di controllo della vista.

---

### Note di migrazione

* 2026-12-29 — nasce col negozio dell'area clienti.
* 2026-12-30 — il permesso è l'azione del negozio, non più quella del prezzo manuale sulle vendite.

---

{% include-markdown "signature-core.md" %}
