## 📘 Documentazione Concettuale – Trigger function `script.trgfn_righe_guard_esclusione_senza_dati`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) — le righe di contratto
> * [vendite.offerte_commerciali_eccezioni](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni) — le righe dell'offerta
>
> Approfondimento funzioni:
>
> * [script.trgfn_righe_guard_esclusione_immutabile](/dbzero/script/funzioni/trgfn_righe_guard_esclusione_immutabile) — l'esclusione non si modifica
> * [script.trgfn_righe_guard_articolo_ammesso](/dbzero/script/funzioni/trgfn_righe_guard_articolo_ammesso) — l'articolo si può escludere?
> * [script.trgfn_righe_guard_erogazione_obbligatoria](/dbzero/script/funzioni/trgfn_righe_guard_erogazione_obbligatoria) — l'obbligo dell'erogazione, sulle righe che vendono
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — le eccezioni al listino

---

### 🎯 Scopo Principale

Rifiuta una riga di esclusione, su contratto e offerta commerciale, che nasce con un dato di
vendita. Un'esclusione dice solo «questo articolo non si vende», e non si fattura.

I dati che restano vuoti sono prezzo, quantità, quantità operativa, unità di misura, fattore di
conversione, tipo di erogazione, fonte della quantità, periodicità e generazione del canone. Vale
sul contratto e sull'offerta, che passa le sue righe al contratto.

---

### Il campo da svuotare è il primo dell'elenco

Una riga `ESCLUSIONE` nata con uno di quei dati solleva `E_RIGA_ESCLUSIONE_CON_DATI`. Nel contesto
dell'errore `campo` è il **primo** dato valorizzato, nell'ordine dell'elenco: è quello che il form
evidenzia; `colonne` li elenca tutti.

Dietro il guard ci sono i vincoli `chk_contrighe_esclusione_senza_dati` e
`chk_offerte_eccezioni_esclusione_senza_dati`, con lo stesso elenco nello stesso ordine: il guard
parla prima e dice quale campo svuotare, il vincolo copre le strade che il trigger non percorre.

---

### ⭐ Solo alla nascita

Il guard scatta solo all'INSERT, e solo sulle righe che nascono `ESCLUSIONE`. Un'esclusione si
scrive solo nascendo: il suo UPDATE lo rifiuta il guard «non si modifica» (fase `_a03_`), il
cambio di tipo verso `ESCLUSIONE` il lock di colonna sul tipo d'eccezione, ciascuno col suo
rimedio. Montato anche in UPDATE, questo guard parlerebbe prima del lock e direbbe «svuota il
campo» invece di «elimina e ricrea».

Fra i guard `_a10_` parla dopo il guard dell'articolo ammesso: «questo articolo non si esclude»
viene prima di «hai mandato dati». I trigger che riempiono la riga (erogazione e fonte di default, quantità
dall'unità operativa) saltano le esclusioni, e così l'esclusione arriva al guard com'è stata scritta.

Non ha una `fn_check_*`: non spegne un pulsante, dice quale campo di un form è di troppo.
L'argomento del trigger è la colonna del documento padre, che serve solo al contesto
dell'errore.

---

### Codici errore

* `E_RIGA_ESCLUSIONE_CON_DATI` — un'esclusione nasce con un dato di vendita.

---

### Test

* `db/pgtap/vendite/test-righe-esclusione-solo-non-si-vende-v1.sql` — l'esclusione nasce vuota,
  sul contratto e sull'offerta.

---

### Note di migrazione

* 2026-10-04 — nasce. Prima il drawer creava l'esclusione con una quantità, una fonte e
  un'erogazione, e i trigger della riga riempivano il resto: dati che nessuno aveva scelto, su una
  riga che non si vende. Da allora i trigger che riempiono la riga saltano le esclusioni, e la
  fonte della quantità è obbligatoria solo sulle righe che non lo sono.
* 2026-10-29 — la competenza del canone esce dalla riga, e dall'elenco.

---

{% include-markdown "signature-core.md" %}
