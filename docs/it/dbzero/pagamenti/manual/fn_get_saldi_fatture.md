## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_get_saldi_fatture`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — il totale da pagare
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_get_importi_fatture](/dbzero/pagamenti/funzioni/fn_get_importi_fatture) — gli importi che somma
> * [pagamenti.fn_get_saldo_fattura](/dbzero/pagamenti/funzioni/fn_get_saldo_fattura) — la porta a un documento, col significato delle colonne
> * [pagamenti.fn_get_saldi_rate](/dbzero/pagamenti/funzioni/fn_get_saldi_rate) — la sorella delle rate
> * [pagamenti.fn_get_eccedenze_fatture](/dbzero/pagamenti/funzioni/fn_get_eccedenze_fatture) — l'eccedenza, costruita su questi saldi
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — la regola dei saldi, per chi non è tecnico

---

### 🎯 Scopo Principale

È il nucleo dei saldi dei documenti: per un insieme di fatture restituisce `saldo`,
`in_lavorazione`, `incassato` e `has_movimenti`, in un passaggio. Il significato delle colonne è
quello di [fn_get_saldo_fattura](/dbzero/pagamenti/funzioni/fn_get_saldo_fattura), che ne è la porta
a un elemento.

---

### ⭐ La somma delle rate è il documento

Il nucleo delle rate e questo leggono gli stessi importi, da
[fn_get_importi_fatture](/dbzero/pagamenti/funzioni/fn_get_importi_fatture). Su un documento che ha
rate la somma dei loro saldi è il suo saldo, e lo stesso vale per il dichiarato e per l'incassato.

---

### Come si usa

* Per un documento solo si usa `fn_get_saldo_fattura`, che controlla il parametro e risponde
  `E_FATTURA_NON_TROVATA`. Qui una fattura inesistente o fuori perimetro è **zero righe**.
* Per un elenco si passa l'array intero, e non si chiama la porta riga per riga.
* `p_fattura_ids` nullo dà zero righe. Una fattura senza movimenti torna lo stesso, con
  `has_movimenti` falso. Un totale mancante vale zero.
* `p_escludi_contabile_riga_id` toglie la riga che sta scrivendo.
* È `STABLE`, `LANGUAGE sql` e gira con i privilegi di chi la chiama.

---

### Test

* `db/pgtap/pagamenti/test-saldi-nucleo-unico-v1.sql` — uguale alla porta a un documento e alla somma
  delle rate, per ogni caso costruito.

---

### Note di migrazione

* 2026-12-15 — nasce con la revisione pagamenti, giro 4.

---

{% include-markdown "signature-core.md" %}
