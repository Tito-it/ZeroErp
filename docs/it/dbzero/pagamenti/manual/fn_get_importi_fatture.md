## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_get_importi_fatture`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_movimenti](/dbzero/pagamenti/tabelle/vendite_movimenti) — il registrato
> * [pagamenti.centri_riscossione](/dbzero/pagamenti/tabelle/centri_riscossione) — i due centri che non sono cassa
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_get_righe_in_lavorazione](/dbzero/pagamenti/funzioni/fn_get_righe_in_lavorazione) — il dichiarato
> * [pagamenti.fn_get_saldi_rate_con_ipotesi](/dbzero/pagamenti/funzioni/fn_get_saldi_rate_con_ipotesi) — il nucleo delle rate, che la legge
> * [pagamenti.fn_get_saldi_fatture](/dbzero/pagamenti/funzioni/fn_get_saldi_fatture) — il nucleo del documento, che la legge
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — la regola dei saldi, per chi non è tecnico

---

### 🎯 Scopo Principale

Somma il denaro di un insieme di fatture **per fattura e per rata**: è la base comune del saldo della
rata e di quello del documento, che così non possono divergere su che cosa contano.

| Colonna | Che cosa somma |
| --- | --- |
| `movimenti` | i movimenti attivi |
| `incassato` | quanto di quelli è **denaro davvero arrivato**: il centro c'è, e non è né il fondo fattura né la compensazione |
| `n_movimenti` | quanti movimenti attivi |
| `in_lavorazione` | le righe dichiarate e non ancora registrate, più le ipotesi |

Una riga con `scadenza_id` nullo è il denaro **senza rata** di quel documento. Una coppia senza denaro
non c'è: chi legge parte dalla fattura o dalla rata, e tratta l'assenza come zero.

---

### I due parametri facoltativi

* `p_escludi_contabile_riga_id` toglie una riga dal dichiarato **e** il suo movimento dal
  registrato: «quanto c'era prima di me».
* `p_righe_ipotetiche` è un elenco di oggetti con `fattura_id`, `scadenza_id` (anche nullo) e
  `importo`, contati fra le righe in lavorazione come se fossero già scritti.

---

### Come legge

È `STABLE`, `LANGUAGE sql` e gira con i privilegi di chi la chiama: somma ciò che chi legge vede, e
non solleva errori. `p_fattura_ids` nullo dà zero righe.

⚠️ Non è un saldo: non conosce il totale del documento né l'importo della rata, e non imputa il denaro
senza rata. Chi vuole un saldo lo chiede a `fn_get_saldi_fatture` o a `fn_get_saldi_rate`.

---

### Test

* `db/pgtap/pagamenti/test-saldi-nucleo-unico-v1.sql` — rate e documento danno lo stesso totale su
  ogni colonna, e la riga esclusa esce da entrambi.
* `db/pgtap/pagamenti/test-ripensamento-capienza-v1.sql` — le ipotesi.

---

### Note di migrazione

* 2026-12-15 — nasce con la revisione pagamenti, giro 4.

---

{% include-markdown "signature-core.md" %}
