## 📘 Documentazione Concettuale – Funzione `script.fn_check_documento_riga_scambiabile`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento viste:
>
> * [vendite.vw_preventivi_righe_dettaglio](/dbzero/vendite/views/vw_preventivi_righe_dettaglio) — le frecce delle righe di preventivo
> * [vendite.vw_ordini_righe_dettaglio](/dbzero/vendite/views/vw_ordini_righe_dettaglio) — le frecce delle righe d'ordine
> * [vendite.vw_ddt_righe_dettaglio](/dbzero/vendite/views/vw_ddt_righe_dettaglio) — le frecce delle righe di bolla
> * [vendite.vw_resi_righe_dettaglio](/dbzero/vendite/views/vw_resi_righe_dettaglio) — le frecce delle righe di reso
>
> Approfondimento funzioni:
>
> * [script.fn_documento_riga_vicina](/dbzero/script/funzioni/fn_documento_riga_vicina) — la riga con cui ci si scambia
> * [script.fn_riga_sezione_documento](/dbzero/script/funzioni/fn_riga_sezione_documento) — la sezione della riga
> * [vendite.fn_documento_riga_scambia](/dbzero/vendite/funzioni/fn_documento_riga_scambia) — il verbo delle frecce
>
> Guide:
>
> * [Le righe del documento di vendita](/guide/righe-del-documento#3-il-posto-della-riga) — il posto della riga e le frecce

---

### 🎯 Scopo Principale

Dice se una riga di preventivo, ordine, bolla o reso si può spostare su o giù, e se no perché.

La leggono le viste di dettaglio, per accendere e spegnere le frecce, e il verbo che sposta. Così una freccia accesa non dà un
rifiuto, a parte ciò che la freccia non giudica.

---

### L'unico motivo è il bordo

La riga si scambia con la vicina della **sua sezione**. Se da quel lato non ce n'è una, il motivo è `GIA_IN_CIMA` oppure
`GIA_IN_FONDO`. L'ultimo articolo è quindi in fondo anche quando sotto ci sono gli oneri: stanno in un'altra sezione.

---

### ⚠️ Che cosa non dice

Non dice se il documento è ancora in bozza né se chi guarda ha il permesso. Il primo lo ferma il lucchetto delle righe, il
secondo il verbo.

---

### Codici errore

* `E_RIGA_SPOSTAMENTO_AL_BORDO`: il codice del motivo, che il verbo solleva.
* `E_DBOPS_CHIAMATA_NON_VALIDA`, `E_DOC_TIPO_NON_GESTITO`: direzione o documento fuori elenco. Vengono da
  [`script.fn_documento_riga_vicina`](/dbzero/script/funzioni/fn_documento_riga_vicina).

---

### Test

* `db/pgtap/vendite/test-righe-scambio-vicina-v1.sql` — la capability risponde come il verbo, su ogni riga e verso.

---

{% include-markdown "signature-core.md" %}
