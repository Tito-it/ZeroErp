## 📘 Documentazione Concettuale – Funzione `vendite.fn_annulla_ordine`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini](/dbzero/vendite/tabelle/ordini) — l'ordine
>
> Approfondimento funzioni:
>
> * [vendite.fn_documento_legami](/dbzero/vendite/funzioni/fn_documento_legami) — i legami da confermare
> * [vendite.fn_documento_ritira_legami](/dbzero/vendite/funzioni/fn_documento_ritira_legami) — la conferma e il ritiro, comuni a tutti i documenti
> * [script.fn_check_ordine_annullabile](/dbzero/script/funzioni/fn_check_ordine_annullabile) — che cosa vieta l'annullo
> * [vendite.fn_cambia_stato_ordine](/dbzero/vendite/funzioni/fn_cambia_stato_ordine) — lo stato, e il permesso
> * [vendite.fn_annulla_ddt](/dbzero/vendite/funzioni/fn_annulla_ddt) — il gemello della bolla
>
> Guide:
>
> * [Gestione ordini](/guide/gestione-ordini) — annullare un ordine nato da un altro documento
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — l'annullo, uguale per tutti i documenti

---

### 🎯 Scopo Principale

Annulla un ordine e libera ciò che occupava negli altri documenti: le righe del preventivo, l'offerta, le righe di commessa non ancora emesse.

Restituisce quanti legami sono stati confermati; zero se non ce n'erano.

---

### ⭐ Chi annulla dice quanti legami ha visto

Annullare un ordine riapre altri documenti, e chi lo fa deve saperlo. L'interfaccia mostra i legami e li conta; la conferma porta quel **numero**. Se nel frattempo è cambiato, o se la conferma non c'è, l'ordine non si annulla
(`E_DOC_ANNULLO_CON_LEGAMI`) e si guarda di nuovo.

| Legame | Che cosa succede confermando |
| --- | --- |
| una riga del preventivo da cui l'ordine è nato | si stacca e si può ordinare di nuovo; un preventivo evaso torna accettato |
| l'offerta d'origine | torna trasformabile. Niente da staccare: conta solo l'ordine vivo, e quello annullato conserva la provenienza |
| una riga di commessa non ancora emessa | si ritira dalla commessa |

Un ordine senza legami si annulla senza confermare niente.

---

### L'ordine dei passi

1. L'ordine si prende in esclusiva, nel perimetro di chi agisce.
2. **Prima ciò che vieta**: una bolla non annullata nata dall'ordine, o una riga di commessa già emessa. Si dice prima di chiedere una conferma inutile.
3. La conferma dei legami.
4. Il ritiro.
5. Lo stato, dal verbo di stato, che controlla passaggio e permesso.

È tutta una transazione. Se il passaggio è rifiutato (un ordine evaso, un permesso che manca), nemmeno i legami si toccano.

⭐ Una bolla **annullata** non vieta niente: un documento morto non blocca per sempre quello da cui nasce.

---

### Quale stato è «annullato», e chi può

Lo stato lo dice il vocabolario, che ne marca uno, non un codice scritto qui.

Si annulla da bozza e da confermato. Annullare un ordine confermato chiede l'azione `emetti_ordine`, annullare una bozza no. Un ordine evaso, anche in parte, non si annulla: prima si annullano le sue bolle.

---

### La porta del ritiro

Fuori bozza le righe di un ordine sono ferme, e solo un annullo può staccarle dal preventivo. La funzione lo fa aprendo una porta che vale per **questo** ordine e solo per il proprietario delle tabelle, e la richiude alla fine. In errore
la richiude l'annullamento della transazione.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — ordine mancante.
* `E_ORD_NOT_FOUND` — l'ordine non c'è, o è fuori dal perimetro.
* `E_ORD_ANNULLA_CON_DDT` — l'ordine ha una bolla non annullata.
* `E_SORGENTE_CON_RIGHE_EMESSE` — l'ordine ha righe di commessa già emesse.
* `E_DOC_ANNULLO_CON_LEGAMI` — ci sono legami, e la conferma manca o non torna.

Il resto viene dal verbo di stato: il passaggio non ammesso, lo stato già quello, il permesso.

---

### Test

* `db/pgtap/vendite/test-annullo-documento-con-legami-v1.sql` — la conferma, il ritiro, il conteggio che non torna.
* `db/pgtap/vendite/test-ordine-al-modello-v1.sql` — l'annullo passa dal verbo di stato.
* `db/pgtap/vendite/test-ritiro-alla-chiusura-documento-v1.sql` — le righe di commessa ritirate con l'ordine.

---

### Note di migrazione

* 2026-10-11 — nasce con la conferma dei legami (brief-db-annullo-documento-con-legami).
* 2026-10-25 — lo stato lo scrive il verbo di stato, e quale sia l'annullo lo dice il vocabolario (brief-modello-documento-vendita).

---

{% include-markdown "signature-core.md" %}
