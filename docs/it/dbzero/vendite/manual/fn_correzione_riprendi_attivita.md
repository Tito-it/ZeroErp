## 📘 Documentazione Concettuale – Funzione `vendite.fn_correzione_riprendi_attivita`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.correzioni_fatture](/dbzero/vendite/tabelle/correzioni_fatture) — la correzione aperta, con la sua competenza
> * [vendite.correzioni_fatture_attivita](/dbzero/vendite/tabelle/correzioni_fatture_attivita) — la riserva, che qui può crescere
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — le attività da cui la fattura si rigenera
> * [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) — le stesse, pronte per la fattura
>
> Approfondimento funzioni:
>
> * [vendite.fn_apri_correzione_fattura](/dbzero/vendite/funzioni/fn_apri_correzione_fattura) — l'apertura
> * [vendite.fn_chiudi_correzione_fattura](/dbzero/vendite/funzioni/fn_chiudi_correzione_fattura) — la chiusura, nella stessa transazione
> * [vendite.fn_emit_attivita_fatturabili_da_commessa](/dbzero/vendite/funzioni/fn_emit_attivita_fatturabili_da_commessa) — l'emissione delle attività
> * [vendite.fn_build_fattura_key](/dbzero/vendite/funzioni/fn_build_fattura_key) — la testata che un'attività produrrebbe
> * [vendite.fn_lotto_natura_dal_segno](/dbzero/vendite/funzioni/fn_lotto_natura_dal_segno) — fattura o nota di credito, dal segno
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — «Correggere una fattura numerata, tenendo numero e data»

---

### 🎯 Scopo Principale

Rimette in carico alla fattura in correzione le attività da cui si rigenera, e le restituisce. È il primo passo della
chiusura.

Chi chiama scrive le righe di **queste sole** attività, rifà i conti, e chiude la correzione nella stessa transazione. Se
un passo dopo fallisce torna tutto libero, e la correzione resta aperta.

---

### Chi può, e che cosa vede

Serve l'azione `correggi_fattura_numerata`. Il perimetro sulla fattura lo controlla il verbo, che lavora coi diritti del
proprietario. I lucchetti sono quelli dell'apertura: lotto, poi fattura, poi la correzione.

---

### Quali attività riprende

1. Le **riservate**: quelle che stavano sulla fattura quando la correzione è stata aperta.
2. Le **nuove** degli stessi documenti, se la loro competenza non supera quella della correzione. È il caso di chi,
   correggendo, ha aggiunto una riga all'ordine.

Le nuove che restano entrano anche loro nella riserva: da lì la chiusura le cerca sulle righe, come le altre.

---

### Una riservata che manca deve essere una scelta

* Un'attività riservata **non pronta**, per esempio ancora da approvare, ferma tutto. Saltarla la toglierebbe alla
  fattura senza che nessuno l'abbia deciso.
* Ferma anche una riservata **già emessa** prima di questa chiamata: l'ha presa un'altra strada. Per la stessa ragione
  il verbo non si può chiamare due volte: la seconda si ferma.
* Un'attività **annullata, rifiutata, sospesa o ancora posticipata a oggi** resta invece fuori, e non ferma. Il
  posticipo si misura sul giorno operativo e non sulla data della fattura, perché il giro che l'aveva presa guardava il
  suo giorno.

---

### ⛔ La testata non cambia

La fattura tiene il suo numero, quindi deve restare lo stesso documento. Se una riservata la porterebbe su un altro
cliente, azienda, utility, tipo di fattura, valuta o reseller, il verbo si ferma e dice che cosa cambia. Lo stesso vale
se cambierebbero la natura, cioè fattura o nota di credito, il registro o la serie: questi si guardano per ultimi, quando
il segno del documento è noto. In quei casi servono una nota di credito e una fattura nuova.

Un'attività **nuova** che porterebbe altrove non ferma: torna libera.

⭐ Le **condizioni di pagamento** possono invece cambiare: termine e modalità della fattura seguono le attività, e le rate
si rifanno. Devono però essere le stesse per tutte, perché una fattura sola non porta due scadenzari. Su una riservata
diversa il verbo si ferma; una nuova diversa torna libera.

---

### Codici errore

* `E_PERMESSO_NEGATO` — manca l'azione.
* `E_VENDITE_CHIAMATA_NON_VALIDA` — fattura assente o non positiva nella chiamata.
* `E_FATTURA_NON_TROVATA` — la fattura non esiste o è fuori perimetro.
* `E_CORREZIONE_NON_APERTA` — la fattura non ha una correzione aperta.
* `E_CORREZIONE_ATTIVITA_NON_PRONTE` — almeno una riservata non è pronta o è già stata presa. La frase dice quante.
* `E_CORREZIONE_TESTATA_DIVERSA` — la fattura diventerebbe un altro documento. La frase dice in che cosa.

---

### Test

* `db/pgtap/vendite/test-correzione-fattura-v1.sql` — la ripresa delle attività e la rigenerazione, coi rifiuti.
* `db/pgtap/vendite/test-correzione-blocchi-v1.sql` — la ripresa dentro il giro completo, con altre fatture del cliente
  intorno.

---

{% include-markdown "signature-core.md" %}
