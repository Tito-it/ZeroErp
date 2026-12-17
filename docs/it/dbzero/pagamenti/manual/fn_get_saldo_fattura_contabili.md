## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_get_saldo_fattura_contabili`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — le righe che somma
> * [pagamenti.vendite_contabili_righe_stati](/dbzero/pagamenti/tabelle/vendite_contabili_righe_stati) — quali stati sono postabili
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la testata, che deve essere non finale
> * [pagamenti.vendite_contabili_stati](/dbzero/pagamenti/tabelle/vendite_contabili_stati) — quali stati della testata sono finali
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_get_righe_in_lavorazione](/dbzero/pagamenti/funzioni/fn_get_righe_in_lavorazione) — quali righe contano: la somma è su di loro
> * [pagamenti.fn_get_saldo_fattura](/dbzero/pagamenti/funzioni/fn_get_saldo_fattura) — lo stesso numero, accanto al saldo e all'incassato

---

### 🎯 Scopo Principale

La funzione **`pagamenti.fn_get_saldo_fattura_contabili`** restituisce il **dichiarato** di una
fattura: la somma delle righe contabili attive, in uno stato postabile, sotto una testata non
finale, per il documento.

Risponde con `saldo_contabile`, la somma, e `has_righe_postabili`, se almeno una riga conta.

---

### Una riga conta finché è pronta e la sua distinta è viva

Entrano nella somma solo le righe che hanno insieme queste tre cose:

* la riga è attiva;
* il suo stato è postabile (`vendite_contabili_righe_stati.is_postabile`);
* la sua testata contabile è in uno stato **non finale** (`vendite_contabili_stati.is_final`).

Lo stato della testata si legge fuori dalla row security, con
[script.fn_get_contabile_stato_origine](/dbzero/script/funzioni/fn_get_contabile_stato_origine): chi
vede una riga solo dalla fattura non vede la distinta, e la riga deve contare lo stesso.

Una riga sotto una distinta chiusa non è in lavorazione: è ferma. Lo stato della testata è
sempre valorizzato, quindi non c'è un caso «testata senza stato» da trattare.

---

### ⭐ Quali righe contano lo dice una sede sola

Le tre condizioni sono scritte in
[`fn_get_righe_in_lavorazione`](/dbzero/pagamenti/funzioni/fn_get_righe_in_lavorazione), e le leggono
da lì questa funzione, i saldi di rata e documento, l'eccedenza e il residuo della sorgente di un
fondo. Questa funzione aggiunge il controllo dei parametri e risponde a chi vuole il solo dichiarato,
con `has_righe_postabili`: zero come somma di righe opposte non è «nessuna riga».

---

### ⭐ Escludere una riga: «quanto era dichiarato prima di me»

`p_escludi_contabile_riga_id`, facoltativo: la riga indicata **non si conta**. Serve a chi sta
scrivendo o correggendo proprio quella riga, che altrimenti si confronterebbe con sé stessa. È lo
stesso parametro, con lo stesso mestiere, di `fn_get_saldo_rata` e del nucleo
`fn_get_saldi_rate`.

---

### Volatilità

È `STABLE` e `LANGUAGE plpgsql`: legge e non scrive.

---

### Codici errore

* `E_PAGAMENTI_CHIAMATA_NON_VALIDA` (`TECNICO`) — `p_fattura_id` nullo o non positivo, oppure
  un'esclusione fornita e non positiva: valori che nessuna interfaccia produce, e l'operatore non
  ha niente da correggere.

---

### Test

* `db/pgtap/pagamenti/test-vendite-contabili-stato-obbligatorio.sql` — una riga postabile sotto
  una distinta non finale entra nel saldo, ed esce quando la distinta passa a uno stato finale;
  `has_righe_postabili` segue lo stesso confine; il rifiuto del parametro.
* `db/pgtap/pagamenti/test-fn-get-saldo-fattura-tre-numeri.sql` — coincide con
  `in_lavorazione` della funzione del documento, riceve l'esclusione, rifiuta un'esclusione non
  positiva.
* `db/pgtap/pagamenti/test-righe-guard-distinta-vista-dalla-fattura-v1.sql` — la riga vista dalla
  sola fattura conta nel dichiarato.
* `db/pgtap/pagamenti/test-righe-contabili-eliminazione-v1.sql` — una riga nuova in bozza entra
  nel dichiarato, una riga eliminata ne esce.

---

### Note di migrazione

* 2026-02-13 — prima stesura.
* 2026-08-21 — cade il ramo «testata senza stato», reso impossibile dal `NOT NULL` sullo stato
  della testata; il rifiuto dei parametri passa al codice registrato.
* 2026-09-18 — nasce `p_escludi_contabile_riga_id`.
  Cambiando la firma la funzione è stata ricreata, perché un secondo overload accanto alla
  vecchia versione a un argomento sarebbe stato ambiguo per ogni chiamata.
* 2026-12-15 — revisione pagamenti, giro 3: lo stato della testata si legge fuori dalla row security.
* 2026-12-15 — revisione pagamenti, giro 4: le righe vengono da `fn_get_righe_in_lavorazione`, e la funzione
  diventa `STABLE`.

---

{% include-markdown "signature-core.md" %}
