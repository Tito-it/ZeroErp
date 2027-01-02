## 📘 Documentazione Concettuale – Vista `vendite.vw_af_merce_per_riga`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) — le quantità che somma
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — la riga di commessa, che dice di quale riga di documento si parla
> * [vendite.ddt_righe](/dbzero/vendite/tabelle/ddt_righe) — la riga, nella corsia della bolla
> * [vendite.ordini_righe](/dbzero/vendite/tabelle/ordini_righe) — la riga, nella corsia dell'ordine
>
> Approfondimento viste:
>
> * [vendite.vw_partite_merce](/dbzero/vendite/views/vw_partite_merce) — il conto della merce, che si regge su questo
> * [vendite.vw_situazione_merce_ordine](/dbzero/vendite/views/vw_situazione_merce_ordine) — la situazione per riga d'ordine
>
> Approfondimento funzioni:
>
> * [vendite.fn_af_merce_per_riga](/dbzero/vendite/funzioni/fn_af_merce_per_riga) — lo stesso conto, per le sole righe chieste

---

### 🎯 Scopo Principale

Per ogni riga d'ordine e di bolla dice quanti pezzi sono entrati nella corsia della fatturazione, nell'unità di misura di quella riga.

Non decide se è giusto, non sottrae e non giudica: **traduce**. Da una parte ci sono le attività fatturabili, che la macchina della
fatturazione produce; dall'altra le righe dei documenti, che le persone leggono.

---

### Il conto sta nella funzione

La vista è `vendite.fn_af_merce_per_riga` senza filtro. Chi vuole il conto di un documento chiama la funzione con le chiavi delle sue righe, e
paga quelle; la vista legge tutta la storia della fatturazione. Oggi la leggono solo i test.

---

### ⭐ Che cosa misura: la corsia, non la fattura

Conta ciò che è entrato nella corsia della fatturazione, non ciò che è già su una fattura. È la misura che dosa l'invio a commessa e
impedisce di mandare due volte la stessa merce.

* Una riga di commessa tornata da emettere, dopo l'annullo di un lotto, conta ancora: la sua attività fatturabile esiste, e la prossima
  emissione riempie quella, non una nuova.
* Una riga di commessa **annullata** non conta. Dalla corsia è uscita e non ci rientra: se contasse, una rettifica emessa e poi annullata
  lascerebbe il conto pareggiato, e la merce resa non tornerebbe mai da accreditare.

Il filtro sta nel conto, e non in chi annulla, perché vale per ogni strada che porta una riga ad annullata.

---

### ⚠️ La corsia e il numero di riga si leggono insieme

La merce si fattura per due strade, e la colonna `corsia` dice quale, col codice della sorgente:

| Corsia | Che cosa si è fatturato |
| --- | --- |
| `ORDINE_VENDITA` | l'ordine, di solito alla conferma: la spedizione viene dopo |
| `DDT_VENDITA` | la bolla, quando la merce è partita |

`riga_id` da solo non vuol dire niente: nella prima corsia è una riga d'ordine, nella seconda una riga di bolla, e i due numeri vengono da
contatori diversi. La riga d'ordine 172 e la riga di bolla 172 non hanno niente in comune.

Preventivi, contratti e consumi hanno le loro chiavi e non sono merce che si muove: restano fuori.

---

### ⚠️ I kit: il massimo, non la somma

Un kit in fatturazione si scompone nei componenti, ognuno con la sua quantità. Sommarli dà un numero senza significato: tre componenti di un
kit solo non sono tre kit.

La vista riporta tutto in unità del padre, cioè in kit. Ogni componente porta scritto per quanto è stato moltiplicato, e basta dividere:

```text
componente A:  20 pezzi ÷ coefficiente 2    = 10 kit
componente B:  10 pezzi ÷ coefficiente 1    = 10 kit
componente C:   5 pezzi ÷ coefficiente 0,5  = 10 kit
```

Si prende il massimo, perché sono tre letture della stessa quantità, non tre addendi. E si pretende che concordino.

---

### `misurabile`: la colonna che dice «non lo so»

È falsa, sempre per un kit, quando:

* un componente non ha il coefficiente;
* il coefficiente non è un numero, o è zero;
* i componenti non danno la stessa quantità di kit (per esempio perché il kit è stato fatturato a metà).

In questi casi `quantita` contiene lo stesso un valore, o niente: **non va usata**. Zero e «non lo so» sono due cose diverse: la prima è
un'affermazione, la seconda un'astensione. Chi le confonde mostra un saldo a posto dove nessuno ha saputo calcolarlo.

Il coefficiente lo scrive l'invio a commessa e lo legge la generazione della fattura. Questo conto è il terzo lettore, e quello che si accorge se
manca.

---

### `tipo_movimento` si vede, e non si filtra

La vista tiene distinti i movimenti normali, le rettifiche e gli oneri, e non ne scarta nessuno: il filtro lo mette chi legge.

La **rettifica** è la nota di credito. La sua quantità è negativa, e sta sempre nella corsia della bolla, anche quando a fatturare è stato
l'ordine. Chi vuole il netto la somma ai movimenti normali, come fa la partita di merce.

---

### Come si legge

La chiave è di tre colonne insieme: `corsia`, `riga_id`, `tipo_movimento`. `da_componenti` dice che la quantità viene da un kit scomposto;
`voci` quante letture concorrono, e un kit vale una voce.

La vista gira con i permessi di chi interroga. ⚠️ Chi la ricrea deve ridichiararlo (`security_invoker`), perché il testo della vista non lo
mostra e si perderebbe in silenzio. Le colonne sono scritte per nome, con il tipo di `tipo_movimento` ridichiarato: preso dalla
funzione così com'è, perderebbe la sua lunghezza.

---

### Test

* `db/pgtap/vendite/test-vw-af-merce-per-riga-v1.sql` — le due corsie, l'onere come riga a sé, il kit con coefficienti diversi da uno, quello
  senza coefficiente e quello che non concorda.
* `db/pgtap/vendite/test-annulla-accredito-riga-reso-v1.sql` — l'accredito annullato che esce dal conto.

---

### Note di migrazione

* 2026-08-17 — nasce come base unica del conto della merce (brief-design-partita-merce-generalizzata).
* 2026-08-18 — le righe di commessa annullate escono dal conto (brief-design-note-credito-resi).
* 2026-09-21 — il conto passa alla funzione, e la vista ne è la proiezione (brief-db-partita-merce-per-documento).
* 2026-10-20 — la corsia è il codice della sorgente; prima era `ORD` o `DDT` (brief-db-grammatica-unica-documenti).

---

{% include-markdown "signature-core.md" %}
