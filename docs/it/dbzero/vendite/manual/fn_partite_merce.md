## 📘 Documentazione Concettuale – Funzione `vendite.fn_partite_merce`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento viste:
>
> * [vendite.vw_partite_merce](/dbzero/vendite/views/vw_partite_merce) — la stessa cosa, senza filtro: qui si spiega che cosa dicono i numeri
> * [vendite.vw_af_merce_per_riga](/dbzero/vendite/views/vw_af_merce_per_riga) — quanto è entrato nella corsia della fatturazione
> * [script.vw_stati_doc_ddt_merce_partita](/dbzero/script/views/vw_stati_doc_ddt_merce_partita) — in quali stati della bolla la merce è partita
>
> Approfondimento funzioni:
>
> * [vendite.fn_af_merce_per_riga](/dbzero/vendite/funzioni/fn_af_merce_per_riga) — il contatore, letto per le sole righe che servono
> * [vendite.fn_ddt_push_diagnosi](/dbzero/vendite/funzioni/fn_ddt_push_diagnosi) — quali righe vanno in commessa, e quanto
> * [vendite.fn_situazione_merce_ordine](/dbzero/vendite/funzioni/fn_situazione_merce_ordine) — la merce per riga d'ordine
> * [vendite.fn_resi_da_accreditare](/dbzero/vendite/funzioni/fn_resi_da_accreditare) — le partite che chiedono un accredito
> * [script.fn_natura_e_merce](/dbzero/script/funzioni/fn_natura_e_merce) — che cosa è merce e che cosa è un onere

---

### 🎯 Scopo Principale

Il conto della merce **per i documenti che si chiedono**: di ogni riga di bolla quanta merce è consegnata, resa, fatturata, e il saldo.

È lo stesso conto di `vendite.vw_partite_merce`, che ne è la proiezione senza filtro: un corpo solo. Che cosa dice ogni numero, e perché, sta
nella pagina della vista.

---

### ⭐ Perché è una funzione

Una vista non ha un parametro. Chi chiede le partite di una bolla a una vista le fa calcolare tutte, e ne scarta quasi tutte: il costo cresce con la
storia dell'azienda, e sotto la policy ogni riga letta paga il suo controllo.

La leggono così il pannello «Situazione merce», la diagnosi dell'invio a commessa, la situazione per riga d'ordine e la coda degli accrediti.

---

### I semi

| Seme | Che cosa chiede |
| --- | --- |
| le bolle | tutte le loro righe |
| gli ordini | le righe di bolla che ne evadono le righe |

* **Nessuno dei due: tutte le partite.** È come la chiama la vista.
* **Un elenco senza elementi non chiede niente**, e l'uscita è vuota. «Nessuna» non è «tutte».
* **Tutti e due**: l'uscita è l'unione.

⚠️ In uscita il filtro per ordine guarda l'ordine della riga **più piccola** fra quelle che la riga di bolla evade. Una riga che ne evade due di due
ordini diversi esce sotto uno solo.

---

### ⭐ La chiusura: perché il numero è giusto anche leggendo poco

La partita di una riga non dipende da tutte le altre, ma da un insieme piccolo:

| Pezzo del conto | Da che cosa dipende |
| --- | --- |
| il fatturato dell'ordine, versato dalla bolla più vecchia | tutte le bolle della stessa riga d'ordine |
| i pezzi accreditati che passano a una bolla nuova | tutte le riconsegne della stessa origine |
| il sospetto di riga duplicata | le righe della stessa bolla, e i loro ordini |
| resi, rettifiche, fatturato di bolla | la riga stessa |

Per questo la funzione parte dalle righe chieste e allarga la lettura due volte: alle righe che condividono la stessa riga d'ordine, e alle origini delle
riconsegne. Senza il primo passo, la seconda di tre bolle dello stesso ordine si crederebbe la prima e prenderebbe il fatturato che spetta alla più
vecchia. Senza il secondo, una riconsegna non saprebbe che la sorella ha già preso l'unico pezzo accreditato.

⛔ **La regola per chi tocca la partita.** Chi aggiunge al conto qualcosa che dipende da un insieme **nuovo** (per articolo, per cliente, per commessa)
deve allargare la chiusura, e costruire nel test il caso che la richiede. Altrimenti la funzione sbaglia solo quando è chiamata con un seme, mentre la vista
resta giusta, e nessun confronto sui dati di oggi lo fa vedere.

---

### ⚠️ L'ordine e la commessa nello stesso perimetro

Chiesta per documento, la funzione cerca il fatturato dell'ordine con la chiave dell'ordine, e per comporla deve vedere l'ordine. Senza seme non ne ha
bisogno. I due modi danno lo stesso numero perché ordine e commessa stanno nello stesso perimetro: il cliente è uno, e ha una sola azienda che emette.

---

### Quando la merce è partita, e che cosa è merce

* La bolla conta se ha fatto partire la merce: uscita dalla bozza e non annullata. La regola sta in
  `script.vw_stati_doc_ddt_merce_partita`, e vale due volte: per la bolla, e per distinguere una riconsegna già partita da una in corso.
* Gli **oneri** non sono merce: non hanno una partita, non si rendono, non si accreditano, non si riconsegnano. Decide la natura scritta sulla riga,
  non quella che l'articolo ha oggi. Un onere fra le righe chieste non esce e non cambia i numeri delle altre.

---

### ⚠️ Due scelte di forma che non sono stile

* **Il corpo è registrato nel catalogo con le sue dipendenze.** Rinominare a monte una tabella è rifiutato, invece di lasciare una funzione viva ma
  rotta, e il presidio che vuole le viste con i permessi di chi legge può attraversarla. Il prezzo: una colonna nuova in uscita vuole che si rifacciano le viste e
  le funzioni che la leggono.
* **«Per documento» e «tutte» sono due rami separati.** Una condizione sola («il seme manca, oppure la riga è fra quelle chieste») farebbe leggere la
  tabella intera anche per una bolla, quando chi chiama è un'altra funzione.

Gira con i permessi di chi legge.

---

### Test

* `db/pgtap/vendite/test-fn-partite-merce-chiusura-v1.sql` — l'ordine su tre bolle fatturato a metà, l'accredito parziale con due riconsegne, la riga che
  evade due ordini, le forme (un corpo solo, i tipi), il perimetro.
* `db/pgtap/script/test-vw-stati-doc-ddt-merce-partita-v1.sql` — quando la merce è partita.
* `db/pgtap/vendite/test-bolla-onere-partita-reso-v1.sql` — l'onere senza partita.

---

### Note di migrazione

* 2026-09-21 — nasce, e la vista diventa la sua proiezione (brief-db-partita-merce-per-documento).
* 2026-10-12 — la regola «merce partita» passa in una sede sola.
* 2026-10-20 — `origine` e le chiavi di segmento parlano coi codici della sorgente (brief-db-grammatica-unica-documenti).
* 2026-11-03 — gli oneri escono dalla partita (brief-db-addebito-trasporto-ordine).

---

{% include-markdown "signature-core.md" %}
