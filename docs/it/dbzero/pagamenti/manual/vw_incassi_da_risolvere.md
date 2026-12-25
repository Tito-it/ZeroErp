## 📘 Documentazione Concettuale – Vista `pagamenti.vw_incassi_da_risolvere`

> **Ultimo aggiornamento**: 25 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — le righe che la vista elenca
> * [pagamenti.vendite_contabili_righe_stati](/dbzero/pagamenti/tabelle/vendite_contabili_righe_stati) — le bandiere da cui si riconosce la situazione
> * [pagamenti.vendite_contabili_stati](/dbzero/pagamenti/tabelle/vendite_contabili_stati) — `is_registrata`, la distinta registrata
> * [pagamenti.vendite_movimenti](/dbzero/pagamenti/tabelle/vendite_movimenti) — il movimento da attribuire, senza fattura
>
> Approfondimento viste:
>
> * [pagamenti.vw_eccedenze_da_sistemare](/dbzero/pagamenti/views/vw_eccedenze_da_sistemare) — l'altro elenco di lavoro degli incassi
> * [pagamenti.vw_vendite_contabili_righe_azioni](/dbzero/pagamenti/views/vw_vendite_contabili_righe_azioni) — i motivi delle due azioni, riga per riga
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe) — il gesto che risolve una riga dell'elenco
> * [pagamenti.fn_chiudi_scartata](/dbzero/pagamenti/funzioni/fn_chiudi_scartata) — il gesto che chiude una scartata
> * [script.fn_check_riga_ripensabile](/dbzero/script/funzioni/fn_check_riga_ripensabile) · [script.fn_check_scarto_chiudibile](/dbzero/script/funzioni/fn_check_scarto_chiudibile) — la regola che sceglie le righe e il motivo della chiusura
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — «La scartata si chiude, e il denaro da attribuire si risolve»

---

### 🎯 Scopo Principale

Gli incassi rimasti aperti dopo la registrazione: le righe attive sotto una distinta registrata
che aspettano ancora qualcuno, con la colonna `situazione` che dice quale delle due cose c'è da
fare.

---

### Due situazioni, un elenco

| `situazione` | Che cosa è | Come si risolve |
| --- | --- | --- |
| `DA_ATTRIBUIRE` | denaro nostro, registrato col suo movimento, di un cliente ancora da capire | si ripensa verso la fattura giusta |
| `NON_NOSTRO` | una scartata senza esito: denaro arrivato che non è nostro | si chiude con l'esito (restituita o spiegata), o si ripensa se era nostro |

⭐ L'elenco non riscrive la regola: una riga c'è se si **ripensa**
([script.fn_check_riga_ripensabile](/dbzero/script/funzioni/fn_check_riga_ripensabile) risponde
vuoto) e non chiede la fattura. Fra queste, quella con un movimento è il denaro da attribuire,
quella senza è lo scarto aperto. Gli stati si riconoscono dal catalogo, non dai nomi.

`chiusura_scarto_blocco_reason` e `chiusura_scarto_blocco_reason_key` portano il primo motivo di
[script.fn_check_scarto_chiudibile](/dbzero/script/funzioni/fn_check_scarto_chiudibile): vuote
sulla scartata, che si chiude; `NON_SCARTATA` sul denaro da attribuire. Le colonne del
ripensamento non ci sono, perché ogni riga dell'elenco si ripensa.

---

### Chi esce dall'elenco

Escono, perché la check non le ripensa:

* le righe **ripensate**: una riga nuova le nomina in `ripensa_riga_id`. Al loro posto entrano
  le destinazioni ancora aperte (una destinazione da attribuire o non nostra);
* gli **storni**, che non ci sono mai: annullano un movimento, non chiedono niente;
* le scartate **chiuse** con il loro esito;
* le righe eliminate.

La riga porta i fatti che servono a riconoscerla (distinta e suo codice, azienda, centro,
canale, data contabile, riferimento del canale, date, importo, motivo della sospensione). Per ordinare
per distinta ci sono `contabile_anno` e `contabile_progressivo`, il numero nudo consegnato dal contatore
del registro: il codice è una stringa, e non dà l'ordine quando le cifre aumentano.

---

### 🔐 Chi la vede

`security_invoker`: l'operatore vede le righe del suo perimetro, con la policy delle righe e delle
distinte. L'applicazione la legge soltanto; `PUBLIC` non ha niente.

---

### Test

* `db/pgtap/pagamenti/test-ripensamento-righe-v1.sql` — dopo la registrazione l'elenco ha la
  riga da attribuire e le scartate; dopo il ripensamento escono le ripensate ed entrano le
  destinazioni ancora aperte; la scartata chiusa esce.
* `db/pgtap/pagamenti/test-porta-pagamenti-postura-v1.sql` — l'applicazione la legge soltanto,
  `PUBLIC` niente.

---

### Note di migrazione

* 2026-12-14 — nasce con la revisione pagamenti, giro 2b, insieme al denaro da attribuire e alla
  chiusura della scartata.
* 2026-12-14 — D-G2b-1 (a): il filtro scritto a mano lascia il posto alle due check, e l'elenco
  porta il motivo della chiusura dello scarto.
* 2026-12-25 — anno e progressivo della distinta (brief-db-progressivo-numerico-sui-documenti, F3).

---

{% include-markdown "signature-core.md" %}
