## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_get_eccedenze_fatture`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_fondi_fattura_source](/dbzero/vendite/tabelle/fatture_fondi_fattura_source) — i fondi assegnati che impegnano la sorgente
> * [pagamenti.sistemazioni](/dbzero/pagamenti/tabelle/sistemazioni) — le decisioni sulle eccedenze
>
> Approfondimento viste:
>
> * [pagamenti.vw_eccedenze_da_sistemare](/dbzero/pagamenti/views/vw_eccedenze_da_sistemare) — l'elenco, che la legge
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_get_saldi_fatture](/dbzero/pagamenti/funzioni/fn_get_saldi_fatture) — il residuo
> * [pagamenti.fn_get_righe_in_lavorazione](/dbzero/pagamenti/funzioni/fn_get_righe_in_lavorazione) — che cosa è già impegnato
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — la regola dei saldi, per chi non è tecnico

---

### 🎯 Scopo Principale

Dice, per un insieme di documenti, se è entrato (o uscito) **più del dovuto**, quanto di quell'eccesso
è ancora da sistemare, e chi è in credito.

| Colonna | Significato |
| --- | --- |
| `saldo` | il residuo, col suo segno |
| `eccedenza` | il residuo in valore assoluto se è un'eccedenza, altrimenti zero |
| `eccedenza_disponibile` | l'eccedenza meno ciò che è già impegnato, mai sotto zero |
| `chi_e_in_credito` | `CLIENTE` o `AZIENDA`; nullo senza eccedenza |

---

### ⭐ Quando un residuo è un'eccedenza

Quando **non va nel verso del totale**: ha il segno opposto, oppure il totale è zero e ogni residuo è
di troppo. La regola non nomina né la fattura né la nota di credito, e vale per tutte e due. Un totale
**mancante** non è un totale a zero: il documento non è calcolato, e non ha eccedenze.

Chi è in credito lo dice il segno del **residuo**: negativo il cliente, positivo l'azienda. Vale anche
a totale zero, dove il segno del documento non c'è.

---

### ⭐ Che cosa è già impegnato

Fra la conferma di una decisione e la registrazione del suo documento l'eccedenza è ancora tutta
lì, ma non è più tutta da decidere. Si tolgono, **solo nel verso del residuo**:

* le righe **in lavorazione**: un rimborso, una compensazione, la riga di un fondo;
* i fondi fattura `ASSEGNATO` che nascono dal documento e non hanno ancora la loro riga. Quando la
  riga c'è, conta lei: lo stesso denaro non si toglie due volte.

Un importo nel verso opposto, per esempio un incasso appena dichiarato, **non** riapre l'eccedenza
già impegnata.

---

### Come si usa

* `p_fattura_ids` è obbligatorio: nullo dà zero righe. Tornano tutte le fatture visibili chieste,
  anche senza eccedenza: chi vuole un elenco filtra `eccedenza > 0`.
* È `STABLE`, `LANGUAGE sql`, gira con i privilegi di chi la chiama e non solleva errori.

---

### ⚠️ Che cosa oggi non copre

* [fn_conferma_sistemazione](/dbzero/pagamenti/funzioni/fn_conferma_sistemazione) misura l'eccedenza
  con una copia sua della regola, senza il totale a zero e senza la parte impegnata.
* Il fondo di un riporto nasce con l'importo in valore assoluto: su un credito del cliente ha il
  segno opposto al residuo, e qui non risulta impegnato.

---

### Test

* `db/pgtap/pagamenti/test-saldi-nucleo-unico-v1.sql` — il totale a zero e quello mancante, il verso,
  la parte disponibile con un rimborso in lavorazione, un incasso opposto, un fondo con e senza riga.

---

### Note di migrazione

* 2026-12-15 — nasce con la revisione pagamenti, giro 4.

---

{% include-markdown "signature-core.md" %}
