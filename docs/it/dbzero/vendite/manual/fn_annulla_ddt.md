## 📘 Documentazione Concettuale – Funzione `vendite.fn_annulla_ddt`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt](/dbzero/vendite/tabelle/ddt) — la bolla
> * [vendite.ordini_righe_fulfillment](/dbzero/vendite/tabelle/ordini_righe_fulfillment) — il legame con l'ordine
> * [vendite.resi_righe_riconsegne](/dbzero/vendite/tabelle/resi_righe_riconsegne) — il legame col reso
>
> Approfondimento funzioni:
>
> * [vendite.fn_documento_legami](/dbzero/vendite/funzioni/fn_documento_legami) — i legami da confermare
> * [vendite.fn_documento_ritira_legami](/dbzero/vendite/funzioni/fn_documento_ritira_legami) — la conferma e il ritiro, comuni a tutti i documenti
> * [vendite.fn_cambia_stato_ddt](/dbzero/vendite/funzioni/fn_cambia_stato_ddt) — lo stato, e lo storno del magazzino
> * [vendite.trgfn_ddt_riga_legame_guard](/dbzero/vendite/funzioni/trgfn_ddt_riga_legame_guard) — chi può togliere un legame
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — annullare una bolla da ordine o da reso
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — l'annullo, uguale per tutti i documenti

---

### 🎯 Scopo Principale

Annulla una bolla e rimette a posto ciò che le stava intorno: le quantità tornano da consegnare sull'ordine o da riconsegnare sul reso, e la merce uscita torna in
magazzino.

Restituisce i movimenti di storno; nessuna riga se la bolla non aveva mosso merce.

---

### ⭐ Chi annulla dice quanti legami ha visto

Annullare una bolla riapre altri documenti, e chi lo fa deve saperlo. L'interfaccia mostra i legami e li conta; la conferma porta quel **numero**. Se nel frattempo è
cambiato, o se la conferma non c'è, la bolla non si annulla (`E_DOC_ANNULLO_CON_LEGAMI`) e si guarda di nuovo.

Sono legami:

* le righe d'ordine che la bolla evade;
* le righe di reso che riconsegna;
* le righe di commessa che ha mandato e che non sono ancora state emesse.

Una bolla senza legami si annulla senza confermare niente.

---

### L'ordine dei passi

1. La bolla si prende in esclusiva, nel perimetro di chi agisce.
2. **Prima ciò che vieta**: se una sua riga di commessa è già emessa, cioè già in fattura, la bolla non si annulla, e lo si dice prima di chiedere una conferma inutile.
3. La conferma dei legami.
4. Il ritiro: i legami con ordini e resi spariscono, lo stato degli ordini si ricalcola, le righe di commessa non emesse si ritirano.
5. Lo stato, dal verbo di stato, che controlla passaggio e permesso e storna il magazzino.

È tutta una transazione. Se il passaggio è rifiutato (una bolla spedita, un permesso che manca), nemmeno i legami si toccano.

---

### Quale stato è «annullato»

Lo dice il vocabolario degli stati, che ne marca uno, non un codice scritto qui.

Si annulla da bozza e da emessa. Annullare una bolla emessa chiede l'azione `emetti_ddt`, annullare una bozza no.

---

### La porta del ritiro

I legami di una bolla emessa sono protetti, e solo un annullo può toglierli. La funzione lo fa aprendo una porta che vale per **questa** bolla e solo per il proprietario delle
tabelle, e la richiude alla fine. In errore la richiude l'annullamento della transazione.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — bolla mancante.
* `E_DDT_NOT_FOUND` — la bolla non c'è, o è fuori dal perimetro.
* `E_SORGENTE_CON_RIGHE_EMESSE` — la bolla ha righe di commessa già emesse.
* `E_DOC_ANNULLO_CON_LEGAMI` — ci sono legami, e la conferma manca o non torna.

Il resto viene dal verbo di stato: il passaggio non ammesso, lo stato già quello, il permesso.

---

### Test

* `db/pgtap/vendite/test-annullo-documento-con-legami-v1.sql` — la conferma, il ritiro, il conteggio che non torna.
* `db/pgtap/vendite/test-ddt-righe-evase-dall-ordine-v1.sql` — la bolla annullata e l'ordine che si riapre.
* `db/pgtap/magazzino/test-ddt-scarico-v1.sql` — lo storno.

---

### Note di migrazione

* 2026-10-11 — nasce con la conferma dei legami (brief-db-ddt-righe-evase-dall-ordine, brief-db-annullo-documento-con-legami).
* 2026-11-14 — lo stato di annullo si legge dal vocabolario (brief-db-stati-documento-dal-vocabolario).

---

{% include-markdown "signature-core.md" %}
