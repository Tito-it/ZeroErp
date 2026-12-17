## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_get_ripensamento_fuori_capienza`

> **Ultimo aggiornamento**: 16 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — le righe che si ripensano, e la loro forzatura
> * [vendite.fatture_scadenze](/dbzero/vendite/tabelle/fatture_scadenze) — le rate
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe) — il verbo, che riceve lo stesso elenco
> * [pagamenti.trgfn_vendite_contabili_righe_guard_rata](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_rata) — il guard che ferma la destinazione senza spazio
> * [script.fn_check_importo_in_capienza](/dbzero/script/funzioni/fn_check_importo_in_capienza) — la regola della capienza
> * [pagamenti.fn_get_saldi_rate_con_ipotesi](/dbzero/pagamenti/funzioni/fn_get_saldi_rate_con_ipotesi) — lo spazio, contando ciò che non è ancora scritto
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — «Una riga registrata non si modifica: si ripensa»

---

### 🎯 Scopo Principale

Dice quali destinazioni di un ripensamento non troveranno spazio sulla loro rata, o sulla loro
fattura quando la rata non è indicata, senza scrivere niente. Riceve la distinta e lo stesso elenco di
[fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe).

Serve nel doppio tempo della capienza. Il verbo, al primo tentativo, si ferma con
`E_RIGA_CONTABILE_CAPIENZA_SUPERATA` sulla prima destinazione che non ci sta, e il suo errore dice
i numeri ma non quale destinazione. Questa lettura le nomina tutte: l'applicazione le mostra, e al
secondo tentativo mette la forzatura **solo su quelle**. La forzatura è una dichiarazione di chi
opera su un'imputazione precisa: scritta dove non è servita, il dato direbbe il falso.

---

### Come si nomina una destinazione

Con la **riga ripensata** e la **posizione** nel suo elenco di destinazioni, contata da 1. La coppia
fattura e rata non basterebbe: due destinazioni possono stare sulla stessa rata. Fattura, rata,
residuo, importo e importo della rata escono accanto, per mostrarli. `importo_rata` dice il segno
della rata, e con lui l'etichetta della destinazione: su una nota di credito la rata è negativa.

Il residuo è lo spazio che la destinazione trova al suo turno, dopo gli storni e dopo le
destinazioni che la precedono: può essere zero, o di segno opposto.

---

### ⭐ La stessa risposta del guard

* Segue l'**ordine del verbo**: prima gli storni di tutte le righe, che liberano spazio, poi le
  destinazioni una alla volta, ognuna sullo spazio lasciato dalle altre.
* Una destinazione senza spazio **occupa la rata lo stesso**, perché al secondo tentativo entrerà
  forzata. Così chi forza tutte quelle nominate passa, e basta una conferma sola.
* Senza rata lo spazio è il residuo del documento, e la rata esce vuota.
* Una destinazione già forzata l'ha già dichiarato: non si nomina, ma occupa spazio.

A fermare resta solo il guard della rata. Fra la lettura e il secondo tentativo un altro incasso può
occupare la rata: il verbo si ferma di nuovo, e si rifà la domanda.

---

### ⚠️ Non giudica il resto

Una riga di un'altra distinta, una fattura che non c'è o è fuori dal perimetro, una rata di
un'altra fattura qui si saltano: a rifiutarle è il verbo, coi suoi codici. Un elenco vuoto vuol dire
«nessuna destinazione è senza spazio», non «il ripensamento passa».

---

### 🔐 Chi la esegue

È `SECURITY DEFINER` col `search_path` fissato, eseguibile dall'applicazione e non da `PUBLIC`.
Chiede l'azione `registra_distinta`, come il gesto che prepara, e giudica il perimetro sulla
distinta di partenza. Di una fattura di un'altra azienda non racconta niente.

---

### Codici errore

* `E_PERMESSO_NEGATO` — chi agisce non ha l'azione `registra_distinta`.
* `E_PAGAMENTI_CHIAMATA_NON_VALIDA` — manca la distinta, o l'elenco non è un elenco (tecnico).
* `E_CONTABILE_NON_TROVATA` — la distinta non esiste o è fuori dal perimetro.

---

### Test

* `db/pgtap/pagamenti/test-ripensamento-capienza-v1.sql` — le destinazioni nominate coi numeri, la
  stessa risposta del verbo con e senza forzatura, la forzatura scritta solo dove serve, lo
  scambio di due incassi, la destinazione senza rata nominata sul documento, la fattura di un'altra azienda, i rifiuti.
* `db/pgtap/pagamenti/test-porta-pagamenti-postura-v1.sql` — eseguibile dall'applicazione, non da
  `PUBLIC`.

---

### Note di migrazione

* 2026-12-15 — nasce con la revisione pagamenti, R-DB-3.
* 2026-12-15 — revisione pagamenti, giro 3: nomina anche le destinazioni senza rata.

---

{% include-markdown "signature-core.md" %}
