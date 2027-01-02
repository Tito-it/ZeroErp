## 📘 Documentazione Concettuale – Funzione `vendite.fn_espandi_listino_versione`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_righe](/dbzero/vendite/tabelle/listini_righe) — i prezzi degli articoli semplici
> * [vendite.listini_righe_componenti](/dbzero/vendite/tabelle/listini_righe_componenti) — i prezzi dei componenti dei kit
> * [catalogo.articoli_componenti](/dbzero/catalogo/tabelle/articoli_componenti) — la distinta, con coefficiente ed esposizione in fattura
>
> Approfondimento funzioni:
>
> * [vendite.fn_documento_righe_preview](/dbzero/vendite/funzioni/fn_documento_righe_preview) — le righe di un contratto o di un'offerta
> * [vendite.fn_offerta_righe_espanse](/dbzero/vendite/funzioni/fn_offerta_righe_espanse) — le righe che l'offerta passa all'ordine
> * [script.fn_articolo_riga_contesto](/dbzero/script/funzioni/fn_articolo_riga_contesto) — quali articoli sono nel listino di un documento
> * [shop.fn_articoli_in_vista](/dbzero/shop/funzioni/fn_articoli_in_vista) — che cosa si vede nel negozio
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — articoli semplici e kit sul listino

---

### 🎯 Scopo Principale

Apre una versione di listino in un elenco piatto, una voce per articolo e unità: gli articoli semplici col loro prezzo e i kit col prezzo che viene
dai loro componenti.

È il pezzo comune a chi deve mostrare, copiare o solo elencare ciò che un listino contiene. Le eccezioni del contratto e dell'offerta non ci
sono: le mette sopra chi la chiama.

---

### Articoli semplici e kit

| | Articolo semplice | Kit |
| --- | --- | --- |
| Da dove viene | la sua riga di listino accesa | i prezzi accesi dei suoi componenti |
| Prezzo | quello della riga, con la variazione globale se c'è | la somma dei prezzi dei componenti, ciascuno per il suo coefficiente |
| Riga di listino citata | la sua | nessuna: un kit non ha una riga di listino |
| Componenti | nessuno | l'elenco, pronto da copiare sulle righe di un documento |

Gli articoli e i kit spenti nel catalogo non escono.

Per ogni componente l'elenco porta il legame di distinta, il coefficiente, il prezzo, se è obbligatorio e come si vede in fattura sotto il suo
kit (nascosto, descrittivo, valorizzato). Il legame serve a chi copia i componenti sulle righe di un documento.

---

### ⚠️ La variazione globale non tocca i kit

Lo sconto del contratto o dell'offerta vale per gli articoli semplici e non per i kit. È voluto: il risolutore dei prezzi fa lo stesso, e il
prezzo mostrato deve essere quello che si paga.

---

### Il giorno dei componenti

I componenti di un kit sono quelli validi oggi. Per una versione che deve ancora cominciare sono quelli del suo primo giorno: prima di allora i
suoi kit potrebbero non avere componenti.

---

### Che cosa non decide

* **Quale versione** aprire: la sceglie chi chiama. Senza versione non esce niente, e non è un errore.
* **L'IVA e le eccezioni**: sono del documento.

---

### ⚠️ Che cosa oggi non copre

* **Un tipo di variazione senza il valore.** Un contratto lo può avere, perché nessun vincolo tiene la coppia: gli articoli semplici escono col
  prezzo vuoto, senza un avviso (LI-1).
* La formula della variazione è scritta anche nel risolutore dei prezzi: chi la cambia la cambia in tutti e due i posti (LI-26).

---

### Test

* `db/pgtap/vendite/test-offerta-righe-espanse.sql` — le righe espanse dell'offerta.
* `db/pgtap/vendite/test-provenienza-prezzo-offerta-ordine-v1.sql` — la riga di listino che arriva fino all'ordine.
* `db/pgtap/vendite/test-righe-eccezioni-articolo-ammesso-v1.sql` — quali articoli sono nel listino.

---

### Note di migrazione

* 2026-10-01 — come si vede un componente in fattura passa da un sì/no ai tre modi.

---

{% include-markdown "signature-core.md" %}
